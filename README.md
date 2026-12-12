# dotfiles

macOS development environment, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Install on a fresh Mac

Run this in **Terminal.app** (iTerm2 isn't installed yet, and it must not be
running when `install.sh` points it at this repo).

```bash
# 1. Homebrew and the GitHub CLI; sign in so the repo can be cloned and pushed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
brew install gh && gh auth login

# 2. Clone and install
gh repo clone DimitrisKasabalis/dotfiles ~/dotfiles
cd ~/dotfiles && ./install.sh

# 3. Keep this Mac in sync from now on (full path: the new PATH loads in a new shell)
~/dotfiles/bin/dot autosync on
```

The script runs the `Brewfile`, installs Stow, backs up any existing
dotfiles, symlinks each package into `$HOME`, puts the `dot` command in
`~/.local/bin`, and points iTerm2 at `iterm2/`.

Then open iTerm2 once and set *Settings → General → Settings → Save changes*
to **Automatically**, so every settings change lands in the repo straight away.

### Intel Mac (MacPorts)

Homebrew's installer refuses Intel Macs since Homebrew 7 (September 2026), so
Intel Macs use [MacPorts](https://www.macports.org/install.php) and
`macports.txt` instead of the `Brewfile`:

```bash
xcode-select --install                      # git and compilers
# install the MacPorts .pkg for your macOS version, then open a new terminal
sudo port -N install gh && gh auth login     # sign in as DimitrisKasabalis
gh repo clone DimitrisKasabalis/dotfiles ~/dotfiles
cd ~/dotfiles && ./install.sh               # asks for your password for `port`
~/dotfiles/bin/dot autosync on
```

If an old Homebrew is still installed on the Intel Mac, `dot` ignores it there
and uses MacPorts; MacPorts also comes first on that Mac's PATH.

MacPorts has no powerlevel10k or antidote, so `dot packages` clones both into
`~/.local/share`, and `.zshrc` falls back to them when Homebrew isn't there.
Install iTerm2 from <https://iterm2.com/downloads.html>.

## Layout

| package | what it manages |
|---------|-----------------|
| `zsh/`  | `.zshrc`, `.zprofile`, `.zshenv`, `.p10k.zsh`, `.zsh_plugins.txt` |
| `git/`  | `.gitconfig`, `.gitignore_global` |
| `nvim/` | your part of Neovim: `~/.config/nvim/lua/user` (see below) |
| `tmux/` | `~/.tmux.conf`; `dot` installs tpm, then press prefix + I in tmux for the plugins |
| `atuin/` | `~/.config/atuin/config.toml` (shell history settings, not the history) |
| `gh/` | `~/.config/gh/config.yml` (settings and aliases; `hosts.yml` with the login never) |
| `claude/` | `~/.claude/settings.json` for Claude Code (no tokens, see below) |
| `iterm2/` | iTerm2 settings — **not stowed**, see below |
| `macos/defaults.sh` | sensible macOS settings |
| `Brewfile` | every brew formula, cask, Mac App Store app and VS Code extension (Apple silicon) |
| `macports.txt` | the ports to install on Intel Macs (MacPorts) |
| `bin/dot` | the sync command — **not stowed**, see below |

Not added yet: `htop/`, `ssh/` (config only, never keys).

`dot link` sets aside any real file that sits where a link should go, as
`<name>.pre-dotfiles` next to it, and removes links to files deleted from the repo.

## Keeping both Macs in sync: `dot`

```bash
dot sync            # commit this Mac's changes, pull the other Mac's, push
dot sync -m "msg"   # same, with your own commit message
dot update          # sync, re-link, install packages missing on this Mac
dot packages        # just install missing packages (Brewfile or macports.txt)
dot status          # what changed, last commit, auto-sync state
dot autosync on     # run `dot sync` every day at 18:07 (off: dot autosync off)
dot link            # re-create the symlinks (after adding a package)
dot iterm           # point iTerm2 at iterm2/ (quit iTerm2 first)
```

How it behaves:

- **iTerm2**: iTerm2 writes its settings into `iterm2/`; `dot sync` commits
  them. When settings arrive from the other Mac while iTerm2 is open, `dot`
  tells you to quit and reopen it. Do that before changing any setting, or
  iTerm2 writes its old settings back over the new ones.
- **Brewfile / macports.txt**: each Mac keeps the list for its package
  manager. On Intel, `dot sync` adds ports you installed with
  `sudo port install` to `macports.txt` the same way.
- **Brewfile**: `dot sync` adds whatever is installed on this Mac and never
  removes anything, so the two Macs don't undo each other. To drop a package
  everywhere, delete its line (and the comment above it) from the `Brewfile`
  and `brew uninstall` it on each Mac. `.gitattributes` sets
  `Brewfile merge=union`, so additions from both Macs merge without conflicts.
- **Secrets**: `dot sync` refuses to commit anything that looks like a GitHub,
  OpenAI, AWS, Slack or Google token, or a private key.
- **Same setting changed on both Macs**: sync stops (and posts a notification
  when it runs automatically). Nothing is lost; your commit stays local. Fix
  with `cd ~/dotfiles && git pull --rebase`, keep the version you want,
  `git add` it, `git rebase --continue`, then `dot sync`.
- **GitHub account**: `dot` always pushes this repo as its owner
  (DimitrisKasabalis), whichever account is active in `gh`. That account must
  be signed in to `gh` once per Mac: `gh auth login`, then switch back with
  `gh auth switch -u <your usual account>`.
- **Auto-sync** runs as a LaunchAgent (`~/Library/LaunchAgents/local.dotfiles.sync.plist`),
  is silent when all is well, and logs to `~/Library/Logs/dotfiles-sync.log`.

## iTerm2

`iterm2/` is not a stow package. iTerm2 reads and writes the plist itself:
*Settings → General → Preferences → Load preferences from a custom folder*,
pointed at `~/dotfiles/iterm2`. `install.sh` sets this with `dot iterm`
(iTerm2 must be closed at the time, or it overwrites the keys on quit).
Set *Save changes* to **Automatically** on each Mac.

iTerm2 rewrites `iterm2/com.googlecode.iterm2.plist` when settings change or
when it quits, so expect the repo to go dirty after each session. That is
normal, not drift; `dot sync` commits it.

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

## Neovim

`~/.config/nvim` is the [nvimdots](https://github.com/ayamir/nvimdots)
distribution (branch `0.11`), cloned on each Mac, not stored here. nvimdots
keeps personal settings in `lua/user/`, and that folder is all this repo holds:
`dot link` clones nvimdots if `~/.config/nvim` doesn't exist yet, then links
`lua/user` into it. Plugins install the first time you open `nvim`.

Update nvimdots itself on each Mac with:

```bash
git -C ~/.config/nvim checkout lazy-lock.json && git -C ~/.config/nvim pull
```

## Claude Code

`claude/.claude/settings.json` is shared: model, plugins, marketplaces,
permissions and the Stop hook (it runs only if that skill is installed on the
Mac). Never put tokens in it. MCP servers that need a token are added per Mac
with `claude mcp add …`, which stores them in `~/.claude.json`, outside this repo.

## Gotcha: ZDOTDIR

Do **not** set `ZDOTDIR` in `zsh/.zshenv`. An earlier version pointed it at
`$XDG_CONFIG_HOME/zsh`, which silently redirected zsh to an unrelated cloned
config and meant this repo's `.zshrc` never loaded at all.

## Common tasks

```bash
# Record new tools and settings (also runs daily with `dot autosync on`)
dot sync

# Add a new package
mkdir -p ~/dotfiles/foo/.config/foo
mv ~/.config/foo/config ~/dotfiles/foo/.config/foo/config
cd ~/dotfiles && stow foo

# Remove (un-link) a package
cd ~/dotfiles && stow -D foo

# Re-link everything (after pulling changes)
dot link
```

## Never committed

Anything in `.gitignore`: SSH keys, `.git-credentials`, `gh/hosts.yml`,
`.kube/config`, `.fly/`, `.npmrc`, `.claude.json`, shell histories,
`.env` files. Check `.gitignore` before adding new packages that might
contain auth tokens.
