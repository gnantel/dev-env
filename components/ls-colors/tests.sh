# Tests of the ls colours. The Linux ones look at what GNU ls prints, so they
# are skipped where it is missing (macOS).
# shellcheck shell=bash
# shellcheck disable=SC2016 # expanded by the shell under test

test_macos_ls_uses_the_custom_colours() {
  fake uname 'echo Darwin'
  check_equal "directory and symlink" "1 gxEx" \
    "$(with_ls_colors 'echo "$CLICOLOR ${LSCOLORS:0:4}"')"
  check_equal "directories writable by others" acac "$(with_ls_colors 'echo "${LSCOLORS:18}"')"
}

test_linux_ls_uses_the_custom_colours() {
  if skip_if_missing dircolors; then
    return
  fi
  fake uname 'echo Linux'
  mkdir -m 755 "$SANDBOX_HOME/folder"
  mkdir -m 1755 "$SANDBOX_HOME/sticky"
  mkdir -m 777 "$SANDBOX_HOME/shared"
  ln -s folder "$SANDBOX_HOME/link"
  check_equal "directory" 1 "$(count_listed '00;36mfolder')"
  check_equal "sticky directory" 1 "$(count_listed '00;36msticky')"
  check_equal "directory writable by others" 1 "$(count_listed '30;42mshared')"
  check_equal "symlink" 1 "$(count_listed '01;34mlink')"
}

count_listed() { with_ls_colors 'command ls --color=always "$HOME"' | grep -c "$1"; }

with_ls_colors() {
  in_sandbox ROOT="$ROOT" TERM=xterm-256color "$BASH" -c \
    '. "$ROOT/components.sh"; . "$ROOT/components/ls-colors/shell.sh"; '"$1"
}
