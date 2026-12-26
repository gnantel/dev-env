# What install.sh and update.sh share: checking the platform, and running the
# components' scripts.
# shellcheck shell=bash

require_platform() {
  local platform
  platform="$(dev_env_platform)"
  if [ "$platform" = unsupported ]; then
    warn "Unsupported platform: only Ubuntu, WSL Ubuntu and macOS are supported"
    return 1
  fi
  echo "$platform"
}

run_components() {
  local action="$1" component script
  shift
  for component in "$@"; do
    script="$ROOT/components/$component/$action.sh"
    if [ -f "$script" ]; then
      info "$component"
      # Sourced so that PATH changes (such as Homebrew's) reach the components
      # after it.
      # shellcheck source=/dev/null
      source "$script"
    fi
  done
}
