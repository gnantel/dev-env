#!/usr/bin/env bash
# Sets up the development environment. Safe to re-run at any time.
# Must stay compatible with bash 3.2, the version macOS ships.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$ROOT/output.sh"
source "$ROOT/components.sh"
source "$ROOT/packages.sh"

main() {
  PLATFORM="$(require_platform)"
  info "Setting up $PLATFORM"
  # shellcheck disable=SC2046 # one argument per component
  install_components $(dev_env_default_components "$PLATFORM")
  info "Done."
}

require_platform() {
  local platform
  platform="$(dev_env_platform)"
  if [ "$platform" = unsupported ]; then
    warn "Unsupported platform: only Ubuntu, WSL Ubuntu and macOS are supported"
    return 1
  fi
  echo "$platform"
}

install_components() {
  local component
  for component in "$@"; do
    info "$component"
    # Sourced so that components can use the functions above, and so that
    # Homebrew's PATH changes reach the components after it.
    # shellcheck source=/dev/null
    source "$ROOT/components/$component/install.sh"
  done
}

main "$@"
