# Decides which components each platform gets, and in what order.
# Sourced by interactive bash and zsh through shell.sh as well as by the
# scripts, so functions have a dev_env_ prefix and must work in both shells.
# shellcheck shell=bash

dev_env_platform() {
  case "$(uname -s)" in
    Darwin) echo macos ;;
    Linux) dev_env_linux_platform ;;
    *) echo unsupported ;;
  esac
}

dev_env_linux_platform() {
  if [ -n "${WSL_DISTRO_NAME:-}" ]; then
    echo wsl
  elif command -v apt-get >/dev/null; then
    echo ubuntu
  else
    echo unsupported
  fi
}

dev_env_components() {
  echo "$(dev_env_default_components "$1") $(dev_env_optional_components)"
}

dev_env_default_components() {
  echo "$(dev_env_prerequisites "$1") cli-tools git github-cli tmux local-bin ls-colors prompt history"
  if [ "$1" = wsl ]; then
    echo "gnome-keyring wsl-browser"
  fi
}

# The other components install through these, even when installed by name.
dev_env_prerequisites() {
  case "$1" in
    macos) echo "homebrew" ;;
    ubuntu | wsl) echo "apt" ;;
  esac
}

# Their shell scripts run on every machine, so they must do nothing where the
# component isn't installed.
dev_env_optional_components() { echo "copilot-cli docker ssh-keychain tunnel"; }
