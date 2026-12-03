#!/bin/bash
# Derlenmiş web sürümünü gh-pages dalına koyar (GitHub Pages buradan yayınlar).
set -e
cd "$(dirname "$0")/.."
T=$(mktemp -d)
cp cikti/web/index.* "$T"/ && rm -f "$T"/*.import && touch "$T/.nojekyll"
cd "$T" && git init -q -b gh-pages && git add -A
git -c user.name="$(git -C "$OLDPWD" config user.name)" -c user.email="$(git -C "$OLDPWD" config user.email)" commit -q -m "Web sürümü"
git push -q -f "$(git -C "$OLDPWD" remote get-url origin)" gh-pages
rm -rf "$T"
