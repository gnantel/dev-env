# Prompt with the directory in blue and the Git branch; the terminal title
# shows the full path.

if tput setaf 1 >/dev/null 2>&1; then
  PS1='\n\[\e[34;1m\]\W\[\e[0m\]$(__git_ps1) >'
else
  PS1='\n\W$(__git_ps1) >'
fi

if dev_env_terminal_has_title; then
  PS1='\[\e]0;\w\a\]'"$PS1"
fi
