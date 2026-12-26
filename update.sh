#!/usr/bin/env bash
# Updates everything install.sh set up, and everything else managed by apt or
# Homebrew. Safe to re-run at any time.
# Must stay compatible with bash 3.2, the version macOS ships.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$ROOT/output.sh"
source "$ROOT/components.sh"
source "$ROOT/run-components.sh"

PLATFORM="$(require_platform)"
info "Updating $PLATFORM"
# shellcheck disable=SC2046 # one argument per component
run_components update $(dev_env_default_components "$PLATFORM")
info "Done."
