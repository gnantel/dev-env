# Installs packages with the platform's package manager. Only missing ones are
# installed, so a re-run needs neither sudo nor network.
# shellcheck shell=bash

install_packages() {
  local package missing=()
  for package in "$@"; do
    is_package_installed "$package" || missing+=("$package")
  done

  if [ "${#missing[@]}" -eq 0 ]; then
    ok "Already installed: $*"
    return
  fi

  sudo apt-get update -qq
  sudo apt-get install -y -qq "${missing[@]}"
  ok "Installed: ${missing[*]}"
}

is_package_installed() {
  [ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" = installed ]
}
