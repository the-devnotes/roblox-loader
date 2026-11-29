#!/bin/sh
# Ambil versi terbaru script dari the-devnotes/game ke folder scripts/.
# Jalankan dari root repo: sh sync-scripts.sh
set -eu

repo="the-devnotes/game"
cd "$(dirname "$0")"
mkdir -p scripts

for name in BikeForEgg StealAnEggEntity ThrowForAnimals; do
    curl -fsSL \
        -H 'Accept: application/vnd.github.raw+json' \
        "https://api.github.com/repos/$repo/contents/$name/$name.lua?ref=main" \
        -o "scripts/$name.lua"
    printf '%-18s %s bytes\n' "$name" "$(wc -c < "scripts/$name.lua")"
done

printf '\nCek perubahan: git diff --stat\nLalu: git add -A && git commit -m "Sync scripts" && git push origin main\n'
