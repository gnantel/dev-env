# Lets the install and update scripts find Homebrew in a shell that doesn't have
# it on the PATH yet.
# shellcheck shell=bash

has_brew() { command -v brew >/dev/null; }

has_brew || source "$ROOT/components/homebrew/shell.sh"
