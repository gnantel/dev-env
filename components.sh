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

# Homebrew comes first because the other components install through it.
dev_env_default_components() {
  case "$1" in
    macos) echo "homebrew cli-tools local-bin" ;;
    ubuntu | wsl) echo "cli-tools local-bin" ;;
  esac
}
