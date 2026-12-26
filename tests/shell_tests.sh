# Tests of hooking into the shell startup files and of what they load, in real
# interactive shells.
# shellcheck shell=bash
# shellcheck disable=SC2016 # expanded by the shell under test

test_linux_bash_is_hooked_once() {
  fake uname 'echo Linux'
  check "install succeeds" install_dev_env
  check "second install succeeds" install_dev_env
  check_equal "hooks in .bashrc" 1 "$(grep -c dev-env/shell.sh "$SANDBOX_HOME/.bashrc")"
  check "the checkout is linked" [ "$SANDBOX_HOME/.config/dev-env" -ef "$ROOT" ]
}

test_installing_by_name_hooks_too() {
  fake uname 'echo Linux'
  check "install succeeds" install_components_by_name local-bin
  check ".bashrc is hooked" grep -q dev-env/shell.sh "$SANDBOX_HOME/.bashrc"
}

test_file_or_folder_in_place_of_the_link_is_refused() {
  fake uname 'echo Linux'
  mkdir -p "$SANDBOX_HOME/.config/dev-env"
  check "install fails with a folder there" is_refused install_dev_env
  rmdir "$SANDBOX_HOME/.config/dev-env"
  echo mine > "$SANDBOX_HOME/.config/dev-env"
  check "install fails with a file there" is_refused install_dev_env
  check "the file is kept" grep -qx mine "$SANDBOX_HOME/.config/dev-env"
  check "nothing is hooked" [ ! -e "$SANDBOX_HOME/.bashrc" ]
}

test_zsh_is_hooked() {
  fake uname 'echo Darwin'
  check "install succeeds" install_dev_env SHELL=/bin/zsh
  check ".zshrc is hooked" grep -q dev-env/shell.sh "$SANDBOX_HOME/.zshrc"
}

test_macos_bash_hooks_the_existing_login_file() {
  fake uname 'echo Darwin'
  touch "$SANDBOX_HOME/.profile"
  check "install succeeds" install_dev_env
  check ".profile is hooked" grep -q dev-env/shell.sh "$SANDBOX_HOME/.profile"
  check ".profile is not shadowed" [ ! -e "$SANDBOX_HOME/.bash_profile" ]
}

test_bash_loads_the_integration() {
  check_shell_integration "$BASH" bash
}

test_zsh_loads_the_integration() {
  if [ -z "$(command -v zsh)" ]; then
    echo "  skipped: zsh is not installed"
    return
  fi
  check_shell_integration zsh zsh
}

check_shell_integration() {
  local shell_path="$1" shell_name="$2"
  local startup_file="$SANDBOX_HOME/.${shell_name}rc"
  echo '. "$HOME/.config/dev-env/shell.sh"' > "$startup_file"

  link_checkout_in_sandbox "$ROOT"
  check_equal "$shell_name starts silently" "" \
    "$(in_sandbox "$shell_path" -i -c : 2>&1 | grep -v 'job control\|terminal process group')"

  link_checkout_in_sandbox "$(checkout_with_sample_component)"
  check_equal "loads the shared and $shell_name files" "shared $shell_name " \
    "$(in_sandbox "$shell_path" -i -c : 2>/dev/null)"
}

link_checkout_in_sandbox() {
  mkdir -p "$SANDBOX_HOME/.config"
  ln -sfn "$1" "$SANDBOX_HOME/.config/dev-env"
}

checkout_with_sample_component() {
  local checkout="$SANDBOX/checkout"
  mkdir -p "$checkout/components/sample"
  cp "$ROOT/shell.sh" "$checkout"
  printf '%s\n' 'dev_env_platform() { :; }' 'dev_env_default_components() { echo sample; }' \
    > "$checkout/components.sh"
  echo 'printf "shared "' > "$checkout/components/sample/shell.sh"
  echo 'printf "bash "' > "$checkout/components/sample/shell.bash"
  echo 'printf "zsh "' > "$checkout/components/sample/shell.zsh"
  echo "$checkout"
}
