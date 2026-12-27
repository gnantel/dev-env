# Opens links from command-line tools in the Windows browser. A browser that is
# already set stays: VS Code's terminal has its own.
# shellcheck shell=bash

if command -v wslview >/dev/null; then
  export BROWSER="${BROWSER:-wslview}"
fi
