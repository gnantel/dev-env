# A throwaway home directory, and fakes for every command that would install
# something. The fakes log their arguments to $CALLS.
# shellcheck shell=bash
# shellcheck disable=SC2016 # the fakes expand their own arguments

create_sandbox() {
  SANDBOX="$(mktemp -d)"
  CALLS="$SANDBOX/calls"
  mkdir -p "$SANDBOX/bin" "$SANDBOX/home"
  touch "$CALLS"
  fake sudo 'exit 0'
  fake apt-get 'exit 0'
  fake dpkg-query 'exit 1'
}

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
  env -u WSL_DISTRO_NAME HOME="$SANDBOX/home" PATH="$SANDBOX/bin:$PATH" "$@" </dev/null
}

remove_sandbox() { rm -rf "$SANDBOX"; }
