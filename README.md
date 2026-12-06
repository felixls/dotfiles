# My dotfiles

This directory contains the dotfiles for my system. Managed with [GNU Stow](https://www.gnu.org/software/stow/).

## What's Inside

| Area | Contents |
|------|----------|
| **Shell** | Layered bashrc (base → OS → host → after), Starship prompt, completions |
| **Terminal** | Starship prompt, fzf |
| **Git** | Config, aliases, ignore, attributes, completions |
| **Editor** | EditorConfig |
| **Automation** | Custom scripts in `bin/` (gotest, status, docker helpers, etc.) |
| **Tool configs** | Lazydocker, htop, k9s, Starship, herdr, nono |
| **Containers** | Rootless podman Containerfiles for dig, iperf3 (auto-built on first use) |

---

## Requirements

### Git

```
sudo apt install git
```

### Stow

```
sudo apt install stow
```

### Other Dependencies

Tools referenced by these dotfiles:

| Tool | Purpose | Install |
|------|---------|---------|
| [Stow](https://www.gnu.org/software/stow/) | Symlink manager | `apt install stow` |
| [Starship](https://starship.rs/) | Shell prompt | `curl -sS https://starship.rs/install.sh \| sh` |
| [fzf](https://github.com/junegunn/fzf) | Fuzzy finder | `apt install fzf` |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | Smarter cd | `apt install zoxide` |
| [eza](https://github.com/eza-community/eza) | Modern ls | `apt install eza` |
| [asdf](https://asdf-vm.com/) | Runtime version manager | `git clone https://github.com/asdf-vm/asdf.git ~/.asdf` |
| [k9s](https://k9scli.io/) | Kubernetes TUI | [Releases](https://github.com/derailed/k9s/releases) |
| [bat](https://github.com/sharkdp/bat) | Syntax-highlighted cat | `apt install bat` |
| [fd](https://github.com/sharkdp/fd) | Fast file search | `apt install fd-find` |
| [lazygit](https://github.com/jesseduffield/lazygit) | TUI git client | `apt install lazygit` |
| [lazydocker](https://github.com/jesseduffield/lazydocker) | TUI docker manager | `apt install lazydocker` |

## Installation

First, check out the dotfiles repo in your $HOME directory using git

```sh
git clone https://github.com/felixls/dotfiles.git
cd dotfiles
```

then use GNU stow to create symlinks

```sh
stow . --dotfiles
```

### Using make (auto-detects system)

```sh
make check       # see what's available
make install     # uses native stow if found, falls back to container
make build       # build the rootless container image
make container   # force container-based stow
```

### Rootless

```sh
podman build -t stow-dotfiles .
podman run --rm -v $HOME:$HOME stow-dotfiles stow . --dotfiles -t $HOME -d $HOME/dotfiles
```
