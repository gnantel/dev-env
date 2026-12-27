# Installs GitHub CLI and makes it Git's credential helper for GitHub.
# On Ubuntu it comes from GitHub's own apt repository, because Ubuntu's version
# is old.
# shellcheck shell=bash

install_github_cli() {
  if [ "$PLATFORM" = macos ] || has_github_cli_apt_repository; then
    install_packages gh
  else
    add_github_cli_apt_repository
    install_with_apt gh # also replaces Ubuntu's version
  fi
}

has_github_cli_apt_repository() { [[ "$(apt-cache policy gh)" == *cli.github.com* ]]; }

add_github_cli_apt_repository() {
  local keyring=/etc/apt/keyrings/githubcli-archive-keyring.gpg
  install_packages curl
  sudo mkdir -p -m 755 /etc/apt/keyrings
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee "$keyring" >/dev/null
  sudo chmod go+r "$keyring"
  sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null \
    <<< "deb [arch=$(dpkg --print-architecture) signed-by=$keyring] https://cli.github.com/packages stable main"
}

use_github_cli_for_git_credentials() {
  if is_logged_in_to_github || log_in_to_github; then
    gh auth setup-git --hostname github.com
    ok "Git uses GitHub CLI for credentials"
  else
    warn "GitHub CLI is not logged in. Run: gh auth login, then re-run install.sh"
  fi
}

is_logged_in_to_github() { gh auth status --hostname github.com >/dev/null 2>&1; }

log_in_to_github() { [ -t 0 ] && gh auth login --hostname github.com --git-protocol https --web; }

install_github_cli
use_github_cli_for_git_credentials
