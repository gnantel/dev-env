# Installs Homebrew. Its installer asks for the password and also installs the
# Xcode Command Line Tools.
# shellcheck shell=bash

has_brew() { command -v brew >/dev/null; }

has_brew || source "$ROOT/components/homebrew/shell.sh"

if has_brew; then
  ok "Homebrew already installed"
else
  # A separate assignment, so that a failed download stops the script.
  homebrew_installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  /bin/bash -c "$homebrew_installer"
  source "$ROOT/components/homebrew/shell.sh"
  ok "Homebrew installed"
fi
