# ~/.zshrc — interactive shell configuration
# Homebrew PATH is set in ~/.zprofile via `brew shellenv`.

# Powerlevel10k instant prompt. Must stay at the very top: it renders a prompt
# before the rest of this file runs. Nothing above it may write to stdout.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Dedupe PATH entries instead of letting nested shells stack them up.
typeset -U path PATH

export PATH="$HOME/.local/bin:$PATH"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# --- history ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST HIST_FIND_NO_DUPS

# --- shell behaviour ---
setopt AUTOCD NOBEEP NUMERIC_GLOB_SORT

# Emacs keybindings. Without this zsh picks vi bindings because EDITOR=nvim,
# which breaks ^A/^E/^K. (oh-my-zsh used to do this for us.)
bindkey -e

# --- completion (must run before fzf-tab loads below) ---
autoload -Uz compinit
compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# --- pager / gpg ---
command -v bat >/dev/null 2>&1 && export MANPAGER="bat -l man -p"
export GPG_TTY=$(tty)

# --- tools ---
for _p in "${HOMEBREW_PREFIX:-/opt/homebrew}/share/powerlevel10k" "$HOME/.local/share/powerlevel10k"; do [[ -r $_p/powerlevel10k.zsh-theme ]] && { source "$_p/powerlevel10k.zsh-theme"; break; }; done; unset _p
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
(( $+commands[zoxide] )) && eval "$(zoxide init --cmd cd zsh)"
(( $+commands[fzf] )) && source <(fzf --zsh)
(( $+commands[atuin] )) && eval "$(atuin init zsh)"

# --- iterm2 shell integration ---
[[ -f ~/.iterm2_shell_integration.zsh ]] && source ~/.iterm2_shell_integration.zsh

# --- plugins (last: fast-syntax-highlighting must wrap widgets defined above) ---
ANTIDOTE="$(brew --prefix antidote 2>/dev/null)/share/antidote/antidote.zsh"; [[ -r $ANTIDOTE ]] || ANTIDOTE="$HOME/.local/share/antidote/antidote.zsh"
if [[ -r "$ANTIDOTE" ]]; then
  source "$ANTIDOTE"
  antidote load
fi

# --- completions ---
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# --- aliases ---
alias ls='eza --icons --group-directories-first'
alias ll='eza -l --icons --git'
alias la='eza -la --icons --git'
alias lt='eza --tree --icons --level=2'
alias cat='bat --paging=never'
alias lg='lazygit'
alias vim='nvim'

# activate the project venv from anywhere in the repo
alias va='source bioclima/bin/activate'

[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"
