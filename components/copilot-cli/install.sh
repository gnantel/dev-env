# Installs GitHub Copilot CLI to ~/.local/bin. It updates itself, so it has no
# update.sh.
# shellcheck shell=bash

install_copilot_cli() {
  local installer
  [ "$PLATFORM" = macos ] || install_packages curl
  installer="$(curl -fsSL https://gh.io/copilot-install)"
  PREFIX="$HOME/.local" bash -c "$installer"
  ok "Copilot CLI installed"
}

# With ~/.local/bin on the PATH, the installer doesn't ask to edit startup files.
source "$ROOT/components/local-bin/shell.sh"

if command -v copilot >/dev/null; then
  ok "Copilot CLI already installed"
else
  install_copilot_cli
fi
