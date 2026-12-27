# Installs GNOME Keyring, where command-line tools store credentials. Only for
# WSL: a desktop login already provides it on Ubuntu, and macOS has Keychain.
# shellcheck shell=bash

install_packages gnome-keyring libsecret-tools

if systemctl --user enable --now gnome-keyring-daemon.socket 2>/dev/null; then
  ok "GNOME Keyring service enabled"
else
  warn "Could not enable the GNOME Keyring service. Is systemd enabled in /etc/wsl.conf?"
fi
