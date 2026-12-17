#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd -P)
original_path=$PATH
real_zsh=$(PATH=$original_path command -v zsh 2>/dev/null || :)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
unset BAT_CACHE_PATH BAT_CONFIG_PATH GIT_CONFIG_GLOBAL GIT_DIR GIT_WORK_TREE
export HOME=$tmp/home
export ZDOTDIR=$tmp/zdot
export BASH_OF_SHAME_BIN_DIR=$tmp/user-bin
export BAT_CONFIG_DIR=$tmp/bat-config
export XDG_CONFIG_HOME=$tmp/xdg-config XDG_CACHE_HOME=$tmp/xdg-cache
export GIT_CONFIG_NOSYSTEM=1
mkdir -p "$HOME" "$ZDOTDIR" "$BASH_OF_SHAME_BIN_DIR" "$BAT_CONFIG_DIR/themes"
cp "$root/pret/themes/SetiMonokai.tmTheme" "$BAT_CONFIG_DIR/themes/other.tmTheme"

checkout=$tmp/'clone [special].repo'
git clone -q --bare "$root" "$tmp/origin.git"
git --git-dir="$tmp/origin.git" update-ref refs/heads/setup-test "$(git -C "$root" rev-parse HEAD)"
git --git-dir="$tmp/origin.git" symbolic-ref HEAD refs/heads/setup-test
git clone -q "$tmp/origin.git" "$checkout"
cp "$root/setup-delta-linux" "$checkout/setup-delta-linux"
cp "$root/install-zsh-aliases" "$checkout/install-zsh-aliases"
cp "$root/zsh-aliases.zsh" "$checkout/zsh-aliases.zsh"
cp "$root/pret/delta.zsh" "$checkout/pret/delta.zsh"
cp "$root/pret/gitconfig" "$checkout/pret/gitconfig"
mkdir -p "$checkout/pret/themes"
cp "$root/pret/themes/SetiMonokai.tmTheme" "$checkout/pret/themes/SetiMonokai.tmTheme"
printf '%s\n' "alias personal='echo kept'" "alias listal='echo old'" > "$ZDOTDIR/.zshrc"
git config --global user.name 'Test User'
git config --global --add include.path "$tmp/other.gitconfig"
git config --global --add include.path "$tmp/clone s.repo/pret/gitconfig"

mock_bin=$tmp/mock-bin
mkdir "$mock_bin"
for command_name in git sh dirname mkdir ln readlink awk tail stat chmod mv rm cat grep sort mktemp touch cp cmp; do
  ln -s "$(command -v "$command_name")" "$mock_bin/$command_name"
done
stub=$tmp/stub
printf '%s\n' '#!/bin/sh' 'exit 0' > "$stub"
chmod +x "$stub"
for command_name in zsh less; do
  ln -s "$stub" "$mock_bin/$command_name"
done
mock_bat=$tmp/mock-bat
printf '%s\n' '#!/bin/sh' \
  'case "$1" in' \
  '  --config-dir) printf "%s\n" "$BAT_CONFIG_DIR" ;;' \
  '  cache) [ "${MOCK_CACHE_FAIL:-0}" = 0 ] || exit 1 ;;' \
  '  --list-themes) printf "%s\n" SetiMonokai ;;' \
  'esac' > "$mock_bat"
mock_delta=$tmp/mock-delta
printf '%s\n' '#!/bin/sh' \
  '[ "${MOCK_DELTA_MISSING_THEME:-0}" = 0 ] && printf "dark\tSetiMonokai\n"' > "$mock_delta"
chmod +x "$mock_bat" "$mock_delta"
ln -s "$mock_bat" "$mock_bin/bat"
ln -s "$mock_delta" "$mock_bin/delta"
export PATH=$mock_bin

run_setup() {
  sh "$checkout/setup-delta-linux" "$@"
}

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

run_setup
cmp "$root/pret/themes/SetiMonokai.tmTheme" "$BAT_CONFIG_DIR/themes/SetiMonokai.tmTheme" || fail 'theme not installed'
cmp "$root/pret/themes/SetiMonokai.tmTheme" "$BAT_CONFIG_DIR/themes/other.tmTheme" || fail 'unrelated theme changed'
[ "$(git config --global --get-all include.path)" = "$(printf '%s\n%s' "$tmp/other.gitconfig" "$tmp/clone s.repo/pret/gitconfig")" ] || fail 'default changed Git includes'
grep -F -x -q "alias personal='echo kept'" "$ZDOTDIR/.zshrc" || fail 'personal alias removed'
if [ -n "$real_zsh" ]; then
  "$real_zsh" -c 'source "$ZDOTDIR/.zshrc"; eval listal' | grep -F -q 'deltap()' || fail 'existing listal hid delta shortcuts'
fi
grep -F -q 'deltap()' "$ZDOTDIR/.zshrc" || fail 'delta shortcuts missing'
[ "$(readlink "$BASH_OF_SHAME_BIN_DIR/update-zsh-aliases")" = "$checkout/install-zsh-aliases" ] || fail 'updater link'
[ "$(readlink "$BASH_OF_SHAME_BIN_DIR/fetch-and-status")" = "$checkout/fetch-and-status.zsh" ] || fail 'fetch link'

run_setup --git-config
run_setup --git-config
includes=$(git config --global --get-all include.path)
[ "$includes" = "$(printf '%s\n%s\n%s' "$tmp/other.gitconfig" "$tmp/clone s.repo/pret/gitconfig" "$checkout/pret/gitconfig")" ] || fail 'include missing or duplicated'
[ "$(grep -c '^# >>> bash-of-shame aliases >>>$' "$ZDOTDIR/.zshrc")" = 1 ] || fail 'managed block duplicated'

git config --global core.pager less
run_setup --git-config 2> "$tmp/pager-warning"
grep -F -q 'overrides the included Delta pager' "$tmp/pager-warning" || fail 'pager override not reported'
[ "$(git config --global --includes --get core.pager)" = less ] || fail 'existing pager overwritten'
git config --global --unset core.pager

if run_setup --unknown; then fail 'unknown option accepted'; fi
run_setup --help
(
  export HOME=$tmp/failure-home ZDOTDIR=$tmp/failure-zdot BASH_OF_SHAME_BIN_DIR=$tmp/failure-bin
  mkdir -p "$HOME" "$ZDOTDIR" "$BASH_OF_SHAME_BIN_DIR"
  if run_setup --unknown; then fail 'unknown option accepted'; fi
  [ ! -e "$HOME/.gitconfig" ] && [ ! -e "$ZDOTDIR/.zshrc" ] || fail 'unknown option wrote configuration'
  printf '%s\n' 'do not replace' > "$BASH_OF_SHAME_BIN_DIR/update-zsh-aliases"
  if run_setup --git-config; then fail 'installer collision accepted'; fi
  [ ! -e "$HOME/.gitconfig" ] || fail 'Git configured after installer failure'
)
(
  export BAT_CONFIG_DIR=$tmp/theme-conflict
  mkdir -p "$BAT_CONFIG_DIR/themes"
  printf '%s\n' 'different theme' > "$BAT_CONFIG_DIR/themes/SetiMonokai.tmTheme"
  if run_setup; then fail 'theme collision accepted'; fi
  [ "$(cat "$BAT_CONFIG_DIR/themes/SetiMonokai.tmTheme")" = 'different theme' ] || fail 'theme collision overwritten'
  rm "$BAT_CONFIG_DIR/themes/SetiMonokai.tmTheme"
  ln -s "$root/pret/themes/SetiMonokai.tmTheme" "$BAT_CONFIG_DIR/themes/SetiMonokai.tmTheme"
  if run_setup; then fail 'theme link to different checkout accepted'; fi
)
(
  export BAT_CONFIG_DIR=$tmp/cache-failure MOCK_CACHE_FAIL=1
  if run_setup; then fail 'cache build failure accepted'; fi
)
(
  export BAT_CONFIG_DIR=$tmp/delta-cache-failure MOCK_DELTA_MISSING_THEME=1
  if run_setup; then fail 'missing delta theme accepted'; fi
)

rm "$mock_bin/bat"
ln -s "$mock_bat" "$mock_bin/batcat"
run_setup
[ "$(readlink "$BASH_OF_SHAME_BIN_DIR/bat")" = "$mock_bin/batcat" ] || fail 'batcat link'
rm "$BASH_OF_SHAME_BIN_DIR/bat"
printf '%s\n' 'do not replace' > "$BASH_OF_SHAME_BIN_DIR/bat"
if run_setup; then fail 'bat collision accepted'; fi
[ "$(cat "$BASH_OF_SHAME_BIN_DIR/bat")" = 'do not replace' ] || fail 'bat collision overwritten'
rm "$BASH_OF_SHAME_BIN_DIR/bat" "$mock_bin/batcat" "$mock_bin/delta"

export MOCK_BIN=$mock_bin MOCK_BAT=$mock_bat MOCK_DELTA=$mock_delta MOCK_LOG=$tmp/apt.log
printf '%s\n' '#!/bin/sh' 'printf "%s\n" "$*" >> "$MOCK_LOG"' 'exec "$@"' > "$mock_bin/sudo"
printf '%s\n' '#!/bin/sh' \
  'if [ "$1" = install ]; then' \
  '  ln -s "$MOCK_DELTA" "$MOCK_BIN/delta"' \
  '  ln -s "$MOCK_BAT" "$MOCK_BIN/batcat"' \
  'fi' > "$mock_bin/apt-get"
printf '%s\n' '#!/bin/sh' 'exit "${MOCK_APT_CACHE_STATUS:-0}"' > "$mock_bin/apt-cache"
chmod +x "$mock_bin/sudo" "$mock_bin/apt-get" "$mock_bin/apt-cache"
run_setup
grep -F -x -q 'apt-get update' "$MOCK_LOG" || fail 'apt update missing'
grep -F -x -q 'apt-get install -y git-delta bat' "$MOCK_LOG" || fail 'missing packages not installed together'
[ -L "$BASH_OF_SHAME_BIN_DIR/bat" ] || fail 'installed batcat link missing'

rm "$mock_bin/delta"
export MOCK_APT_CACHE_STATUS=1
if run_setup; then fail 'unavailable git-delta accepted'; fi
[ "$(grep -c '^apt-get install' "$MOCK_LOG")" = 1 ] || fail 'installed packages despite unavailable delta'

export PATH=$original_path
if command -v git >/dev/null 2>&1 && command -v zsh >/dev/null 2>&1 &&
   command -v delta >/dev/null 2>&1 &&
   { command -v bat >/dev/null 2>&1 || command -v batcat >/dev/null 2>&1; } &&
   command -v less >/dev/null 2>&1; then
  rm "$BASH_OF_SHAME_BIN_DIR/bat"
  export PATH=$BASH_OF_SHAME_BIN_DIR:$PATH
  run_setup
  printf '%s\n' 'plain text' > "$tmp/sample.txt"
  zsh -c 'source "$ZDOTDIR/.zshrc"; deltanp "$1"' zsh "$tmp/sample.txt" > /dev/null 2> "$tmp/bat-errors"
  [ ! -s "$tmp/bat-errors" ] || fail "bat reported an error: $(cat "$tmp/bat-errors")"
  printf '%s\n' '-old' '+new' | delta --syntax-theme="$(git config --global --get delta.syntax-theme)" --paging=never > /dev/null 2> "$tmp/delta-errors"
  [ ! -s "$tmp/delta-errors" ] || fail "delta reported an error: $(cat "$tmp/delta-errors")"
  printf '%s\n' 'Real installed dependencies: passed'
else
  printf '%s\n' 'Real installed dependencies: skipped (one or more commands missing)'
fi

printf '%s\n' 'setup-delta-linux tests passed'
