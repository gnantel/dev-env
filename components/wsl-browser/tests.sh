# Tests of opening links in the Windows browser.
# shellcheck shell=bash
# shellcheck disable=SC2016 # expanded by the shell under test

test_only_wsl_opens_links_in_windows() {
  fake uname 'echo Linux'
  fake wslview 'exit 0'
  check_equal "browser on WSL" wslview "$(browser_in_new_shell WSL_DISTRO_NAME=Ubuntu)"
  check_equal "browser on Ubuntu" "" "$(browser_in_new_shell)"
  check_equal "browser already set" mine "$(browser_in_new_shell WSL_DISTRO_NAME=Ubuntu BROWSER=mine)"
}

browser_in_new_shell() {
  link_checkout_in_sandbox "$ROOT"
  echo '. "$HOME/.config/dev-env/shell.sh"' > "$SANDBOX_HOME/.bashrc"
  in_sandbox BROWSER= "$@" "$BASH" -i -c 'echo "$BROWSER"' 2>/dev/null
}

test_wsl_installs_wslu_by_default() {
  fake uname 'echo Linux'
  check "install succeeds" install_dev_env WSL_DISTRO_NAME=Ubuntu
  check "wslu is installed" grep -q "^sudo apt-get install .*wslu" "$CALLS"
}

test_wsl_without_wslu_still_installs() {
  fake uname 'echo Linux'
  fake apt-cache 'exit 1'
  check "install succeeds" in_sandbox WSL_DISTRO_NAME=Ubuntu "$BASH" "$ROOT/install.sh" wsl-browser
  check "wslu is not installed" has_no_call "install .*wslu"
}
