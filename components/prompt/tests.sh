# Tests of what the bash and zsh prompts show.
# shellcheck shell=bash
# shellcheck disable=SC2016 # expanded by the shell under test

test_bash_prompt_shows_the_directory_and_branch() {
  create_directories_to_visit
  check_equal "in a repository" "repository (feature) >" "$(bash_prompt_in repository)"
  check_equal "outside one" "elsewhere >" "$(bash_prompt_in elsewhere)"
}

bash_prompt_in() {
  echo '. "$ROOT/components/prompt/shell.sh"; . "$ROOT/components/prompt/shell.bash"' > "$SANDBOX_HOME/.bashrc"
  in_directory "$1" "$BASH" -i 2>&1 | sed -n 's/ >.*/ >/p'
}

test_zsh_prompt_shows_the_directory_and_branch() {
  if skip_if_missing zsh; then
    return
  fi
  create_directories_to_visit
  check_equal "in a repository" "repository (feature) >" "$(zsh_prompt_in repository)"
  check_equal "outside one" "elsewhere >" "$(zsh_prompt_in elsewhere)"
}

zsh_prompt_in() {
  in_directory "$1" zsh -c \
    '. "$ROOT/components/prompt/shell.sh"; . "$ROOT/components/prompt/shell.zsh"; print -P "$PROMPT"' |
    sed $'s/\033[^m]*m//g' | tail -1
}

create_directories_to_visit() {
  mkdir "$SANDBOX/elsewhere"
  in_sandbox git init -q "$SANDBOX/repository"
  in_sandbox git -C "$SANDBOX/repository" symbolic-ref HEAD refs/heads/feature
}

in_directory() {
  local directory="$1" colorless_terminal=dumb
  shift
  (cd "$SANDBOX/$directory" && in_sandbox ROOT="$ROOT" TERM="$colorless_terminal" "$@")
}
