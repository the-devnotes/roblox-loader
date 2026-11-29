#!/bin/sh
# Pull plain sources from the-devnotes/game, encode with tools/encode_lua,
# and write the encoded payloads served by Vercel into scripts/.
set -eu

repo="the-devnotes/game"
cd "$(dirname "$0")"

if [ ! -x tools/encode_lua ]; then
    g++ -O2 -std=c++17 -o tools/encode_lua tools/encode_lua.cpp
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for name in BikeForEgg StealAnEggEntity ThrowForAnimals; do
    curl -fsSL \
        -H 'Accept: application/vnd.github.raw+json' \
        "https://api.github.com/repos/$repo/contents/$name/$name.lua?ref=main" \
        -o "$tmp/$name.lua"
    tools/encode_lua "$tmp/$name.lua" "scripts/$name.lua"
    printf '%-18s %s bytes (encoded)\n' "$name" "$(wc -c < "scripts/$name.lua")"
done

printf '\nCek perubahan: git diff --stat\nLalu: git add -A && git commit -m "Encode scripts" && git push origin main\n'
