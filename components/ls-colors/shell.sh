# Colours ls. Three defaults are changed because they are hard to tell apart:
# directories are cyan, symlinks bold blue (their bold cyan looks like plain
# white), and directories writable by others black on green (not blue on green).
# macOS has its own ls, with its own colour format and no separate colour for
# sticky directories, so on Linux those are cyan too.
# shellcheck shell=bash

if [ "$(dev_env_platform)" = macos ]; then
  export CLICOLOR=1
  # One foreground/background letter pair per file type (see man ls). Apart from
  # the changes above, this matches the colours GNU ls uses.
  export LSCOLORS=gxExFxdaCxDaDahbadacac
else
  eval "$(dircolors -b)"
  export LS_COLORS="${LS_COLORS}di=00;36:st=00;36:ln=01;34:ow=30;42:"
  alias ls='ls --color=auto'
fi
