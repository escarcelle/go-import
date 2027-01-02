#!/usr/bin/env bash
# Builds the site and looks at its pages.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
bash build.sh "$work/site"
tag() { sed -n 's/.*<meta name="go-import" content="\([^"]*\)">.*/\1/p' "$1"; }
while read -r path repository folder; do
  want="go.escarcelle.dev/${path%%/*} git https://github.com/escarcelle/$repository${folder:+ $folder}"
  [ "$(tag "$work/site/$path/index.html")" = "$want" ] || {
    echo "$path does not lead to $repository"
    exit 1
  }
done < <(grep -Ev '^(#|$)' modules.txt)

bash tests/shell/versions.sh

cp build.sh "$work"
cd "$work"
printf 'mapread animap mapread\nmapread/v2 animap mapread\nlangtag/v2 langtag\n' >modules.txt
bash build.sh all
for f in index.html 404.html; do [ -s "all/$f" ] && [ -z "$(tag "all/$f")" ]; done
for f in mapread mapread/v2; do [ "$(tag "all/$f/index.html")" = 'go.escarcelle.dev/mapread git https://github.com/escarcelle/animap mapread' ]; done
[ "$(tag all/langtag/v2/index.html)" = 'go.escarcelle.dev/langtag git https://github.com/escarcelle/langtag' ]
for bad in 'jellyapi' 'jelly"api jellyapi' '../x x' '* lib' 'animap/mapread animap' 'a b ../c' 'a b "c' 'a b c d'; do
  echo "$bad" >modules.txt
  ! bash build.sh "bad" >/dev/null || {
    echo "taken: $bad"
    exit 1
  }
  rm -rf bad
done
echo good
