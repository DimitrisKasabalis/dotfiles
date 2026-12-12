#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
cd "$DOTFILES_DIR"

# 1. Package manager: Homebrew on Apple silicon, MacPorts on Intel.
#    (Homebrew's installer refuses Intel Macs since Homebrew 7, Sept 2026.)
if [ "$(uname -m)" = arm64 ]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "==> Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
else
  export PATH="/opt/local/bin:/opt/local/sbin:$PATH"
  if ! command -v port >/dev/null 2>&1; then
    echo "!! Intel Mac: install MacPorts first (https://www.macports.org/install.php),"
    echo "   then run ./install.sh again."
    exit 1
  fi
fi

# 2-3. Packages, including stow: Brewfile (Homebrew) or macports.txt (MacPorts),
#      plus powerlevel10k and antidote from GitHub on MacPorts Macs.
echo "==> Installing packages (this can take a while)..."
"$DOTFILES_DIR/bin/dot" packages
if ! command -v stow >/dev/null 2>&1; then
  echo "!! stow isn't installed, so the configs can't be linked. Install it and re-run."
  exit 1
fi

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
