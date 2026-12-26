# Puts Homebrew on the PATH: macOS doesn't look in /opt/homebrew, where it is
# installed on Apple silicon. Intel Macs use /usr/local.
# shellcheck shell=bash

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi
