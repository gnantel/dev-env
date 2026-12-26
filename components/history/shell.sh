# Gives each tmux pane its own history file, so that a restored session gets
# its own history back. Shells outside tmux share one file.
# shellcheck shell=bash

# Stops macOS Terminal from switching to its own per-window history files.
# shellcheck disable=SC2034 # read by macOS
SHELL_SESSION_HISTORY=0

DEV_ENV_HISTORY_SIZE=10000

# A restored window starts at a temporary position, where its shell would load
# the wrong history and later save it over the right one.
dev_env_wait_for_session_restore() {
  local attempts_left=100
  while dev_env_tmux_is_restoring && [ "$attempts_left" -gt 0 ]; do
    sleep 0.1
    attempts_left=$((attempts_left - 1))
  done
}

dev_env_tmux_is_restoring() {
  local restore_pid
  restore_pid="$(tmux show-option -gqv @dev_env_restore_pid 2>/dev/null)"
  [ -n "$restore_pid" ] && kill -0 "$restore_pid" 2>/dev/null
}

if [ -n "${TMUX_PANE:-}" ]; then
  dev_env_wait_for_session_restore
fi
unset -f dev_env_wait_for_session_restore dev_env_tmux_is_restoring

dev_env_history_file() {
  local shell_name="$1" pane_reported_by_tmux
  if [ -z "${TMUX_PANE:-}" ]; then
    dev_env_managed_history_file "$shell_name" no_tmux
    return
  fi

  pane_reported_by_tmux="$(tmux display-message -t "$TMUX_PANE" -p '#S:#I:#P' 2>/dev/null)"
  if [ -n "$pane_reported_by_tmux" ]; then
    dev_env_managed_history_file "$shell_name" "tmux_$pane_reported_by_tmux"
  else
    dev_env_current_history_file "$shell_name"
  fi
}

dev_env_managed_history_file() {
  local shell_name="$1" owner="$2"
  # tmux allows slashes in session names.
  printf '%s\n' "$(dev_env_history_directory "$shell_name")/${shell_name}_history_${owner//\//%2F}"
}

dev_env_history_directory() { printf '%s\n' "$HOME/.${1}_history.d"; }

dev_env_current_history_file() { printf '%s\n' "${HISTFILE:-$HOME/.${1}_history}"; }

# False once the user points HISTFILE elsewhere or unsets it to stop saving.
dev_env_manages_history() { [[ "${HISTFILE:-}" == "$(dev_env_history_directory "$1")/"* ]]; }
