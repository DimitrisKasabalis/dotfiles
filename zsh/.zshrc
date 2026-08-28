# ~/.zshrc
# Homebrew PATH is set in ~/.zprofile via `brew shellenv`.

# --- fish-like autosuggestions (gray hint from history; press → to accept) ---
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# --- Starship prompt ---
eval "$(starship init zsh)"

# --- convenience: activate the project venv from anywhere in the repo ---
alias va='source bioclima/bin/activate'

# --- syntax highlighting MUST be sourced last ---
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# bun completions
[ -s "/Users/dimitriskasampalis/.bun/_bun" ] && source "/Users/dimitriskasampalis/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Hermes Agent — ensure ~/.local/bin is on PATH
export PATH="$HOME/.local/bin:$PATH"

# --- plugins ---
# --- plugins ---
ANTIDOTE="$(brew --prefix antidote 2>/dev/null)/share/antidote/antidote.zsh"
if [[ -r "$ANTIDOTE" ]]; then
  source "$ANTIDOTE"
  antidote load
fi

# --- tools ---
eval "$(starship init zsh)"
eval "$(zoxide init --cmd cd zsh)"
source <(fzf --zsh)
eval "$(atuin init zsh)"

# --- iterm ---
[[ -f ~/.iterm2_shell_integration.zsh ]] && source ~/.iterm2_shell_integration.zsh
export PATH="$HOME/.iterm2:$PATH"

# --- aliases ---
alias ls='eza --icons --group-directories-first'
alias ll='eza -l --icons --git'
alias lt='eza --tree --icons --level=2'
alias cat='bat --paging=never'
alias lg='lazygit'
