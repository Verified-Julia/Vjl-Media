#!/bin/sh
set -eu
cd "$(dirname -- "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

same() {
    distance=$(compare -metric RMSE "$work/tex.png" "$1" null: 2>&1 | sed 's/.*(\(.*\)).*/\1/') || true
    echo "$2: distance $distance from the compiled .tex"
    awk -v d="$distance" 'BEGIN { exit !(d ~ /^[0-9.e-]+$/ && d < 0.03) }' || {
        echo "error: $2 does not show what its .tex draws" >&2
        exit 1
    }
}

find . -name '*.tex' | sort > "$work/sources"
[ -s "$work/sources" ] || { echo "error: no .tex files" >&2; exit 1; }
while read -r source; do
    name=${source%.tex}
    lualatex -interaction=nonstopmode -halt-on-error -output-directory="$work" -jobname=out "$source" > "$work/log" ||
        { tail -n 40 "$work/log" >&2; exit 1; }
    width=$(identify -format %w "$name.png")
    height=$(identify -format %h "$name.png")
    pdftoppm -png -singlefile -scale-to-x "$width" -scale-to-y "$height" "$work/out.pdf" "$work/tex"
    rsvg-convert -w "$width" -h "$height" -b white "$name.svg" -o "$work/svg.png"
    same "$name.png" "$name.png"
    same "$work/svg.png" "$name.svg"
done < "$work/sources"
