# Prompt with the directory in blue and the Git branch; the terminal title
# shows the full path. Mirrors shell.bash.

setopt PROMPT_SUBST
PROMPT=$'\n%B%F{blue}%1~%f%b$(__git_ps1) >'

dev_env_set_terminal_title() {
  if dev_env_terminal_has_title; then
    print -Pn '\e]0;%~\a'
  fi
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd dev_env_set_terminal_title
