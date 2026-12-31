#!/usr/bin/env bash
# Builds the site and looks at its pages.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
bash build.sh "$work/site"
tag() { sed -n 's/.*<meta name="go-import" content="\([^"]*\)">.*/\1/p' "$1"; }
while read -r path repository; do
  want="go.escarcelle.dev/${path%%/*} git https://github.com/escarcelle/$repository"
  [ "$(tag "$work/site/$path/index.html")" = "$want" ] || {
    echo "$path does not lead to $repository"
    exit 1
  }
done < <(grep -Ev '^(#|\*|$)' modules.txt)

cp build.sh "$work"
cd "$work"
printf '* lib\nanimap/mapread animap\n' >modules.txt
bash build.sh all
for f in index.html 404.html; do [ "$(tag "all/$f")" = 'go.escarcelle.dev git https://github.com/escarcelle/lib' ]; done
[ "$(tag all/animap/mapread/index.html)" = 'go.escarcelle.dev/animap git https://github.com/escarcelle/animap' ]
for bad in 'jellyapi' 'jelly"api jellyapi' '../x x' 'a b c'; do
  echo "$bad" >modules.txt
  ! bash build.sh "bad" >/dev/null || {
    echo "taken: $bad"
    exit 1
  }
  rm -rf bad
done
echo good
