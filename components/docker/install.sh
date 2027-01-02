# Installs Docker Engine with Docker Compose from Docker's own apt repository,
# and lets the user run it without sudo. Only for Ubuntu and WSL.
# shellcheck shell=bash

install_docker() {
  refuse_conflicting_packages
  install_from_apt_repository docker.asc https://download.docker.com/linux/ubuntu/gpg \
    "https://download.docker.com/linux/ubuntu $(ubuntu_codename) stable" \
    docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  allow_docker_without_sudo
  check_docker_service
}

# apt would remove some of these without asking.
refuse_conflicting_packages() {
  local package conflicting=()
  for package in docker.io docker-buildx docker-compose-v2 podman-docker containerd runc; do
    if is_package_installed "$package"; then
      conflicting+=("$package")
    fi
  done
  if [ "${#conflicting[@]}" -gt 0 ]; then
    warn "These packages conflict with Docker Engine: ${conflicting[*]}. Remove them, then re-run"
    return 1
  fi
}

ubuntu_codename() {
  # shellcheck source=/dev/null
  (. /etc/os-release && echo "$UBUNTU_CODENAME")
}

allow_docker_without_sudo() {
  local user
  user="$(id -un)"
  if includes_docker_group "$(id -nG "$user")"; then
    ok "$user is already in the docker group"
  else
    sudo usermod -aG docker "$user"
    ok "$user added to the docker group"
  fi
  includes_docker_group "$(id -nG)" || warn "Log out and back in to use docker without sudo"
}

includes_docker_group() { [[ " $1 " == *" docker "* ]]; }

check_docker_service() {
  if service docker status >/dev/null 2>&1; then # also without systemd
    ok "Docker service is running"
  else
    warn "The Docker service is not running. On WSL, is systemd enabled in /etc/wsl.conf?"
  fi
}

if [ "$PLATFORM" = macos ]; then
  warn "Skipped: the docker component is only for Ubuntu and WSL"
else
  install_docker
fi
