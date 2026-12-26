# Installs tmux, its configuration and its plugins.
# shellcheck shell=bash

source "$ROOT/components/tmux/plugin-manager.sh"

link_tmux_config() {
  local source_file="$ROOT/components/tmux/tmux.conf" target="$HOME/.tmux.conf"
  # The plugin manager would read this one instead.
  back_up_tmux_config "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf"
  if [ "$source_file" -ef "$target" ]; then
    ok "tmux configuration already linked"
    return
  fi
  back_up_tmux_config "$target"
  ln -sfn "$source_file" "$target"
  ok "tmux configuration linked"
}

back_up_tmux_config() {
  local config="$1" backup
  if [ -f "$config" ]; then
    backup="$config.bak-$(date +%Y%m%d-%H%M%S)"
    mv "$config" "$backup"
    warn "Existing tmux configuration moved to $backup"
  fi
}

install_tmux_plugins() {
  [ -d "$TPM_DIR" ] || git clone -q --depth 1 https://github.com/tmux-plugins/tpm "$TPM_DIR"
  # The plugin installer asks a running tmux server for its settings, so that
  # server must have loaded this configuration. Loading it again afterwards
  # activates the plugins there.
  load_config_into_running_tmux
  if "$TPM_DIR/bin/install_plugins"; then
    load_config_into_running_tmux
    ok "tmux plugins installed"
  else
    warn "Could not install tmux plugins. Press prefix + I inside tmux to retry"
  fi
}

load_config_into_running_tmux() {
  tmux source-file "$HOME/.tmux.conf" 2>/dev/null || true
}

install_packages tmux
link_tmux_config
install_tmux_plugins
