#!/usr/bin/env bash
#
# Regenerates icons/WhiteSur and icons/WhiteSur-light from WhiteSur's upstream repository, at the
# commit given (default: its latest one), the way upstream's install.sh does for those two variants
# (default color, no options). VERSION becomes the upstream commit's date (YYYY.MM.DD), UPSTREAM its
# hash. Then commit the result.
#
# Usage: ./update.sh [commit]

set -eo pipefail

REPO=https://github.com/vinceliuice/WhiteSur-icon-theme.git
ROOT="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

git clone --quiet "$REPO" "$TMP/up"
[ -n "$1" ] && git -C "$TMP/up" checkout --quiet "$1"
SRC="$TMP/up"
COMMIT="$(git -C "$SRC" rev-parse HEAD)"
DATE="$(git -C "$SRC" log -1 --format=%cd --date=format:%Y.%m.%d)"

DEST="$ROOT/icons"
rm -rf "$DEST"
mkdir -p "$DEST"

# WhiteSur: the full theme
T="$DEST/WhiteSur"
mkdir -p "$T/status"
cp "$SRC/src/index.theme" "$T"
cp -R "$SRC"/src/{actions,animations,apps,categories,devices,emotes,emblems,mimes,places,preferences} "$T"
cp -R "$SRC"/src/status/{16,22,24,32,symbolic} "$T/status"
rm -f "$T"/places/scalable/user-trash{,-full}-dark.svg
cp -R "$SRC"/links/{actions,apps,categories,devices,emotes,emblems,mimes,places,status,preferences} "$T"

# WhiteSur-light: dark panel (status) icons for light backgrounds, the rest from WhiteSur
T="$DEST/WhiteSur-light"
mkdir -p "$T/status"
cp "$SRC/src/index.theme" "$T"
sed -i 's/WhiteSur/WhiteSur-light/g' "$T/index.theme"
cp -R "$SRC"/src/status/{16,22,24,32} "$T/status"
sed -i 's/#f2f2f2/#363636/g' "$T"/status/{16,22,24,32}/*
cp -R "$SRC"/links/status/{16,22,24,32} "$T/status"
for dir in actions animations apps categories devices emotes emblems mimes places preferences; do
    ln -s "../WhiteSur/$dir" "$T/$dir"
done
ln -s ../../WhiteSur/status/symbolic "$T/status/symbolic"

# HiDPI directories (index.theme lists them)
for T in "$DEST/WhiteSur" "$DEST/WhiteSur-light"; do
    for dir in actions animations apps categories devices emotes emblems mimes places preferences status; do
        ln -s "$dir" "$T/$dir@2x"
    done
done

cp "$SRC/COPYING" "$SRC/AUTHORS" "$ROOT"
printf 'https://github.com/vinceliuice/WhiteSur-icon-theme\n%s\n' "$COMMIT" > "$ROOT/UPSTREAM"
echo "$DATE" > "$ROOT/VERSION"

echo "WhiteSur $COMMIT ($DATE): $(find "$DEST" -type f | wc -l) files, $(find "$DEST" -type l | wc -l) links, $(du -sh "$DEST" | cut -f1)"
