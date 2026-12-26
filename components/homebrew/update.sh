# Updates everything installed with Homebrew.
# shellcheck shell=bash

source "$ROOT/components/homebrew/ensure-on-path.sh"

brew update
brew upgrade
ok "Homebrew packages updated"
