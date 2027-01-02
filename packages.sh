# Installs packages with the platform's package manager. install_packages skips
# installed ones, so a re-run needs neither sudo nor network.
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

  if [ "$PLATFORM" = macos ]; then
    brew install "${missing[@]}"
    ok "Installed: ${missing[*]}"
  else
    install_with_apt "${missing[@]}"
  fi
}

is_package_installed() {
  if [ "$PLATFORM" = macos ]; then
    brew list --versions "$1" >/dev/null 2>&1
  else
    [ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" = installed ]
  fi
}

install_with_apt() {
  sudo apt-get update -qq
  sudo apt-get install -y -qq "$@"
  ok "Installed: $*"
}

# apt needs the keyring's extension to be .asc for a text key, .gpg for a binary one.
install_from_apt_repository() {
  local keyring="$1" key_url="$2" repository="$3"
  shift 3
  if has_apt_repository "${repository%% *}" "$1"; then
    install_packages "$@"
  else
    sudo apt-get update -qq # apt knows a repository only once it is fetched
    has_apt_repository "${repository%% *}" "$1" ||
      add_apt_repository "$keyring" "$key_url" "$repository"
    install_with_apt "$@" # also replaces Ubuntu's versions
  fi
}

# Whatever its file is called: adding it twice with another key breaks apt.
has_apt_repository() {
  local url="$1" package="$2"
  [[ "$(apt-cache policy "$package")" == *"$url"* ]]
}

add_apt_repository() {
  local keyring="/etc/apt/keyrings/$1" key_url="$2" repository="$3"
  install_packages curl
  sudo mkdir -p -m 755 /etc/apt/keyrings
  curl -fsSL "$key_url" | sudo tee "$keyring" >/dev/null
  sudo chmod go+r "$keyring"
  sudo tee "/etc/apt/sources.list.d/${1%.*}.list" >/dev/null \
    <<< "deb [arch=$(dpkg --print-architecture) signed-by=$keyring] $repository"
}
