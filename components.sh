# Decides which components each platform gets, and in what order.
# Functions have a dev_env_ prefix because interactive shells will load this
# file too (issue 5).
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

dev_env_default_components() {
  echo "$(dev_env_prerequisites "$1") cli-tools"
}

# The other components install through these, even when installed by name.
dev_env_prerequisites() {
  case "$1" in
    macos) echo "homebrew" ;;
    ubuntu | wsl) echo "apt" ;;
  esac
}
