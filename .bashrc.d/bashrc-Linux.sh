################
# Linux machine

alias services='systemctl list-units --type service --state=running,failed'

HOME_PATH=$HOME/bin:$HOME/go/bin:$HOME/.local/bin:$ASDF_DATA_DIR:${ASDF_DATA_DIR}/shims:$HOME/bin/nvim/bin
PATH=$HOME_PATH:$PATH
export PATH

export GOBIN=$HOME/go/bin

export FZF_CTRL_R_OPTS="--bind 'ctrl-y:execute-silent(echo -n {2..} | xclip -sel clip)+abort' --color header:italic --header 'Press CTRL-Y to copy command into clipboard'"

if command -v tailscale &>/dev/null; then
	alias ts='tailscale'
fi

# alias apirelay='apirelay-client --server apirelay-server:8081'
alias portusage='sudo ss -tunlp'

if command -v fm &>/dev/null; then
	fm() {
		command fm "$@"
		local f="${XDG_CONFIG_HOME:-$HOME/.config}/fm/lastdir"
		local dir=$(cat "$f" 2>/dev/null)
		rm -f "$f"
		[ -n "$dir" ] && [ -d "$dir" ] && cd "$dir"
	}
fi

if command -v xdg-open &>/dev/null; then
	alias open='xdg-open'
fi

eval "$(ssh-agent -s)" &>/dev/null
