# A throwaway home directory, and fakes for every command that would install
# something. The fakes log their arguments to $CALLS.
# shellcheck shell=bash
# shellcheck disable=SC2016 # the fakes expand their own arguments

create_sandbox() {
  SANDBOX="$(mktemp -d)"
  SANDBOX_HOME="$SANDBOX/home"
  CALLS="$SANDBOX/calls"
  mkdir -p "$SANDBOX/bin" "$SANDBOX_HOME"
  touch "$CALLS"
  suppress_ubuntu_sudo_hint
  local command_name
  for command_name in sudo apt-get brew curl; do
    fake "$command_name" 'exit 0'
  done
  fake dpkg-query 'exit 1'
}

suppress_ubuntu_sudo_hint() { touch "$SANDBOX_HOME/.sudo_as_admin_successful"; }

fake() {
  local command_name="$1" behaviour="$2"
  printf '#!/bin/bash\necho "$(basename "$0") $*" >> "%s"\n%s\n' "$CALLS" "$behaviour" \
    > "$SANDBOX/bin/$command_name"
  chmod +x "$SANDBOX/bin/$command_name"
}

install_dev_env() { in_sandbox "$@" "$BASH" "$ROOT/install.sh"; }

install_components_by_name() { in_sandbox "$BASH" "$ROOT/install.sh" "$@"; }

update_dev_env() { in_sandbox "$BASH" "$ROOT/update.sh"; }

in_sandbox() {
  env -u ZDOTDIR -u PROMPT_COMMAND -u WSL_DISTRO_NAME \
    -u XDG_CONFIG_HOME -u GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM=1 \
    HOME="$SANDBOX_HOME" PATH="$SANDBOX/bin:$PATH" SHELL=/bin/bash "$@" </dev/null
}

remove_sandbox() { rm -rf "$SANDBOX"; }
