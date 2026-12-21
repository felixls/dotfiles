################
# Bashrc base

# COMPLETIONS

. ~/.git-completion.bash

# ALIASES

alias gst='git status -s'
alias gll='git pull origin --recurse-submodules'
alias gph='git push origin --follow-tags'
alias gma='git checkout master'
alias gitmeld='git difftool --dir-diff'
alias gco='git checkout --recurse-submodules'
alias gclone='git clone --recurse-submodules'
alias gm='git commit -m'
alias gmend='git commit --amend'
alias gt='git tag'
alias gwt='git worktree'

__git_complete gst _git_status
__git_complete gll _git_pull
__git_complete gph _git_push
__git_complete gitmeld _git_difftool
__git_complete gco _git_checkout
__git_complete gm _git_commit
__git_complete gmend _git_commit

alias gtest='go test ./... -covermode=count'
alias du="du -had 1 | sort -rh"
alias lg='lazygit'
alias ld='CONFIG_DIR=$HOME/.config/lazydocker lazydocker'
alias v='nvim'
alias db='distrobox'
alias k='kubectl'
alias h='herdr'
alias hr='herdr --remote'
alias diskspeed='dd if=/dev/zero of=tempfile bs=1G count=1 oflag=sync'
alias diskfree='df -h | grep -v overlay | grep -v k3s | grep -v kubelet'
alias serve='npx serve .'

export EDITOR=nvim

export ASDF_DATA_DIR="$HOME/.asdf"

export MANPAGER='nvim +Man!'

# Functions
gprune() {
	git gc --prune=now && git remote prune origin
}

openvolume() {
	docker run -it --rm --name volume-inspector -v $1:/data alpine /bin/sh
}
