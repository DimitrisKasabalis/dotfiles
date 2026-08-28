#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
cd "$DOTFILES_DIR"

# 1. Homebrew
if ! command -v brew >/dev/null 2>&1; then
  echo "==> Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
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
for f in .zshrc .zprofile .zshenv .gitconfig .gitignore_global; do
  if [ -e "$HOME/$f" ] && [ ! -L "$HOME/$f" ]; then
    mv "$HOME/$f" "$BACKUP/" 2>/dev/null || true
  fi
done

# 5. Stow each package
echo "==> Stowing packages..."
PACKAGES=(zsh git nvim gh htop claude ssh starship)
for pkg in "${PACKAGES[@]}"; do
  if [ -d "$DOTFILES_DIR/$pkg" ]; then
    stow --target="$HOME" --restow "$pkg"
    echo "    ✓ $pkg"
  fi
done

# 6. iTerm2: load preferences from this repo
# Must run while iTerm2 is NOT running, or it overwrites these on quit.
if [ -d "$DOTFILES_DIR/iterm2" ]; then
  echo "==> Pointing iTerm2 at $DOTFILES_DIR/iterm2"
  defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$DOTFILES_DIR/iterm2"
  defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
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
