# Loads every component's shell integration into an interactive bash or zsh.
# Sourced by the shell startup file: shell.sh of a component is loaded in both
# shells, shell.bash and shell.zsh only in their own.
# shellcheck shell=bash

case $- in
  *i*) ;;
  *) return 0 ;;
esac

DEV_ENV_ROOT="$HOME/.config/dev-env"
. "$DEV_ENV_ROOT/components.sh"

dev_env_load_shell_integration() {
  local shell_name=bash component
  if [ -n "${ZSH_VERSION:-}" ]; then
    shell_name=zsh
  fi

  for component in $(dev_env_default_components "$(dev_env_platform)"); do
    dev_env_load_component "$component" "$shell_name"
  done
}

dev_env_load_component() {
  local component="$1" shell_name="$2" file_name script
  for file_name in shell.sh "shell.$shell_name"; do
    script="$DEV_ENV_ROOT/components/$component/$file_name"
    if [ -f "$script" ]; then
      # shellcheck source=/dev/null
      . "$script"
    fi
  done
}

dev_env_load_shell_integration
unset -f dev_env_load_shell_integration dev_env_load_component
unset DEV_ENV_ROOT
