# Asks for the SSH key's passphrase once instead of on every use: until reboot
# on Linux (keychain), and once ever on macOS (Apple's Keychain).
# shellcheck shell=bash

use_apple_keychain_for_ssh() {
  local config="$HOME/.ssh/config" marker="# Added by dev-env ssh-keychain"
  if grep -qxF "$marker" "$config" 2>/dev/null; then
    ok "SSH already uses Apple's Keychain"
    return
  fi

  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  # At the end, because ssh uses the first value it finds: settings for specific
  # hosts keep priority. Homebrew's ssh doesn't know UseKeychain and would fail.
  printf '\n%s\nHost *\n  IgnoreUnknown UseKeychain\n  UseKeychain yes\n  AddKeysToAgent yes\n' \
    "$marker" >> "$config"
  chmod 600 "$config"
  ok "SSH uses Apple's Keychain"
}

if [ "$PLATFORM" = macos ]; then
  use_apple_keychain_for_ssh
else
  install_packages keychain
fi
[ -f "$HOME/.ssh/id_ed25519" ] || warn "$HOME/.ssh/id_ed25519 is missing. Create it with: ssh-keygen -t ed25519"
