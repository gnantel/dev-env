# Installs GitHub CLI and makes it Git's credential helper for GitHub.
# On Ubuntu it comes from GitHub's own apt repository, because Ubuntu's version
# is old.
# shellcheck shell=bash

install_github_cli() {
  if [ "$PLATFORM" = macos ]; then
    install_packages gh
  else
    install_from_apt_repository github-cli.gpg \
      https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      "https://cli.github.com/packages stable main" gh
  fi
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
