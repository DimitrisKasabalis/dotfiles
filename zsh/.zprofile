# Loaded once at login (before .zshrc).
# Best place for: Homebrew shellenv, PATH additions for login shells.

# ---- Homebrew (Apple Silicon) ----
eval "$(/opt/homebrew/bin/brew shellenv)"

# ---- Rancher Desktop ----
### MANAGED BY RANCHER DESKTOP START (DO NOT EDIT)
export PATH="$HOME/.rd/bin:$PATH"
### MANAGED BY RANCHER DESKTOP END (DO NOT EDIT)
