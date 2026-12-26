# Tests of install.sh on each simulated platform.
# shellcheck shell=bash

test_ubuntu_installs_the_common_utilities() {
  fake uname 'echo Linux'
  check "install succeeds" install_dev_env
  check "installs them with apt" grep -q "^sudo apt-get install .*jq tree" "$CALLS"
}

test_wsl_installs_the_common_utilities() {
  fake uname 'echo Linux'
  check "install succeeds" install_dev_env WSL_DISTRO_NAME=Ubuntu
  check "installs them with apt" grep -q "^sudo apt-get install .*jq tree" "$CALLS"
}

test_macos_installs_the_common_utilities() {
  fake uname 'echo Darwin'
  # shellcheck disable=SC2016 # expanded by the fake
  fake brew '[ "$1" != list ]'
  check "install succeeds" install_dev_env
  check "installs them with Homebrew" grep -qx "brew install jq tree wget" "$CALLS"
  check "neither apt nor sudo is used" has_no_call "apt-get|sudo"
}

test_only_missing_packages_are_installed() {
  fake uname 'echo Linux'
  # shellcheck disable=SC2016 # expanded by the fake
  fake dpkg-query '[ "${!#}" != tree ] && echo installed'
  check "install succeeds" install_dev_env
  check "installs only the missing one" grep -qx "sudo apt-get install -y -qq tree" "$CALLS"
}

test_reinstalling_installs_nothing() {
  fake uname 'echo Linux'
  fake dpkg-query 'echo installed'
  check "install succeeds" install_dev_env
  check "sudo is not used" has_no_call sudo
}

test_unsupported_platform_is_refused() {
  fake uname 'echo FreeBSD'
  check "install fails" is_refused install_dev_env
  check "nothing is installed" has_no_call install
}
