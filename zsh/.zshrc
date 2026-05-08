# Loaded for interactive shells.

# ---- Bun ----
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# ---- NVM (lazy-loaded; saves ~300ms on every shell start) ----
export NVM_DIR="$HOME/.nvm"
_load_nvm() {
  unset -f nvm node npm npx
  [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && . "/opt/homebrew/opt/nvm/nvm.sh"
  [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \
    . "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
}
nvm()  { _load_nvm; nvm  "$@"; }
node() { _load_nvm; node "$@"; }
npm()  { _load_nvm; npm  "$@"; }
npx()  { _load_nvm; npx  "$@"; }

# ---- Rust ----
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# ---- uv / pipx ($HOME/.local/bin) ----
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# ---- Aliases ----
alias ll='ls -lah'
alias gs='git status -sb'
alias gco='git checkout'
alias gp='git pull'
alias gl='git lg'
alias dotfiles='cd ~/dotfiles'
alias brewup='brew update && brew upgrade && brew cleanup'

# ---- History ----
HISTSIZE=50000
SAVEHIST=50000
HISTFILE="$HOME/.zsh_history"
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE EXTENDED_HISTORY HIST_REDUCE_BLANKS
