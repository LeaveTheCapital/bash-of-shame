# Personal repository shortcuts.
#
# Keep paths relative to $HOME so these aliases work across machines.
alias oxi='cd "$HOME/code/oxi-e16-lua-scripts"'

alias ls='ls -Fa --color=auto --show-control-chars'
alias ll='ls -l'

function cd {
    builtin cd "$@" && ls
}
alias addal='code ~/.zshrc'
alias listal="grep '^alias ' ~/.zshrc | sort"
alias gst='git status'
alias gco='git checkout'

alias glld='git log --pretty=format:"%C(yellow)%h\\ %ad%Cred%d\\ %Creset%s%Cgreen\\ [%cn]" --decorate --date=relative'
