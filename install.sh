#!/usr/bin/env bash
# Sets up the development environment. Safe to re-run at any time.
# Must stay compatible with bash 3.2, the version macOS ships.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$ROOT/output.sh"
source "$ROOT/components.sh"
source "$ROOT/run-components.sh"
source "$ROOT/packages.sh"

main() {
  PLATFORM="$(require_platform)"
  info "Setting up $PLATFORM"
  # shellcheck disable=SC2046 # one argument per component
  run_components install $(dev_env_default_components "$PLATFORM")
  info "Done."
}

main "$@"
