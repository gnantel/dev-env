# Shares one ssh-agent between all shells, so the passphrase is asked for only
# in the first shell after a reboot. Not on macOS, which has its own agent.
# shellcheck shell=bash

dev_env_can_share_ssh_agent() {
  [ "$(dev_env_platform)" != macos ] &&
    command -v keychain >/dev/null &&
    [ -f "$HOME/.ssh/id_ed25519" ]
}

if dev_env_can_share_ssh_agent; then
  eval "$(keychain --quiet --eval id_ed25519)"
fi
unset -f dev_env_can_share_ssh_agent
