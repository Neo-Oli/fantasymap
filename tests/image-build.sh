#!/bin/bash
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/history" "$tmp/dist/history"
printf 'NNNN\nNNNN\n' > "$tmp/map.map"
cp "$tmp/map.map" "$tmp/history/1457719887.map"
printf '%s\n' '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="20"><rect width="24" height="20" fill="green"/></svg>' > "$tmp/dist/whole.svg"
cp "$tmp/dist/whole.svg" "$tmp/dist/history/1457719887.svg"

make --no-print-directory -C "$tmp" -f "$root/Makefile" BASE= \
    dist/history/1457719887.webp dist/whole-small.webp

for image in "$tmp/dist/history/1457719887.webp" "$tmp/dist/whole-small.webp"; do
    dimensions=$(magick identify -format '%wx%h' "$image")
    if [ "$dimensions" != "1920x1080" ]; then
        echo "Unexpected image dimensions for $image: $dimensions" >&2
        exit 1
    fi
done
