#!/bin/sh
set -eu
cd "$(dirname -- "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

find . -name '*.tex' | sort > "$work/sources"
[ -s "$work/sources" ] || { echo "error: no .tex files" >&2; exit 1; }
while read -r source; do
    name=${source%.tex}
    lualatex -interaction=nonstopmode -halt-on-error -output-directory="$work" -jobname=out "$source" > "$work/log" ||
        { tail -n 40 "$work/log" >&2; exit 1; }
done < "$work/sources"
