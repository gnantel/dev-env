# Per-pane history for zsh, saved after every command.

setopt INC_APPEND_HISTORY

# zsh loads this file itself once the startup files have run.
HISTFILE="$(dev_env_history_file zsh)"
if dev_env_manages_history zsh; then
  mkdir -p -m 700 "$(dirname "$HISTFILE")"
  HISTSIZE="$DEV_ENV_HISTORY_SIZE"
  SAVEHIST="$DEV_ENV_HISTORY_SIZE"
fi

dev_env_follow_pane_history() {
  dev_env_manages_history zsh || return 0

  local pane_file="$(dev_env_history_file zsh)"
  if [[ "$HISTFILE" != "$pane_file" ]]; then
    dev_env_move_history_to "$pane_file"
  fi
}

dev_env_move_history_to() { fc -W "$1" && HISTFILE="$1"; }

autoload -Uz add-zsh-hook
add-zsh-hook precmd dev_env_follow_pane_history
