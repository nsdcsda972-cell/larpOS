# Prompt
PS1='\[\e[38;5;74m\]\u\[\e[0m\] \[\e[38;5;245m\]\w\[\e[0m\] \[\e[38;5;74m\]$\[\e[0m\] '

# Aliases
alias ls='ls --color=auto'
alias ll='ls -la'
alias la='ls -A'
alias gs='git status'
alias update='sudo pacman -Syu'
alias myip='curl -s ifconfig.me'
alias scan='sudo nmap'

# Path
export PATH="$HOME/.local/bin:$PATH"
export EDITOR="zed"
