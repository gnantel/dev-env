# Assertions for the tests. A failed one is counted in $FAILURES.
# shellcheck shell=bash

check() {
  local description="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    echo "  ok: $description"
  else
    echo "  FAILED: $description"
    FAILURES=$((FAILURES + 1))
  fi
}

is_refused() {
  if "$@"; then
    return 1
  fi
}

has_no_call() { [ "$(grep -cE "$1" "$CALLS")" -eq 0 ]; }
