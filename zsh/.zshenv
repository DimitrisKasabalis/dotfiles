# Loaded for ALL zsh invocations (login, interactive, scripts).
# Keep this minimal — only env vars truly needed everywhere.

export TMPDIR=/tmp/

if [[ -z "$XDG_CONFIG_HOME" ]]
then
    export XDG_CONFIG_HOME="$HOME/.config"
fi

if [[ -d "$XDG_CONFIG_HOME/zsh" ]]
then
    export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
fi
