# Tests of the Copilot CLI install.
# shellcheck shell=bash
# shellcheck disable=SC2016 # expanded by the fake installer

test_copilot_cli_is_installed_in_the_home_folder() {
  fake uname 'echo Linux'
  echo 'mkdir -p "$PREFIX/bin" && touch "$PREFIX/bin/copilot"' > "$SANDBOX/installer"
  fake curl "cat '$SANDBOX/installer'"
  check "install succeeds" install_where_copilot_is_missing
  check "it is in ~/.local/bin" [ -f "$SANDBOX_HOME/.local/bin/copilot" ]
}

test_failed_copilot_cli_download_stops_the_install() {
  fake uname 'echo Linux'
  fake curl 'exit 1'
  check "install fails" is_refused install_where_copilot_is_missing
}

test_installed_copilot_cli_is_not_downloaded_again() {
  fake uname 'echo Linux'
  fake copilot 'exit 0'
  check "install succeeds" install_components_by_name copilot-cli
  check "nothing is downloaded" has_no_call "^curl"
}

install_where_copilot_is_missing() {
  in_sandbox PATH="$SANDBOX/bin:/usr/bin:/bin" PREFIX=/elsewhere "$BASH" "$ROOT/install.sh" copilot-cli
}
