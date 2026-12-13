# Personal repository shortcuts.
#
# Keep paths relative to $HOME so these aliases work across machines.
alias oxi='cd "$HOME/code/oxi"'
alias tda='cd "$HOME/code/tda"'
alias tr6s-studio='cd "$HOME/code/tr6s-studio"'
alias tdaw='cd "$HOME/code/TDAwebsite"'
alias TDAwebsite='cd "$HOME/code/TDAwebsite"'
alias bash-of-shame='cd "$HOME/code/bash-of-shame"'
alias pimidi='cd "$HOME/code/pimidi"'
alias zona='cd "$HOME/code/zona"'

alias ls='ls -Fa --color=auto --show-control-chars'
alias ll='ls -l'

function cd {
    builtin cd "$@" && ls
}
alias addal='code ~/.zshrc'
alias listal="grep -E '^(alias |[[:alpha:]][[:alnum:]_]*\\(\\))' \"\${ZDOTDIR:-\$HOME}/.zshrc\" | sort"
alias gst='git status'
alias gco='git checkout'

alias glld='git log --pretty=format:"%C(yellow)%h\\ %ad%Cred%d\\ %Creset%s%Cgreen\\ [%cn]" --decorate --date=relative'
