# Tests of the per-pane history, in real interactive shells.
# shellcheck shell=bash
# shellcheck disable=SC2016 # expanded by the shell under test

RUN_BASH_PROMPT_HOOKS='eval "$PROMPT_COMMAND"'
RUN_ZSH_PROMPT_HOOKS='for hook in $precmd_functions; do $hook; done'

test_bash_history_is_kept_per_pane() { check_history_per_pane "$BASH" bash; }

test_zsh_history_is_kept_per_pane() {
  if skip_if_missing zsh; then
    return
  fi
  check_history_per_pane zsh zsh
}

test_bash_history_follows_a_renamed_session() {
  local load_as_bash_does_without_c='history -r'
  check_history_follows_rename "$BASH" bash \
    "$load_as_bash_does_without_c; history -s remembered" "$RUN_BASH_PROMPT_HOOKS"
  check_equal "copies" 1 \
    "$(grep -c remembered "$SANDBOX_HOME/.bash_history.d/bash_history_tmux_new:0:0")"
}

test_zsh_history_follows_a_renamed_session() {
  if skip_if_missing zsh; then
    return
  fi
  check_history_follows_rename zsh zsh 'print -s remembered' "$RUN_ZSH_PROMPT_HOOKS"
}

test_history_waits_for_a_session_restore() {
  echo $$ > "$SANDBOX/restore_pid"
  fake tmux "cd '$SANDBOX'
    case \"\$1\" in
      show-option) cat restore_pid; if [ -e polled ]; then : > restore_pid; fi; touch polled ;;
      display-message) if [ -s restore_pid ]; then echo temporary:0:0; else echo restored:3:0; fi ;;
    esac"
  check_equal "file" "$SANDBOX_HOME/.bash_history.d/bash_history_tmux_restored:3:0" \
    "$(in_shell_with_history TMUX_PANE=%1 "$BASH" 'echo "$HISTFILE"')"
}

test_bash_history_stays_off_once_disabled() { check_history_stays_off "$BASH" "$RUN_BASH_PROMPT_HOOKS"; }

test_zsh_history_stays_off_once_disabled() {
  if skip_if_missing zsh; then
    return
  fi
  check_history_stays_off zsh "$RUN_ZSH_PROMPT_HOOKS"
}

test_bash_saves_each_command_and_keeps_its_status() {
  local exit_without_saving='kill -9 $$'
  check_equal "status" 3 "$(in_shell_with_history "$BASH" \
    "history -s remembered; (exit 3); $RUN_BASH_PROMPT_HOOKS; echo \$?; $exit_without_saving")"
  check "command saved" grep -q remembered "$SANDBOX_HOME/.bash_history.d/bash_history_no_tmux"
}

check_history_per_pane() {
  local shell_path="$1" shell_name="$2"
  check_equal "outside tmux" "$SANDBOX_HOME/.${shell_name}_history.d/${shell_name}_history_no_tmux" \
    "$(in_shell_with_history "$shell_path" 'echo "$HISTFILE"')"
  fake tmux 'echo work/dev:1:2'
  check_equal "in a pane" "$SANDBOX_HOME/.${shell_name}_history.d/${shell_name}_history_tmux_work%2Fdev:1:2" \
    "$(in_shell_with_history TMUX_PANE=%1 "$shell_path" 'echo "$HISTFILE"')"
  fake tmux 'exit 1'
  check_equal "when tmux stops answering" current \
    "$(in_shell_with_history TMUX_PANE=%1 "$shell_path" "HISTFILE=current; dev_env_history_file $shell_name")"
  check "the user's own file keeps its size limit" is_refused \
    in_shell_with_history TMUX_PANE=%1 "$shell_path" '[ "$HISTSIZE" = "$DEV_ENV_HISTORY_SIZE" ]'
}

check_history_stays_off() {
  local shell_path="$1" run_prompt_hooks="$2"
  check_equal "history file" "" \
    "$(in_shell_with_history "$shell_path" "unset HISTFILE; $run_prompt_hooks; echo \"\$HISTFILE\"")"
}

check_history_follows_rename() {
  local shell_path="$1" shell_name="$2" remember="$3" run_prompt_hooks="$4"
  echo old:0:0 > "$SANDBOX/pane"
  fake tmux "cat '$SANDBOX/pane'"
  in_shell_with_history TMUX_PANE=%1 "$shell_path" \
    "$remember; echo new:0:0 > '$SANDBOX/pane'; $run_prompt_hooks; $run_prompt_hooks"
  check "history moved" grep -q remembered \
    "$SANDBOX_HOME/.${shell_name}_history.d/${shell_name}_history_tmux_new:0:0"
}

in_shell_with_history() {
  local script="${!#}"
  local assignments_and_shell=("${@:1:$#-1}")
  echo '. "$ROOT/components/history/shell.sh"; . "$ROOT/components/history/shell.bash"' > "$SANDBOX_HOME/.bashrc"
  echo '. "$ROOT/components/history/shell.sh"; . "$ROOT/components/history/shell.zsh"' > "$SANDBOX_HOME/.zshrc"
  in_sandbox ROOT="$ROOT" "${assignments_and_shell[@]}" -i -c "$script" 2>/dev/null
}
