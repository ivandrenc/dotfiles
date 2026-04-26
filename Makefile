.PHONY: all nvim tmux zsh git deps check

DOTFILES := $(shell pwd)
HOME     := $(HOME)

all: deps nvim tmux zsh git
	@echo ""
	@echo "✔  Setup complete."
	@echo "   1. Open Neovim — lazy.nvim will install plugins automatically"
	@echo "   2. Inside tmux, press prefix+I to install plugins"
	@echo "   3. Edit ~/.gitconfig: fill in YOUR_NAME, YOUR_EMAIL, YOUR_GPG_KEY_ID"

# ── Prerequisites ─────────────────────────────────────────────────────────────
deps:
	@command -v git  >/dev/null || (echo "ERROR: git not found" && exit 1)
	@command -v nvim >/dev/null || (echo "ERROR: neovim not found — install from https://neovim.io" && exit 1)
	@command -v tmux >/dev/null || (echo "ERROR: tmux not found" && exit 1)
	@command -v zsh  >/dev/null || (echo "ERROR: zsh not found" && exit 1)
	@if [ ! -d "$(HOME)/.tmux/plugins/tpm" ]; then \
		echo "[deps] Installing TPM..."; \
		git clone https://github.com/tmux-plugins/tpm "$(HOME)/.tmux/plugins/tpm"; \
	else \
		echo "[deps] TPM already installed"; \
	fi

# ── Neovim ────────────────────────────────────────────────────────────────────
nvim:
	@echo "[nvim] Linking config..."
	@$(MAKE) _symlink SRC="$(DOTFILES)/nvim" DST="$(HOME)/.config/nvim"
	@echo "[nvim] Installing plugins headlessly (this may take a minute)..."
	@nvim --headless "+Lazy! sync" +qa 2>/dev/null || true
	@echo "[nvim] Done"

# ── tmux ──────────────────────────────────────────────────────────────────────
tmux:
	@echo "[tmux] Linking config..."
	@mkdir -p "$(HOME)/.config/tmux"
	@$(MAKE) _symlink SRC="$(DOTFILES)/tmux/tmux.conf" DST="$(HOME)/.config/tmux/tmux.conf"
	@$(MAKE) _symlink SRC="$(DOTFILES)/tmux/tmux.conf" DST="$(HOME)/.tmux.conf"
	@echo "[tmux] Done — press prefix+I inside tmux to finish installing plugins"

# ── Zsh ───────────────────────────────────────────────────────────────────────
zsh:
	@echo "[zsh] Linking config..."
	@$(MAKE) _symlink SRC="$(DOTFILES)/zsh/.zshrc"   DST="$(HOME)/.zshrc"
	@$(MAKE) _symlink SRC="$(DOTFILES)/zsh/.zprofile" DST="$(HOME)/.zprofile"
	@echo "[zsh] Done"

# ── Git ───────────────────────────────────────────────────────────────────────
git:
	@echo "[git] Linking config..."
	@$(MAKE) _symlink SRC="$(DOTFILES)/git/.gitconfig" DST="$(HOME)/.gitconfig"
	@echo "[git] Remember to fill in YOUR_NAME, YOUR_EMAIL, YOUR_GPG_KEY_ID in ~/.gitconfig"

# ── Internal symlink helper ───────────────────────────────────────────────────
_symlink:
	@if [ -e "$(DST)" ] && [ ! -L "$(DST)" ]; then \
		echo "    Backing up $(DST) → $(DST).bak"; \
		mv "$(DST)" "$(DST).bak"; \
	fi
	@ln -sf "$(SRC)" "$(DST)"
	@echo "    $(DST) → $(SRC)"

# ── Sanity check (no writes) ─────────────────────────────────────────────────
check:
	@echo "Would link:"
	@echo "  nvim    : $(HOME)/.config/nvim → $(DOTFILES)/nvim"
	@echo "  tmux    : $(HOME)/.config/tmux/tmux.conf → $(DOTFILES)/tmux/tmux.conf"
	@echo "  zsh     : $(HOME)/.zshrc → $(DOTFILES)/zsh/.zshrc"
	@echo "  zprofile: $(HOME)/.zprofile → $(DOTFILES)/zsh/.zprofile"
	@echo "  git     : $(HOME)/.gitconfig → $(DOTFILES)/git/.gitconfig"
