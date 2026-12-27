# Tests of installing and unlocking the GNOME keyring.
# shellcheck shell=bash

test_wsl_shell_unlocks_a_locked_keyring() {
  fake busctl 'echo "b true"'
  start_terminal_shell WSL_DISTRO_NAME=Ubuntu DISPLAY=:0
  check "the dialog is opened" grep -q "^secret-tool store" "$CALLS"
  check "it knows the display" grep -q "^dbus-update-activation-environment .*DISPLAY" "$CALLS"
}

test_wsl_shell_creates_a_missing_keyring() {
  fake busctl 'case "$*" in *ReadAlias*) echo "o \"/\"" ;; *) exit 1 ;; esac'
  start_terminal_shell WSL_DISTRO_NAME=Ubuntu DISPLAY=:0
  check "the dialog is opened" grep -q "^secret-tool store" "$CALLS"
}

test_wsl_shell_leaves_an_unlocked_keyring_alone() {
  fake busctl 'echo "b false"'
  start_terminal_shell WSL_DISTRO_NAME=Ubuntu DISPLAY=:0
  check "the dialog is not opened" has_no_call "^secret-tool"
}

test_wsl_shell_ignores_an_unavailable_keyring_service() {
  fake busctl 'exit 1'
  start_terminal_shell WSL_DISTRO_NAME=Ubuntu DISPLAY=:0
  check "the dialog is not opened" has_no_call "^secret-tool"
}

test_wsl_shell_does_not_wait_for_an_impossible_dialog() {
  fake busctl 'echo "b true"'
  start_terminal_shell WSL_DISTRO_NAME=Ubuntu DISPLAY=
  check "not without a display" has_no_call "^secret-tool"
  fake uname 'echo Linux'
  in_new_shell WSL_DISTRO_NAME=Ubuntu DISPLAY=:0 :
  check "not without a terminal" has_no_call "^secret-tool"
}

test_ubuntu_shell_leaves_the_keyring_to_the_desktop() {
  fake busctl 'echo "b true"'
  start_terminal_shell DISPLAY=:0
  check "the keyring is not touched" has_no_call "busctl|secret-tool"
}

test_wsl_installs_the_keyring_by_default() {
  fake uname 'echo Linux'
  check "install succeeds" install_dev_env WSL_DISTRO_NAME=Ubuntu
  check "it is installed" grep -q "^sudo apt-get install .*gnome-keyring" "$CALLS"
}

start_terminal_shell() {
  fake uname 'echo Linux'
  fake secret-tool 'cat >/dev/null'
  in_new_shell "$@" python3 -c 'import pty, sys; pty.spawn(sys.argv[1:])' : >/dev/null
}
