# Unlocks the GNOME keyring from the first shell after a restart, since WSL has
# no desktop login to do it. Without a keyring yet, the same dialog creates it.
# shellcheck shell=bash

# Shells that programs start in the background have no terminal and must not block.
dev_env_can_show_keyring_dialog() { [ -n "${DISPLAY:-}" ] && [ -t 0 ]; }

dev_env_needs_keyring_dialog() { dev_env_is_keyring_locked || dev_env_is_keyring_missing; }

dev_env_is_keyring_locked() {
  [ "$(busctl --user --timeout=5 get-property \
    org.freedesktop.secrets \
    /org/freedesktop/secrets/aliases/default \
    org.freedesktop.Secret.Collection Locked 2>/dev/null)" = "b true" ]
}

dev_env_is_keyring_missing() {
  [ "$(busctl --user --timeout=5 call \
    org.freedesktop.secrets \
    /org/freedesktop/secrets \
    org.freedesktop.Secret.Service ReadAlias s default 2>/dev/null)" = 'o "/"' ]
}

dev_env_open_keyring_dialog() {
  echo "Opening the keyring's dialog. It could be on another desktop."
  # The dialog is started by D-Bus, which doesn't know this shell's display.
  dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY 2>/dev/null
  # Saving something opens the dialog. Looking up a missing secret doesn't.
  printf unlocked | secret-tool store --label="dev-env keyring unlock" dev-env unlock
}

if dev_env_can_show_keyring_dialog && dev_env_needs_keyring_dialog; then
  dev_env_open_keyring_dialog
fi
unset -f dev_env_can_show_keyring_dialog dev_env_needs_keyring_dialog \
  dev_env_is_keyring_locked dev_env_is_keyring_missing dev_env_open_keyring_dialog
