# Updates tmux plugins. tmux itself is updated by the package manager.
# shellcheck shell=bash

source "$ROOT/components/tmux/plugin-manager.sh"

update_tmux_plugins() {
  local output
  if output="$("$TPM_DIR/bin/update_plugins" all 2>&1)" && has_no_failed_update "$output"; then
    ok "tmux plugins updated"
  else
    warn "$output"
    warn "Could not update tmux plugins. Press prefix + U inside tmux to retry"
  fi
}

# The plugin manager exits successfully even when a plugin was not updated.
has_no_failed_update() { [[ "$1" != *"update fail"* ]]; }

update_tmux_plugins
