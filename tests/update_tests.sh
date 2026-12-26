# Tests of update.sh with each package manager.
# shellcheck shell=bash

test_ubuntu_updates_with_apt() {
  fake uname 'echo Linux'
  check "update succeeds" update_dev_env
  check "apt upgrades" grep -qx "sudo apt-get upgrade --with-new-pkgs -y -qq" "$CALLS"
}

test_macos_updates_with_homebrew() {
  fake uname 'echo Darwin'
  fake brew 'exit 0'
  check "update succeeds" update_dev_env
  check "Homebrew upgrades" grep -qx "brew upgrade" "$CALLS"
  check "neither apt nor sudo is used" has_no_call "apt-get|sudo"
}
