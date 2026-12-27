# Tests of installing GitHub CLI and of sharing its login with Git.
# shellcheck shell=bash

test_ubuntu_gets_github_cli_from_its_own_repository() {
  fake uname 'echo Linux'
  local ubuntu_version_is_installed='echo installed'
  fake dpkg-query "$ubuntu_version_is_installed"
  check "install succeeds" install_components_by_name github-cli
  check_equal "order" "repository package" "$(sed -n \
    -e 's/^sudo tee .*github-cli.list$/repository/p' \
    -e 's/^sudo apt-get install .* gh$/package/p' "$CALLS" | xargs)"
}

test_git_uses_the_github_cli_login() {
  fake uname 'echo Linux'
  check "install succeeds" install_components_by_name github-cli
  check "Git is set up" grep -q "^gh auth setup-git" "$CALLS"
}

test_missing_github_login_does_not_block_without_a_terminal() {
  fake uname 'echo Linux'
  fake gh 'exit 1'
  check "install succeeds" install_components_by_name github-cli
  check "neither logs in nor sets up Git" has_no_call "gh auth (login|setup-git)"
}
