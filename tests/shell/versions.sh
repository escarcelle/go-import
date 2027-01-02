#!/usr/bin/env bash
# versions.sh [<modules.txt>]: asks each repository of the list for its versions. Go's public store takes
# every one that it finds under a path and keeps it for ever, so none may name another path in its go.mod.
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
grep -Ev '^(#|$)' "${1:-modules.txt}" >"$work/list"
bad=0
while read -r path repository folder; do
  clone=$work/$repository
  # Blobs up to 20 kB hold every go.mod, and leave out the data that some of them carry.
  [ -d "$clone" ] || timeout 120 git clone -q --bare --filter=blob:limit=20k "https://github.com/escarcelle/$repository.git" "$clone"
  case $path in */v*) major=${path##*/v} ;; *) major='[01]' ;; esac
  git -C "$clone" tag --list "${folder:+$folder/}v$major.*" >"$work/tags"
  [ -s "$work/tags" ] || continue
  mapfile -t tags <"$work/tags"
  { git -C "$clone" grep -lE "^module \"?go\.escarcelle\.dev/${path//./\\.}\"?([[:space:]]|\$)" "${tags[@]}" -- "${folder:+$folder/}go.mod" || [ $? = 1 ]; } | sed 's/:[^:]*$//' | sort >"$work/good"
  old=$(sort "$work/tags" | comm -23 - "$work/good" | tr '\n' ' ')
  [ -z "$old" ] || {
    echo "::error file=modules.txt::$path: these versions of escarcelle/$repository do not have this path in their go.mod, and Go would find them: $old"
    bad=1
  }
done <"$work/list"
exit "$bad"
