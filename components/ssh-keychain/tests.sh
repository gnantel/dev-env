# Tests of the SSH keychain setup.
# shellcheck shell=bash
# shellcheck disable=SC2016 # expanded by the shell under test

test_macos_ssh_keychain_is_configured_once() {
  fake uname 'echo Darwin'
  mkdir "$SANDBOX_HOME/.ssh"
  echo 'Host mine' > "$SANDBOX_HOME/.ssh/config"
  check "install succeeds" install_components_by_name ssh-keychain
  check "second install succeeds" install_components_by_name ssh-keychain
  check_equal "configured once" 1 "$(grep -c "UseKeychain yes" "$SANDBOX_HOME/.ssh/config")"
  check_equal "own settings stay first" "Host mine" "$(head -1 "$SANDBOX_HOME/.ssh/config")"
}

test_linux_shells_share_an_agent_once_there_is_a_key() {
  fake uname 'echo Linux'
  fake keychain 'echo "SSH_AUTH_SOCK=/shared/agent"'
  check_equal "agent without a key" /system/agent "$(ssh_agent_in_new_shell)"
  create_ssh_key
  check_equal "agent with a key" /shared/agent "$(ssh_agent_in_new_shell)"
}

test_macos_shells_keep_the_system_agent() {
  fake uname 'echo Darwin'
  fake keychain 'echo "SSH_AUTH_SOCK=/shared/agent"'
  create_ssh_key
  check_equal "agent" /system/agent "$(ssh_agent_in_new_shell)"
}

create_ssh_key() {
  mkdir "$SANDBOX_HOME/.ssh"
  touch "$SANDBOX_HOME/.ssh/id_ed25519"
}

ssh_agent_in_new_shell() {
  in_sandbox ROOT="$ROOT" SSH_AUTH_SOCK=/system/agent "$BASH" -c \
    '. "$ROOT/components.sh"; . "$ROOT/components/ssh-keychain/shell.sh"; echo "$SSH_AUTH_SOCK"'
}
