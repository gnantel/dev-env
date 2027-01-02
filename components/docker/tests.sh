# Tests of the Docker Engine install.
# shellcheck shell=bash
# shellcheck disable=SC2016 # expanded by the fakes

test_ubuntu_gets_docker_from_its_own_repository() {
  fake uname 'echo Linux'
  fake id '[ "$1" = -un ] && echo someone || echo someone sudo'
  check "the new login is mentioned" grep -q "Log out" <<< "$(install_components_by_name docker 2>&1)"
  check_equal "order" "repository packages group" "$(sed -n \
    -e 's/^sudo tee .*docker.list$/repository/p' \
    -e 's/^sudo apt-get install .* docker-ce .*docker-compose-plugin$/packages/p' \
    -e 's/^sudo usermod -aG docker someone$/group/p' "$CALLS" | xargs)"
}

test_reinstalling_docker_changes_nothing() {
  fake uname 'echo Linux'
  fake id 'echo someone docker'
  fake apt-cache 'echo https://download.docker.com/linux/ubuntu'
  fake dpkg-query 'case "${!#}" in docker-ce* | containerd.io | *-plugin) echo installed ;; esac'
  check "install succeeds" install_components_by_name docker
  check "neither sudo nor the network is used" has_no_call "^(sudo|curl)"
}

test_docker_repository_that_was_never_fetched_is_not_added_again() {
  fake uname 'echo Linux'
  fake sudo "touch '$SANDBOX/fetched'"
  fake apt-cache "[ -f '$SANDBOX/fetched' ] && echo https://download.docker.com/linux/ubuntu"
  check "install succeeds" install_components_by_name docker
  check "packages are installed" grep -q "^sudo apt-get install .*docker-ce" "$CALLS"
  check "the repository is not added" has_no_call "^sudo tee"
}

test_packages_that_conflict_with_docker_are_kept() {
  fake uname 'echo Linux'
  fake dpkg-query '[ "${!#}" = docker.io ] && echo installed'
  check "install fails" is_refused install_components_by_name docker
  check "nothing is changed" has_no_call "^sudo"
}

test_stopped_docker_service_is_reported() {
  fake uname 'echo Linux'
  fake service 'exit 3'
  check "it is reported" grep -q "service is not running" <<< "$(install_components_by_name docker 2>&1)"
}

test_macos_skips_docker() {
  fake uname 'echo Darwin'
  check "install succeeds" install_components_by_name docker
  check "nothing is installed" has_no_call "install"
}
