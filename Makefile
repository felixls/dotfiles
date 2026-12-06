DOTFILES_DIR := $(shell pwd)
HOME_DIR    := $(HOME)
STOW_TARGET := $(HOME_DIR)
STOW_IMAGE  := stow-dotfiles

# ── OS detection ──────────────────────────────────────────────────────────
UNAME_S := $(shell uname -s)
IS_MAC  := $(filter Darwin,$(UNAME_S))
IS_LINUX:= $(filter Linux,$(UNAME_S))

# ── Tool detection ────────────────────────────────────────────────────────
STOW     := $(shell command -v stow 2>/dev/null)
PODMAN   := $(shell command -v podman 2>/dev/null)
DOCKER   := $(shell command -v docker 2>/dev/null)

# Prefer podman, then docker
CONTAINER := $(or $(PODMAN),$(DOCKER))

# ── Colors (for use with printf — echo does not interpret \033) ──────────
BLUE := \033[1;34m
GREEN:= \033[1;32m
YEL  := \033[1;33m
NC   := \033[0m

.PHONY: all install build container build-stow help check

# ── Default ───────────────────────────────────────────────────────────────
all: help

# Latest stable release. If you need a newer one from git, set it on the CLI:
#   make build-stow STOW_VERSION=2.4.2 STOW_URL=https://github.com/aspiers/stow/archive/refs/tags/v2.4.2.tar.gz
STOW_VERSION := 2.4.1
STOW_URL     := https://ftp.gnu.org/gnu/stow/stow-$(STOW_VERSION).tar.gz

help:
	@printf "$(BLUE)dotfiles Makefile$(NC)\n\n"
	@printf "  Targets:\n"
	@printf "    $(GREEN)install$(NC)      - Stow dotfiles (native if available, else container)\n"
	@printf "    $(GREEN)build$(NC)        - Build the rootless Stow container image\n"
	@printf "    $(GREEN)container$(NC)    - Run Stow inside container (no native tools needed)\n"
	@printf "    $(GREEN)build-stow$(NC)   - Build stow $(STOW_VERSION) from source (~/.local)\n"
	@printf "    $(GREEN)check$(NC)        - Check what's available on this system\n"
	@printf "    $(GREEN)help$(NC)         - Show this message\n"

# ── Container build ───────────────────────────────────────────────────────
build:
	@if [ -z "$(CONTAINER)" ]; then \
		printf "$(YEL)No container runtime found. Install podman or docker first.$(NC)\n"; \
		exit 1; \
	fi
	@printf "$(BLUE)→ Building $(STOW_IMAGE)$(NC)\n"
	$(CONTAINER) build -t $(STOW_IMAGE) .
	@printf "$(GREEN)✓ Image built: $(STOW_IMAGE)$(NC)\n"

# ── Pure container run ────────────────────────────────────────────────────
container: build
	@printf "$(BLUE)→ Running stow inside container$(NC)\n"
	$(CONTAINER) run --rm \
		-v "$(HOME_DIR):$(HOME_DIR)" \
		$(STOW_IMAGE) \
		stow . --dotfiles -t "$(STOW_TARGET)" -d "$(DOTFILES_DIR)"
	@printf "$(GREEN)✓ Dotfiles symlinked via container$(NC)\n"

# ── Build stow from source ────────────────────────────────────────────────
build-stow:
	@if [ -f "$(HOME)/.local/bin/stow" ]; then \
		installed=$$($(HOME)/.local/bin/stow --version 2>&1 | head -1); \
		printf "$(BLUE)→ stow already installed: $(NC)%s\n" "$$installed"; \
		printf "$(GREEN)✓ Nothing to do$(NC)\n"; \
	else \
		printf "$(BLUE)→ Downloading stow $(STOW_VERSION)...$(NC)\n"; \
		TMPDIR=$$(mktemp -d); \
		curl -fsSL "$(STOW_URL)" -o "$$TMPDIR/stow.tar.gz"; \
		printf "$(BLUE)→ Extracting and installing to ~/.local...$(NC)\n"; \
		tar xzf "$$TMPDIR/stow.tar.gz" -C "$$TMPDIR"; \
		cd "$$TMPDIR/stow-$(STOW_VERSION)"; \
		./configure --prefix="$(HOME)/.local"; \
		make install; \
		rm -rf "$$TMPDIR"; \
		printf "$(GREEN)✓ stow $(STOW_VERSION) installed to ~/.local/bin/stow$(NC)\n"; \
	fi

# ── Make install smart about native vs source build vs container ──────────
install:
	@if [ -n "$(STOW)" ]; then \
		printf "$(BLUE)→ Using native stow$(NC)\n"; \
		cd "$(DOTFILES_DIR)" && $(STOW) . --dotfiles -t "$(STOW_TARGET)"; \
		printf "$(GREEN)✓ Dotfiles symlinked$(NC)\n"; \
	elif [ -n "$(CONTAINER)" ]; then \
		$(MAKE) container; \
	else \
		printf "$(YEL)No stow or container found. Install stow first: make build-stow$(NC)\n"; \
		exit 1; \
	fi

# ── Diagnostics ───────────────────────────────────────────────────────────
check:
	@printf "$(BLUE)── dotfiles system check ──$(NC)\n"
	@printf "  OS        : "; \
		if [ -n "$(IS_MAC)" ]; then printf "macOS\n"; \
		elif [ -n "$(IS_LINUX)" ]; then printf "Linux (%s)\n" "$(shell hostnamectl hostname 2>/dev/null || hostname)"; \
		else printf "%s\n" "$(UNAME_S)"; fi
	@printf "  stow      : "; \
		if [ -n "$(STOW)" ]; then printf "found (%s)\n" "$(STOW)"; else printf "$(YEL)not found$(NC)\n"; fi
	@printf "  podman    : "; \
		if [ -n "$(PODMAN)" ]; then printf "found (%s)\n" "$(PODMAN)"; else printf "$(YEL)not found$(NC)\n"; fi
	@printf "  docker    : "; \
		if [ -n "$(DOCKER)" ]; then printf "found (%s)\n" "$(DOCKER)"; else printf "$(YEL)not found$(NC)\n"; fi
	@printf "  submodules: "; \
		git submodule status 2>/dev/null | grep -q '^-' && printf "$(YEL)missing — run 'git submodule update --init'$(NC)\n" || printf "all synced\n"
	@printf "  container : "; \
		if [ -n "$(CONTAINER)" ]; then printf "available\n"; else printf "$(YEL)none$(NC)\n"; fi
	@printf "$(BLUE)──────────────────────────$(NC)\n"
	@printf "\n"
	@printf "  Run $(GREEN)make install$(NC) to symlink dotfiles.\n"
