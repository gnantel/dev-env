# Links the tunnel command into ~/.local/bin.
# shellcheck shell=bash

# Through the link that every install updates, because re-running install.sh
# after moving the checkout skips the optional components.
link_to_checkout "$CONFIG_LINK/components/tunnel/tunnel.sh" "$HOME/.local/bin/tunnel"
ok "tunnel command linked"
