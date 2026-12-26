# Tests of the Git configuration.
# shellcheck shell=bash

test_existing_git_identity_is_kept() {
  fake uname 'echo Linux'
  in_sandbox git config --global user.email me@example.com
  check "install succeeds" install_components_by_name git
  check_equal "email" me@example.com "$(global_git_setting user.email)"
}

test_git_identity_in_an_included_file_is_kept() {
  fake uname 'echo Linux'
  in_sandbox git config --global include.path "$SANDBOX_HOME/identity"
  in_sandbox git config --file "$SANDBOX_HOME/identity" user.email me@example.com
  check "email is not reported missing" is_refused reports_missing_email
}

test_empty_git_identity_counts_as_missing() {
  fake uname 'echo Linux'
  in_sandbox git config --global user.email ""
  check "email is reported missing" reports_missing_email
}

test_missing_git_identity_does_not_block_without_a_terminal() {
  fake uname 'echo Linux'
  check "install succeeds" install_components_by_name git
  check_equal "email" "" "$(global_git_setting user.email)"
  check "installs the editor too" grep -q "^sudo apt-get install .*git vim" "$CALLS"
  check_equal "default branch" main "$(global_git_setting init.defaultBranch)"
}

global_git_setting() { in_sandbox git config --global "$1"; }

reports_missing_email() { install_components_by_name git 2>&1 | grep "user.email is not set"; }
