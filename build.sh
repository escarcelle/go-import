#!/usr/bin/env bash
# build.sh <new folder>: makes the pages of go.escarcelle.dev from modules.txt.
set -euo pipefail
site=$1
domain=go.escarcelle.dev
mkdir "$site"

page() { # page <file> [<path of the module> <repository> [<its folder there>]]
  local name=$domain${2:+/$2} root=$domain/${2%%/*}
  mkdir -p "$(dirname "$site/$1")"
  {
    printf '<!doctype html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n<title>%s</title>\n' "$name"
    [ -z "$2" ] || printf '<meta name="go-import" content="%s git https://github.com/escarcelle/%s">\n' "$root" "$3${4:+ $4}"
    printf '</head>\n<body>\n'
    if [ -n "$2" ]; then
      printf '<p>The Go module <code>%s</code>: <a href="https://github.com/escarcelle/%s">source</a>, <a href="https://pkg.go.dev/%s">documentation</a>.</p>\n' "$name" "$3" "$name"
    else
      printf '<p>The addresses of the Go modules of <a href="https://github.com/escarcelle">escarcelle</a>.</p>\n'
    fi
    printf '</body>\n</html>\n'
  } >"$site/$1"
}

while read -r path repository folder rest; do
  case $path in '' | '#'*) continue ;; esac
  [[ $path =~ ^[a-z0-9-]+(/v[0-9]+)?$ && $repository =~ ^[a-z0-9.-]+$ && $folder =~ ^([a-z0-9-]+(/[a-z0-9-]+)*)?$ && -z $rest ]] || {
    echo "::error file=modules.txt::Not a module, its repository and its folder there: $path $repository $folder $rest"
    exit 1
  }
  page "$path/index.html" "$path" "$repository" "$folder"
done <modules.txt
# Go reads the answer 404 as well: it names no repository, so that no other path seems to be a module.
page index.html '' ''
page 404.html '' ''
