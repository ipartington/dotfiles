# =============================================================================
# .zshrc — oh-my-zsh + oh-my-posh configuration
# =============================================================================

# Path to oh-my-zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Disable oh-my-zsh theming — oh-my-posh handles the prompt
ZSH_THEME=""

# Update behaviour: check for updates but don't auto-update without asking
zstyle ':omz:update' mode reminder
zstyle ':omz:update' frequency 7

# Plugins
# Note: zsh-autosuggestions and zsh-syntax-highlighting must be cloned into
# ${ZSH_CUSTOM}/plugins/ (install.sh handles this)
plugins=(
  git
  kubectl
  docker
  terraform
  azure
  zsh-autosuggestions
  zsh-syntax-highlighting
  fzf
)

source "$ZSH/oh-my-zsh.sh"

# =============================================================================
# oh-my-posh prompt
# =============================================================================

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

if command -v oh-my-posh &>/dev/null; then
  eval "$(oh-my-posh init zsh --config "$DOTFILES_DIR/theme.omp.json")"
fi

# =============================================================================
# Aliases & Functions
# =============================================================================

[[ -f "$HOME/.zsh_aliases" ]]   && source "$HOME/.zsh_aliases"
[[ -f "$HOME/.zsh_functions" ]] && source "$HOME/.zsh_functions"

# =============================================================================
# kubectl autocomplete
# =============================================================================

if command -v kubectl &>/dev/null; then
  source <(kubectl completion zsh)
  # Already aliased to k in .zsh_aliases; register completion for k too
  compdef k=kubectl
fi

# =============================================================================
# fzf keybindings & completion
# =============================================================================

# Installed via oh-my-zsh fzf plugin above; also support manual install path
if [[ -f "$HOME/.fzf.zsh" ]]; then
  source "$HOME/.fzf.zsh"
fi

# Default fzf options
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border --info=inline'

# Use fd for fzf file traversal if available
if command -v fd &>/dev/null; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi

# =============================================================================
# zsh-autosuggestions config
# =============================================================================

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#5c6370,bold"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# =============================================================================
# History
# =============================================================================

HISTSIZE=50000
SAVEHIST=50000
HISTFILE="$HOME/.zsh_history"
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_VERIFY

# =============================================================================
# Misc
# =============================================================================

# Preferred editor
export EDITOR="${EDITOR:-vim}"
export VISUAL="${VISUAL:-vim}"

# Locale
export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

# Coloured man pages
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'
