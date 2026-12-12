# Loaded for ALL zsh invocations (login, interactive, scripts).
# Keep this minimal — only env vars truly needed everywhere.
#
# NOTE: do NOT set ZDOTDIR here. A previous version pointed it at
# ~/.config/zsh, which silently redirected zsh away from this repo's
# .zshrc to an unrelated cloned config. See ~/.config/zsh.bak.

export TMPDIR=/tmp/

# ---------- XDG base directories ----------
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# ---------- Editor ----------
export EDITOR="nvim"
export VISUAL="nvim"
. "$HOME/.cargo/env"
