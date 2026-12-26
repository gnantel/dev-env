# Per-pane history for bash, saved after every command.

# Shells outside tmux share a file: they must add to it, not overwrite it.
shopt -s histappend

# bash loads this file itself once the startup files have run.
HISTFILE="$(dev_env_history_file bash)"
if dev_env_manages_history bash; then
  mkdir -p -m 700 "$(dirname "$HISTFILE")"
  # Equal, because only what is in memory moves along with a pane.
  HISTSIZE="$DEV_ENV_HISTORY_SIZE"
  HISTFILESIZE="$DEV_ENV_HISTORY_SIZE"
  # bash 3.2 saves nothing before it exits if it started with an empty history.
  [ -s "$HISTFILE" ] || (umask 077 && echo : >> "$HISTFILE")
fi

dev_env_save_history() {
  # Prompt hooks that run after this one may show the last command's status.
  local last_status=$?
  if dev_env_manages_history bash; then
    dev_env_save_to_pane_history
  fi
  return "$last_status"
}

dev_env_save_to_pane_history() {
  local pane_file
  pane_file="$(dev_env_history_file bash)"
  if [ "$HISTFILE" = "$pane_file" ]; then
    history -a
  else
    dev_env_move_history_to "$pane_file"
  fi
}

dev_env_move_history_to() {
  if history -w "$1"; then
    HISTFILE="$1"
    history -a /dev/null # or the next save repeats the last command
  fi
}

case "${PROMPT_COMMAND:-}" in
  *dev_env_save_history*) ;;
  *) PROMPT_COMMAND="dev_env_save_history${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
esac
