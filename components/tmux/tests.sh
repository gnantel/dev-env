# Tests of the tmux configuration and plugins.
# shellcheck shell=bash

test_existing_tmux_configuration_is_backed_up_once() {
  fake uname 'echo Linux'
  echo "# mine" > "$SANDBOX_HOME/.tmux.conf"
  check "install succeeds" install_components_by_name tmux
  check "second install succeeds" install_components_by_name tmux
  check "configuration is linked" [ "$SANDBOX_HOME/.tmux.conf" -ef "$ROOT/components/tmux/tmux.conf" ]
  check_equal "backups" "# mine" "$(cat "$SANDBOX_HOME"/.tmux.conf.bak-*)"
}

test_tmux_configuration_in_the_config_folder_is_backed_up() {
  fake uname 'echo Linux'
  mkdir -p "$SANDBOX_HOME/.config/tmux"
  echo "# mine" > "$SANDBOX_HOME/.config/tmux/tmux.conf"
  check "install succeeds" install_components_by_name tmux
  check_equal "backup" "# mine" "$(cat "$SANDBOX_HOME"/.config/tmux/tmux.conf.bak-*)"
  check "the original is gone" [ ! -e "$SANDBOX_HOME/.config/tmux/tmux.conf" ]
}

test_tmux_plugins_are_installed_and_updated() {
  fake uname 'echo Linux'
  check "install succeeds" install_components_by_name tmux
  check "installs the plugins" grep -q "^install_plugins" "$CALLS"
  check "update succeeds" update_dev_env
  check "updates the plugins" grep -qx "update_plugins all" "$CALLS"
}

test_failed_plugin_update_is_reported() {
  fake uname 'echo Linux'
  write_fake "$SANDBOX_HOME/.tmux/plugins/tpm/bin/update_plugins" 'echo "\"tpm\" update fail" >&2'
  check_equal "retry hints" 1 "$(update_dev_env 2>&1 | grep -c "Could not update tmux plugins")"
}
