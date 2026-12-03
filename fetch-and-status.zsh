#!/usr/bin/env zsh

if (( $# > 1 )); then
  print -u2 -r -- 'Usage: fetch-and-status [directory]'
  exit 2
fi

root_dir=${1-$HOME/code}
if [[ ! -d "$root_dir" || ! -r "$root_dir" || ! -x "$root_dir" ]]; then
  print -u2 -r -- "Cannot read directory: $root_dir"
  exit 2
fi

failed=0

for repo in "$root_dir"/*(/N); do
  [[ -e "$repo/.git" ]] || continue

  print -r -- ""
  print -r -- "==> $repo"
  git -C "$repo" fetch || failed=1
  git -C "$repo" status || failed=1
done

exit $failed
