# Tests that new shells find programs in ~/.local/bin.
# shellcheck shell=bash

test_local_bin_is_on_the_path() {
  fake uname 'echo Linux'
  check "install succeeds" install_components_by_name local-bin
  # shellcheck disable=SC2016 # expanded by the shell under test
  check_equal "entries on the PATH" 1 \
    "$(in_sandbox "$BASH" -i -c 'echo "$PATH"' 2>/dev/null | tr : '\n' | grep -cx "$SANDBOX_HOME/.local/bin")"
}
