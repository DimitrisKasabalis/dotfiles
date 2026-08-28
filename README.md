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
| `starship/` | `~/.config/starship.toml` (prompt) |
| `iterm2/` | iTerm2 prefs — **not stowed**, see below |
| `macos/defaults.sh` | sensible macOS settings |
| `Brewfile` | every brew formula, cask, and Mac App Store app |

## iTerm2

`iterm2/` is not a stow package. iTerm2 reads and writes the plist itself:
*Settings → General → Preferences → Load preferences from a custom folder*,
pointed at `~/dotfiles/iterm2`. `install.sh` sets this via `defaults write`
(iTerm2 must be closed at the time, or it overwrites the keys on quit).

iTerm2 rewrites `iterm2/com.googlecode.iterm2.plist` every time it quits, so
expect the repo to go dirty after each session. That is normal, not drift.

If iTerm2 reports *"Failed to load settings from custom directory"*, the folder
path is wrong. Check it and reset it — quit iTerm2 first, or it will overwrite
the change on quit. Note the literal `$HOME`; do not use `$DOTFILES_DIR`, which
is only set inside `install.sh`:

```bash
defaults read com.googlecode.iterm2 PrefsCustomFolder
osascript -e 'quit app "iTerm2"'
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$HOME/dotfiles/iterm2"
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
open -a iTerm
```

## Gotcha: ZDOTDIR

Do **not** set `ZDOTDIR` in `zsh/.zshenv`. An earlier version pointed it at
`$XDG_CONFIG_HOME/zsh`, which silently redirected zsh to an unrelated cloned
config and meant this repo's `.zshrc` never loaded at all.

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
cd ~/dotfiles && stow --restow zsh git nvim gh htop claude ssh starship
```

## Never committed

Anything in `.gitignore`: SSH keys, `.git-credentials`, `gh/hosts.yml`,
`.kube/config`, `.fly/`, `.npmrc`, `.claude.json`, shell histories,
`.env` files. Check `.gitignore` before adding new packages that might
contain auth tokens.
