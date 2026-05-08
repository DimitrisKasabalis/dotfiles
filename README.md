# dotfiles

macOS development environment, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Install on a fresh Mac

```bash
git clone <this-repo> ~/dotfiles
cd ~/dotfiles
./install.sh
```

The script installs Homebrew, runs the `Brewfile`, installs Stow, backs up
any existing dotfiles, and symlinks each package into `$HOME`.

## Layout

| package | what it manages |
|---------|-----------------|
| `zsh/`  | `.zshrc`, `.zprofile`, `.zshenv` |
| `git/`  | `.gitconfig`, `.gitignore_global` |
| `nvim/` | `~/.config/nvim/` |
| `gh/`   | `~/.config/gh/config.yml` (no auth!) |
| `htop/` | `~/.config/htop/htoprc` |
| `claude/` | `~/.claude/CLAUDE.md`, `~/.claude/settings.json` |
| `ssh/`  | `~/.ssh/config` (config only, never keys) |
| `macos/defaults.sh` | sensible macOS settings |
| `Brewfile` | every brew formula, cask, and Mac App Store app |

## Common tasks

```bash
# Refresh Brewfile after installing new tools
brew bundle dump --describe --force --file=~/dotfiles/Brewfile

# Add a new package
mkdir -p ~/dotfiles/foo/.config/foo
mv ~/.config/foo/config ~/dotfiles/foo/.config/foo/config
cd ~/dotfiles && stow foo

# Remove (un-link) a package
cd ~/dotfiles && stow -D foo

# Re-link everything (after pulling changes)
cd ~/dotfiles && stow --restow zsh git nvim gh htop claude ssh
```

## Never committed

Anything in `.gitignore`: SSH keys, `.git-credentials`, `gh/hosts.yml`,
`.kube/config`, `.fly/`, `.npmrc`, `.claude.json`, shell histories,
`.env` files. Check `.gitignore` before adding new packages that might
contain auth tokens.
