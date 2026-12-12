#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
cd "$DOTFILES_DIR"

# 1. Homebrew
if ! command -v brew >/dev/null 2>&1; then
  echo "==> Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"  # Apple silicon or Intel
fi

# 2. Brewfile
if [ -f "$DOTFILES_DIR/Brewfile" ]; then
  echo "==> Installing Brewfile (this can take a while)..."
  brew bundle --file="$DOTFILES_DIR/Brewfile"
fi

# 3. Stow
command -v stow >/dev/null 2>&1 || brew install stow

# 4. Backup any conflicting files (so stow doesn't refuse)
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"
echo "==> Backing up existing dotfiles to $BACKUP"
for f in .zshrc .zprofile .zshenv .p10k.zsh .zsh_plugins.txt .gitconfig .gitignore_global; do
  if [ -e "$HOME/$f" ] && [ ! -L "$HOME/$f" ]; then
    mv "$HOME/$f" "$BACKUP/" 2>/dev/null || true
  fi
done

# 5. Link every package into $HOME, and put the `dot` command in ~/.local/bin
echo "==> Linking packages..."
"$DOTFILES_DIR/bin/dot" link

# 6. iTerm2: load (and save) its settings from this repo.
# Must run while iTerm2 is NOT running, or it overwrites the setting on quit.
if [ -d "$DOTFILES_DIR/iterm2" ]; then
  echo "==> Pointing iTerm2 at $DOTFILES_DIR/iterm2"
  "$DOTFILES_DIR/bin/dot" iterm \
    || echo "    Skipped. Later, with iTerm2 closed, run from Terminal.app: dot iterm"
fi

# 7. Optional: macOS defaults
if [ -f "$DOTFILES_DIR/macos/defaults.sh" ]; then
  read -r -p "Apply macOS defaults? (y/N) " reply
  if [[ "$reply" =~ ^[Yy]$ ]]; then
    bash "$DOTFILES_DIR/macos/defaults.sh"
  fi
fi

echo
echo "==> Done. Open a new terminal to load the new shell config."
echo "    Backup of replaced files: $BACKUP"
echo "    Keep this Mac in sync:  ~/dotfiles/bin/dot autosync on   (or 'dot sync' by hand)"
