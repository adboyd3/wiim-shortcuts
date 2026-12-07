#!/bin/sh
# Builds signed .shortcut files from the plists in src/.
# Usage: ./build.sh            (build all)
#        ./build.sh --open     (build all and import into Shortcuts)
set -e
cd "$(dirname "$0")"
mkdir -p dist
tmp=$(mktemp -d)
for src in src/*.plist; do
  base=$(basename "$src" .plist)
  # File name sets the shortcut name: wiim-source-tv -> "WiiM Source TV"
  name=$(echo "$base" | tr "-" " " | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}; print}' | sed -e 's/^Wiim/WiiM/' -e 's/ Tv$/ TV/')
  plutil -convert binary1 -o "$tmp/$base.shortcut" "$src"
  shortcuts sign --mode anyone --input "$tmp/$base.shortcut" --output "dist/$name.shortcut"
  echo "built dist/$name.shortcut"
  [ "$1" = "--open" ] && open "dist/$name.shortcut"
done
rm -rf "$tmp"
