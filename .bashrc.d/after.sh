#################
# After

# starship shell prompt
if [ -z "$STARSHIP_READY" ]; then
	eval "$(starship init bash)"
else
	unset STARSHIP_READY
fi

# zoxide directory navigation
if [ -z "$ZOXIDE_READY" ]; then
	eval "$(zoxide init bash --cmd cd)"
else
	unset ZOXIDE_READY
fi

# eza
if [ -z "$EZA_READY" ]; then
	if [ -f "$HOME/bin/eza" ] || [ -n "$IS_MAC_OS" ]; then
		alias ls='eza --icons=auto --git --git-repos --octal-permissions --hyperlink'
		alias tree='eza --tree --icons=auto'
	fi
else
	unset EZA_READY
fi

# asdf autocomplete (cached, regenerated in background)
if [ -z "$ASDF_READY" ]; then
	_asdf_cache="$HOME/.cache/asdf-completion.bash"
	[ -f "$_asdf_cache" ] && . "$_asdf_cache"
	(asdf completion bash >"$_asdf_cache" 2>/dev/null) &
	disown
	unset _asdf_cache
else
	unset ASDF_READY
fi

# kubectl completion (cached, regenerated in background)
if command -v kubectl &>/dev/null; then
	if [ -z "$KUBECTL_READY" ]; then
		_kubectl_cache="$HOME/.cache/kubectl-completion.bash"
		[ -f "$_kubectl_cache" ] && . "$_kubectl_cache"
		(kubectl completion bash | sed s/kubectl/k/g >"$_kubectl_cache" 2>/dev/null) &
		disown
		unset _kubectl_cache
	else
		unset KUBECTL_READY
	fi
fi

# dig via rootless podman (auto-builds if image doesn't exist)
if ! command -v dig &>/dev/null; then
	# Containerfile: ~/.config/containerfiles/Containerfile.dig
	# (docker.io/alpine + bind-tools)
	dig() {
		local image="localhost/dig"
		local containerfile="$HOME/.config/containerfiles/Containerfile.dig"
		if ! podman image exists "$image" 2>/dev/null; then
			echo "→ Building $image..." >&2
			podman build -t "$image" -f "$containerfile" "$(dirname "$containerfile")" >&2
		fi
		podman run --rm --net=host "$image" "$@"
	}
fi

# iperf3 via rootless podman (auto-builds if image doesn't exist)
if ! command -v iperf3 &>/dev/null; then
	# Containerfile: ~/.config/containerfiles/Containerfile.iperf3
	# (docker.io/alpine + iperf3)
	iperf3() {
		local image="localhost/iperf3"
		local containerfile="$HOME/.config/containerfiles/Containerfile.iperf3"
		if ! podman image exists "$image" 2>/dev/null; then
			echo "→ Building $image..." >&2
			podman build -t "$image" -f "$containerfile" "$(dirname "$containerfile")" >&2
		fi
		podman run --rm --net=host "$image" "$@"
	}
fi

# Set up fzf key bindings and fuzzy completion
if [ -z "$FZF_READY" ]; then
	eval "$(fzf --bash)"

	export FZF_DEFAULT_OPTS="--style full --info inline --border --tmux 80%,80% --padding 1,2 --multi"
	export FZF_DEFAULT_COMMAND="fd --strip-cwd-prefix --hidden --follow --exclude .git"

	export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
	export FZF_CTRL_T_OPTS="
       --walker-skip .git,node_modules
       --preview 'bat --theme=TwoDark --color=always {}'
       --preview-window '~3'
       --bind 'ctrl-/:change-preview-window(down|hidden|)'
       --bind 'enter:execute(nvim {+})'"

	export FZF_ALT_C_COMMAND="$FZF_DEFAULT_COMMAND --type=d --exclude .git"
	export FZF_ALT_C_OPTS="
       --walker-skip .git,node_modules
       --preview 'tree -C {}'"
else
	unset FZF_READY
fi
