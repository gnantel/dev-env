#!/usr/bin/env bash
# Sets up the development environment and hooks it into the shell. With
# arguments, installs only the named components:
#   install.sh [component...]
# Safe to re-run at any time.
# Must stay compatible with bash 3.2, the version macOS ships.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_LINK="$HOME/.config/dev-env"

source "$ROOT/output.sh"
source "$ROOT/components.sh"
source "$ROOT/run-components.sh"
source "$ROOT/packages.sh"

main() {
  PLATFORM="$(require_platform)"
  if [ $# -eq 0 ]; then
    install_default_components
  else
    install_named_components "$@"
  fi
  link_checkout
  hook_into_shell
  info "Done. Open a new shell to pick up the changes."
}

install_default_components() {
  info "Setting up $PLATFORM"
  # shellcheck disable=SC2046 # one argument per component
  run_components install $(dev_env_default_components "$PLATFORM")
  info "Optional components, installed with install.sh <component>: $(dev_env_optional_components)"
}

install_named_components() {
  local component
  for component in "$@"; do
    require_known_component "$component"
  done
  # shellcheck disable=SC2046 # one argument per component
  run_components install $(dev_env_prerequisites "$PLATFORM") "$@"
}

require_known_component() {
  local available component
  available="$(dev_env_components "$PLATFORM")"
  for component in $available; do
    if [ "$component" = "$1" ]; then
      return
    fi
  done
  warn "Unknown component: $1. Available on $PLATFORM: $available"
  return 1
}

# The shell startup file refers to this link, so the checkout can move:
# re-running install.sh from its new location is enough.
link_checkout() {
  if [ "$ROOT" -ef "$CONFIG_LINK" ]; then
    return
  fi
  link_to_checkout "$ROOT" "$CONFIG_LINK"
}

link_to_checkout() {
  local source_path="$1" link="$2"
  if exists_as_non_link "$link"; then
    warn "$link is not a link to this checkout: move it away, then re-run"
    return 1
  fi
  mkdir -p "$(dirname "$link")"
  ln -sfn "$source_path" "$link"
}

exists_as_non_link() { [ -e "$1" ] && [ ! -L "$1" ]; }

hook_into_shell() {
  local startup_file
  # shellcheck disable=SC2016 # $HOME is expanded by the startup file
  local hook='[ -r "$HOME/.config/dev-env/shell.sh" ] && . "$HOME/.config/dev-env/shell.sh"'
  startup_file="$(shell_startup_file)"

  if grep -qF "$hook" "$startup_file" 2>/dev/null; then
    ok "Shell integration already in $startup_file"
    return
  fi
  printf '\n# Development environment (dev-env)\n%s\n' "$hook" >> "$startup_file"
  ok "Shell integration added to $startup_file"
}

shell_startup_file() {
  case "$(basename "${SHELL:-bash}")" in
    zsh) echo "${ZDOTDIR:-$HOME}/.zshrc" ;;
    *) bash_startup_file ;;
  esac
}

# macOS terminals start login shells, which skip .bashrc and read only the
# first of these files that exists.
bash_startup_file() {
  if [ "$PLATFORM" != macos ]; then
    echo "$HOME/.bashrc"
    return
  fi

  local candidate
  for candidate in "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile"; do
    if [ -f "$candidate" ]; then
      echo "$candidate"
      return
    fi
  done
  echo "$HOME/.bash_profile"
}

main "$@"
