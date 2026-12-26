# Puts ~/.local/bin, where many tools install themselves, on the PATH. Neither
# macOS nor a non-login shell on Ubuntu does.
# shellcheck shell=bash

case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
