# Tests of installing Homebrew itself. Skipped where a real one is installed,
# because the scripts would find and use it.
# shellcheck shell=bash

test_missing_homebrew_is_installed_first() {
  if has_real_homebrew; then
    echo "  skipped: Homebrew is installed"
    return
  fi
  fake uname 'echo Darwin'
  rm "$SANDBOX/bin/brew"
  fake curl "echo cp '$SANDBOX/bin/sudo' '$SANDBOX/bin/brew'"
  check "install succeeds" install_dev_env
  check "downloads the installer" grep -q "^curl .*Homebrew/install" "$CALLS"
  check "uses the new Homebrew" grep -q "^brew list" "$CALLS"
}

has_real_homebrew() {
  (source "$ROOT/components/homebrew/shell.sh" && command -v brew >/dev/null)
}
