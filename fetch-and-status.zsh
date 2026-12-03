#!/usr/bin/env zsh

usage() {
  print -u2 -r -- 'Usage: fetch-and-status [--pull] [directory]'
  exit 2
}

pull=0
directory_set=0
while (( $# )); do
  case "$1" in
    --pull) pull=1 ;;
    --) shift; break ;;
    -*) usage ;;
    *)
      (( directory_set )) && usage
      root_dir=$1
      directory_set=1
      ;;
  esac
  shift
done

if (( $# )); then
  (( $# > 1 || directory_set )) && usage
  root_dir=$1
  directory_set=1
fi

(( directory_set )) || root_dir=$HOME/code
if [[ ! -d "$root_dir" || ! -r "$root_dir" || ! -x "$root_dir" ]]; then
  print -u2 -r -- "Cannot read directory: $root_dir"
  exit 2
fi

failed=0

for repo in "$root_dir"/*(/N); do
  [[ -e "$repo/.git" ]] || continue

  print -r -- ""
  print -r -- "==> $repo"
  if git -C "$repo" fetch; then
    if (( pull )); then
      git -C "$repo" pull || failed=1
    fi
  else
    failed=1
  fi
  git -C "$repo" status || failed=1
done

exit $failed
