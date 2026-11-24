unalias deltap deltanp 2>/dev/null
_deltap() {
  setopt localoptions pipefail
  local paging="$1"
  shift
  if (( $# != 1 )); then
    print -u2 "Usage: deltap <file> for paged or deltanp <file> for no pager"
    return 2
  fi

  local file="${1:A}"
  local directory="${file:h}"
  if git -C "$directory" rev-parse --show-toplevel >/dev/null 2>&1 &&
     git -C "$directory" ls-files --error-unmatch -- ":(literal)$file" >/dev/null 2>&1 &&
     git -C "$directory" rev-parse --verify HEAD >/dev/null 2>&1; then
    git -C "$directory" --no-pager diff --quiet --no-ext-diff HEAD -- ":(literal)$file"
    local diff_status=$?
    if (( diff_status == 1 )); then
      git -C "$directory" --no-pager diff --no-ext-diff --color=always --unified=1000000 HEAD -- ":(literal)$file" | delta --paging="$paging"
      return
    elif (( diff_status != 0 )); then
      return "$diff_status"
    fi
  fi

  bat --style=plain --theme=SetiMonokai --paging="$paging" -- "$file"
}
deltap() { _deltap auto "$@"; }
deltanp() { _deltap never "$@"; }

if (( $+functions[compdef] )); then
  compdef _files deltap deltanp
fi
