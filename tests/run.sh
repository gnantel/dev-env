#!/usr/bin/env bash
# Runs all tests, with the bash that runs this script. Nothing real is
# installed: see sandbox.sh. The zsh tests are skipped where zsh is missing.
set -uo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$TESTS_DIR")"
FAILURES=0

source "$TESTS_DIR/sandbox.sh"
source "$TESTS_DIR/checks.sh"
source "$TESTS_DIR/install_tests.sh"
source "$TESTS_DIR/update_tests.sh"
source "$TESTS_DIR/shell_tests.sh"
for component_tests in "$ROOT"/components/*/tests.sh; do
  # shellcheck source=/dev/null
  source "$component_tests"
done

run_test() {
  create_sandbox
  echo "$1"
  "$1"
  remove_sandbox
}

for test_name in $(compgen -A function test_); do
  run_test "$test_name"
done

if [ "$FAILURES" -gt 0 ]; then
  echo "$FAILURES check(s) failed"
  exit 1
fi
echo "All tests passed"
