# What both prompts share: __git_ps1, which shows the branch, loaded from
# wherever Git's package puts it, and which terminals get a title.
# shellcheck shell=bash

dev_env_load_git_prompt() {
  local candidate
  for candidate in \
    /usr/lib/git-core/git-sh-prompt \
    "${HOMEBREW_PREFIX:-/opt/homebrew}/etc/bash_completion.d/git-prompt.sh" \
    /Library/Developer/CommandLineTools/usr/share/git-core/git-prompt.sh; do
    if [ -r "$candidate" ]; then
      # shellcheck source=/dev/null
      . "$candidate"
      return
    fi
  done
  __git_ps1() { :; }
}

dev_env_load_git_prompt
unset -f dev_env_load_git_prompt

dev_env_terminal_has_title() {
  case "$TERM" in
    xterm* | rxvt*) ;;
    *) return 1 ;;
  esac
}
