# Personal repository shortcuts. Relative to $HOME
alias bash-of-shame='cd "$HOME/code/bash-of-shame"'
alias tda='cd "$HOME/code/tda"'
alias tdaw='cd "$HOME/code/TDAwebsite"'
alias tdawebsite='cd "$HOME/code/TDAwebsite"'
alias tr6s-studio='cd "$HOME/code/tr6s-studio"'
alias tr6s-editor='cd "$HOME/code/tr6s-editor"'
alias oxi='cd "$HOME/code/oxi"'
alias pimidi='cd "$HOME/code/pimidi"'
alias zona='cd "$HOME/code/zona"'

# cd and ls
alias ls='ls -Fa --color=auto --show-control-chars'
alias ll='ls -l'
function cd {
    builtin cd "$@" && ls
}

# meta aliases
alias addal='code ~/.zshrc'
alias listal="grep -E '^(alias |[[:alpha:]][[:alnum:]_]*\\(\\))' \"\${ZDOTDIR:-\$HOME}/.zshrc\" | sort"

# git
alias gst='git status'
alias gco='git checkout'
alias glld='git log --pretty=format:"%C(yellow)%h\\ %ad%Cred%d\\ %Creset%s%Cgreen\\ [%cn]" --decorate --date=relative'
