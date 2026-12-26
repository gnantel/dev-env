# Installs Git and sets global preferences. The identity is asked for rather
# than stored here: it differs per machine and this repository is public.
# shellcheck shell=bash

configure_git() {
  git config --global init.defaultBranch main
  git config --global pull.rebase true
  git config --global core.editor vim
  ensure_git_identity user.name "Name for Git commits"
  ensure_git_identity user.email "Email for Git commits"
  ok "Git configured"
}

ensure_git_identity() {
  local key="$1" question="$2" answer=""
  if [ -n "$(git_setting_outside_any_repository "$key")" ]; then
    return
  fi

  if [ -t 0 ]; then
    read -r -p "$question: " answer || true
  fi
  if [ -n "$answer" ]; then
    git config --global "$key" "$answer"
  else
    warn "Git $key is not set. Run: git config --global $key <value>"
  fi
}

git_setting_outside_any_repository() { git -C / config "$1"; }

# The editor set above comes with macOS. Elsewhere cli-tools has it too, but
# `install.sh git` runs without cli-tools.
if [ "$PLATFORM" = macos ]; then
  install_packages git
else
  install_packages git vim
fi
configure_git
