#!/usr/bin/env bash
# =============================================================================
# install.sh — WSL2 bootstrap script
# Sets up oh-my-zsh + oh-my-posh + plugins + fonts + symlinks
# =============================================================================

set -euo pipefail

# --------------------------------------------------------------------------
# Colour helpers
# --------------------------------------------------------------------------
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'
BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${CYAN}[INFO]${RESET}  $*"; }
success() { echo -e "${GREEN}[OK]${RESET}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET}  $*"; }
error()   { echo -e "${RED}[ERROR]${RESET} $*" >&2; }
step()    { echo -e "\n${BOLD}${CYAN}==> $*${RESET}"; }

# --------------------------------------------------------------------------
# Paths
# --------------------------------------------------------------------------
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
FONTS_DIR="$HOME/.local/share/fonts"
OMP_BIN="/usr/local/bin/oh-my-posh"

# --------------------------------------------------------------------------
# Helpers
# --------------------------------------------------------------------------
command_exists() { command -v "$1" &>/dev/null; }

backup_if_exists() {
  local target="$1"
  if [[ -e "$target" && ! -L "$target" ]]; then
    local backup="${target}.bak.$(date +%s)"
    warn "Backing up existing $target → $backup"
    mv "$target" "$backup"
  fi
}

make_symlink() {
  local src="$1" dest="$2"
  backup_if_exists "$dest"
  ln -sfn "$src" "$dest"
  success "Symlinked $dest → $src"
}

# --------------------------------------------------------------------------
# 1. Ensure zsh is installed
# --------------------------------------------------------------------------
step "Checking zsh"
if ! command_exists zsh; then
  info "Installing zsh via apt..."
  sudo apt-get update -qq
  sudo apt-get install -y zsh curl git wget fontconfig unzip
  success "zsh installed"
else
  success "zsh already installed: $(zsh --version)"
fi

# --------------------------------------------------------------------------
# 2. Install oh-my-zsh
# --------------------------------------------------------------------------
step "Checking oh-my-zsh"
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  info "Installing oh-my-zsh..."
  RUNZSH=no CHSH=no \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  success "oh-my-zsh installed"
else
  success "oh-my-zsh already present"
fi

# --------------------------------------------------------------------------
# 3. Install oh-my-posh
# --------------------------------------------------------------------------
step "Installing oh-my-posh"
if ! command_exists oh-my-posh; then
  info "Downloading oh-my-posh binary..."
  sudo sh -c "curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d /usr/local/bin"
  success "oh-my-posh installed: $(oh-my-posh --version)"
else
  info "oh-my-posh already installed: $(oh-my-posh --version)"
  info "Upgrading..."
  sudo sh -c "curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d /usr/local/bin" || true
  success "oh-my-posh up to date"
fi

# --------------------------------------------------------------------------
# 4. Install zsh plugins
# --------------------------------------------------------------------------
step "Installing zsh plugins"

install_zsh_plugin() {
  local name="$1" repo="$2"
  local dest="${ZSH_CUSTOM}/plugins/${name}"
  if [[ ! -d "$dest" ]]; then
    info "Cloning $name..."
    git clone --depth=1 "$repo" "$dest"
    success "$name installed"
  else
    info "$name already present — pulling latest..."
    git -C "$dest" pull --ff-only 2>/dev/null || true
    success "$name up to date"
  fi
}

install_zsh_plugin zsh-autosuggestions \
  https://github.com/zsh-users/zsh-autosuggestions

install_zsh_plugin zsh-syntax-highlighting \
  https://github.com/zsh-users/zsh-syntax-highlighting

# --------------------------------------------------------------------------
# 5. Install fzf
# --------------------------------------------------------------------------
step "Installing fzf"
if [[ ! -d "$HOME/.fzf" ]]; then
  info "Cloning fzf..."
  git clone --depth=1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
  "$HOME/.fzf/install" --all --no-bash --no-fish --no-update-rc
  success "fzf installed"
else
  info "fzf already present — pulling latest..."
  git -C "$HOME/.fzf" pull --ff-only 2>/dev/null || true
  "$HOME/.fzf/install" --all --no-bash --no-fish --no-update-rc 2>/dev/null || true
  success "fzf up to date"
fi

# --------------------------------------------------------------------------
# 6. Install JetBrainsMono Nerd Font
# --------------------------------------------------------------------------
step "Installing JetBrainsMono Nerd Font"
mkdir -p "$FONTS_DIR"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz"
FONT_ARCHIVE="/tmp/JetBrainsMono.tar.xz"

if fc-list | grep -qi "JetBrainsMono"; then
  info "JetBrainsMono Nerd Font already installed"
else
  info "Downloading JetBrainsMono Nerd Font..."
  curl -fsSL "$FONT_URL" -o "$FONT_ARCHIVE"
  tar -xf "$FONT_ARCHIVE" -C "$FONTS_DIR" '*.ttf' 2>/dev/null || \
    tar -xf "$FONT_ARCHIVE" -C "$FONTS_DIR"
  rm -f "$FONT_ARCHIVE"
  fc-cache -fv "$FONTS_DIR" &>/dev/null
  success "JetBrainsMono Nerd Font installed"
fi

# --------------------------------------------------------------------------
# 7. Create symlinks
# --------------------------------------------------------------------------
step "Creating symlinks"

make_symlink "$DOTFILES_DIR/zsh/.zshrc"        "$HOME/.zshrc"
make_symlink "$DOTFILES_DIR/zsh/.zsh_aliases"  "$HOME/.zsh_aliases"
make_symlink "$DOTFILES_DIR/zsh/.zsh_functions" "$HOME/.zsh_functions"

# Expose dotfiles dir so .zshrc can find the theme
if ! grep -q 'DOTFILES_DIR' "$HOME/.zshenv" 2>/dev/null; then
  echo "export DOTFILES_DIR=\"$DOTFILES_DIR\"" >> "$HOME/.zshenv"
  success "DOTFILES_DIR exported in ~/.zshenv"
fi

# --------------------------------------------------------------------------
# 8. Set zsh as default shell
# --------------------------------------------------------------------------
step "Setting default shell"
CURRENT_SHELL="$(getent passwd "$USER" | cut -d: -f7)"
ZSH_PATH="$(command -v zsh)"
if [[ "$CURRENT_SHELL" != "$ZSH_PATH" ]]; then
  if grep -q "$ZSH_PATH" /etc/shells; then
    chsh -s "$ZSH_PATH"
    success "Default shell changed to $ZSH_PATH"
  else
    echo "$ZSH_PATH" | sudo tee -a /etc/shells
    chsh -s "$ZSH_PATH"
    success "Default shell changed to $ZSH_PATH"
  fi
else
  success "Default shell is already zsh"
fi

# --------------------------------------------------------------------------
# Done
# --------------------------------------------------------------------------
echo -e "\n${GREEN}${BOLD}============================================================${RESET}"
echo -e "${GREEN}${BOLD}  Installation complete!${RESET}"
echo -e "${GREEN}${BOLD}============================================================${RESET}"
echo -e ""
echo -e "  ${BOLD}Next steps:${RESET}"
echo -e "  1. Open a ${CYAN}new terminal${RESET} or run: ${CYAN}exec zsh${RESET}"
echo -e "  2. In Windows Terminal, set the font to:"
echo -e "     ${YELLOW}JetBrainsMono Nerd Font Mono${RESET}"
echo -e "     (Settings → Profile → Appearance → Font face)"
echo -e "  3. Verify the prompt renders Nerd Font icons"
echo -e "  4. Test git segment: ${CYAN}cd into any git repo${RESET}"
echo -e "  5. Test kubectl segment: ${CYAN}kubectl config use-context <ctx>${RESET}"
echo -e ""
