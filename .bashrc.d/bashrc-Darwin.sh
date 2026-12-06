################
# macOS machine

HOME_PATH=$HOME_PATH:$HOME/bin:$HOME/go/bin:$HOME/pgsql/bin:$HOME/.lmstudio/bin
HOME_PATH=$HOME_PATH:$HOME/.local/bin/llama-cpp
HOME_PATH=$HOME_PATH:${ASDF_DATA_DIR:-$HOME/.asdf}/shims
HOME_PATH=$HOME_PATH:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
PATH=$HOME_PATH:$PATH
export PATH

export IS_MAC_OS=true
export FZF_CTRL_R_OPTS="--bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort' --color header:italic --header 'Press CTRL-Y to copy command into clipboard'"

alias FUMAC='xattr -d com.apple.quarantine'

if command -v fm &>/dev/null; then
	fm() {
		command fm "$@"
		local f="$HOME/Library/Application Support/fm/lastdir"
		local dir=$(cat "$f" 2>/dev/null)
		rm -f "$f"
		[ -n "$dir" ] && [ -d "$dir" ] && cd "$dir"
	}
fi

# homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

. ${ASDF_DATA_DIR:-$HOME/.asdf}/plugins/golang/set-env.bash

export GOBIN=$HOME/go/bin

export _ZO_DOCTOR=0

# Functions
is_colima_socket_alive() {
	# Execute ps aux, grep for colima/ssh.sock, and count the lines that are not grep
	count=$(ps aux | grep colima/ssh.sock | grep -v grep | wc -l)

	# If count is greater than 0, it means there's a process related to colima/ssh.sock other than grep
	if [ $count -gt 0 ]; then
		echo "true"
	else
		echo "false"
	fi
}

eval "$(zoxide init bash)"
cd() {
	z "$@" || return
	switchGolang
}
export ZOXIDE_READY=1 # do not load zoxide again in after bashrc

switchGolang() {
	goenv=$(go env | grep GOVERSION | cut -d = -f 2- | cut -d \' -f 2- | cut -d \' -f -1)
	goversion=$(asdf list golang | grep "*" | cut -c 3-)
	gousage=$(cat go.mod 2>/dev/null | grep '^go ' | sed 's/ //g')

	# echo $goenv' '$goversion' '$gousage

	if [ -z "$gousage" ]; then
		if [ ! "$goenv" == "$goversion" ]; then
			asdf_update_golang_env >/dev/null 2>&1
			export GOBIN=$HOME/go/bin
			return
		fi
		return
	fi
	if [ ! "$goversion" == "$gousage" ]; then
		asdf_update_golang_env >/dev/null 2>&1
		export GOBIN=$HOME/go/bin
	fi
}

ip() {
	ifconfig
}

# Start Colima if it's not running
if [ ! "$(is_colima_socket_alive)" == "true" ]; then
	echo "Colima is not running, starting it..."
	colima start
fi

export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock
export DOCKER_HOST="unix://${HOME}/.colima/docker.sock"

alias podman='docker'

if command -v pi &>/dev/null; then
	# pi options
	export PI_SKIP_VERSION_CHECK=1
	export PI_OFFLINE=1
fi
