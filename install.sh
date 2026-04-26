#!/usr/bin/env bash
set -e

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info()    { printf "\033[0;34m[info]\033[0m %s\n" "$1"; }
success() { printf "\033[0;32m[ok]\033[0m %s\n" "$1"; }
warning() { printf "\033[0;33m[warn]\033[0m %s\n" "$1"; }

symlink() {
  local src="$1" dst="$2"
  local dstdir
  dstdir="$(dirname "$dst")"
  mkdir -p "$dstdir"

  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    warning "Backing up existing $dst → $dst.bak"
    mv "$dst" "$dst.bak"
  fi

  ln -sf "$src" "$dst"
  success "Linked $dst"
}

# ── Neovim ────────────────────────────────────────────────────────────────────
info "Setting up Neovim config..."
symlink "$DOTFILES/nvim" "$HOME/.config/nvim"

# ── tmux ──────────────────────────────────────────────────────────────────────
info "Setting up tmux config..."
symlink "$DOTFILES/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
symlink "$DOTFILES/tmux/tmux.conf" "$HOME/.tmux.conf"   # fallback for plain tmux

# Install TPM if not present
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
  info "Installing TPM (tmux plugin manager)..."
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  success "TPM installed — press prefix+I inside tmux to install plugins"
else
  success "TPM already installed"
fi

# ── Zsh ───────────────────────────────────────────────────────────────────────
info "Setting up Zsh config..."
symlink "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
symlink "$DOTFILES/zsh/.zprofile" "$HOME/.zprofile"

# ── Git ───────────────────────────────────────────────────────────────────────
info "Setting up Git config..."
symlink "$DOTFILES/git/.gitconfig" "$HOME/.gitconfig"
warning "Edit ~/.gitconfig and fill in YOUR_NAME, YOUR_EMAIL, and YOUR_GPG_KEY_ID"

echo ""
success "Done! Next steps:"
echo "  1. Open Neovim — lazy.nvim will auto-install all plugins"
echo "  2. Inside tmux, press prefix+I to install tmux plugins"
echo "  3. Edit ~/.gitconfig with your name, email, and GPG key"
