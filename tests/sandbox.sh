# A throwaway home directory, and fakes for every command that would install
# something or reach the real keyring. The fakes log their arguments to $CALLS.
# shellcheck shell=bash
# shellcheck disable=SC2016 # the fakes expand their own arguments

create_sandbox() {
  # The default folder on macOS is too long for the path of a socket.
  SANDBOX="$(mktemp -d /tmp/dev-env.XXXXXX)"
  SANDBOX_HOME="$SANDBOX/home"
  CALLS="$SANDBOX/calls"
  mkdir -p "$SANDBOX/bin" "$SANDBOX_HOME"
  touch "$CALLS"
  suppress_ubuntu_sudo_hint
  local command_name
  for command_name in sudo apt-get apt-cache brew curl gh systemctl tmux \
    busctl dbus-update-activation-environment secret-tool; do
    fake "$command_name" 'exit 0'
  done
  fake dpkg-query 'exit 1'
  fake_tmux_plugin_manager
}

suppress_ubuntu_sudo_hint() { touch "$SANDBOX_HOME/.sudo_as_admin_successful"; }

fake() {
  local command_name="$1" behaviour="$2"
  write_fake "$SANDBOX/bin/$command_name" "$behaviour"
}

write_fake() {
  local path="$1" behaviour="$2"
  printf '#!/bin/bash\necho "$(basename "$0") $*" >> "%s"\n%s\n' "$CALLS" "$behaviour" > "$path"
  chmod +x "$path"
}

fake_tmux_plugin_manager() {
  local scripts="$SANDBOX_HOME/.tmux/plugins/tpm/bin"
  mkdir -p "$scripts"
  write_fake "$scripts/install_plugins" 'exit 0'
  write_fake "$scripts/update_plugins" 'exit 0'
}

install_dev_env() { in_sandbox "$@" "$BASH" "$ROOT/install.sh"; }

install_components_by_name() { in_sandbox "$BASH" "$ROOT/install.sh" "$@"; }

update_dev_env() { in_sandbox "$BASH" "$ROOT/update.sh"; }

in_new_shell() {
  local environment_and_launcher=("${@:1:$#-1}") script="${!#}"
  link_checkout_in_sandbox "$ROOT"
  echo '. "$HOME/.config/dev-env/shell.sh"' > "$SANDBOX_HOME/.bashrc"
  in_sandbox "${environment_and_launcher[@]}" "$BASH" -i -c "$script" 2>/dev/null
}

link_checkout_in_sandbox() {
  mkdir -p "$SANDBOX_HOME/.config"
  ln -sfn "$1" "$SANDBOX_HOME/.config/dev-env"
}

in_sandbox() {
  env -u HISTFILE -u ZDOTDIR -u PROMPT_COMMAND -u TMUX_PANE -u WSL_DISTRO_NAME \
    -u XDG_CONFIG_HOME -u GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM=1 \
    HOME="$SANDBOX_HOME" PATH="$SANDBOX/bin:$PATH" SHELL=/bin/bash "$@" </dev/null
}

remove_sandbox() { rm -rf "$SANDBOX"; }
