# Decides which components each platform gets, and in what order.
# Functions have a dev_env_ prefix because interactive shells will load this
# file too (issue 5).
# shellcheck shell=bash

dev_env_platform() {
  if [ "$(uname -s)" != Linux ]; then
    echo unsupported
  elif [ -n "${WSL_DISTRO_NAME:-}" ]; then
    echo wsl
  elif command -v apt-get >/dev/null; then
    echo ubuntu
  else
    echo unsupported
  fi
}

dev_env_default_components() {
  case "$1" in
    ubuntu | wsl) echo "cli-tools" ;;
  esac
}
