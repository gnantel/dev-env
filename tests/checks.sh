# Assertions and skips for the tests. A failed assertion is counted in $FAILURES.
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

check_equal() {
  local description="$1" expected="$2" actual="$3"
  if [ "$expected" != "$actual" ]; then
    description="$description: expected '$expected', got '$actual'"
  fi
  check "$description" [ "$expected" = "$actual" ]
}

is_refused() {
  if "$@"; then
    return 1
  fi
}

has_no_call() { [ "$(grep -cE "$1" "$CALLS")" -eq 0 ]; }

skip_if_missing() {
  if command -v "$1" >/dev/null; then
    return 1
  fi
  echo "  skipped: $1 is not installed"
}
