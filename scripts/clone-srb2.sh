#!/usr/bin/env bash
# Clone upstream SRB2 at the tag in patches/BASE.txt into ~/srb2ps4-build/src/SRB2, link the repo
# space-free (~/srb2ps4) and apply the PS4 patch as a commit on a "ps4" branch.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# the repo's physical path: run through ~/srb2ps4, a logical pwd would link ~/srb2ps4 to itself
REPO="$(cd "$HERE/.." && pwd -P)"
PATCH="$REPO/patches/srb2-ps4.patch"
TAG="$(awk '/^tag:/{print $2}' "$REPO/patches/BASE.txt")"
BASE="$(awk '/^base:/{print $2}' "$REPO/patches/BASE.txt")"
[ "$(readlink -f "$HOME/srb2ps4" 2>/dev/null || true)" = "$REPO" ] || ln -sfn "$REPO" "$HOME/srb2ps4"
mkdir -p "$HOME/srb2ps4-build/src" "$HOME/srb2ps4-build/logs"
cd "$HOME/srb2ps4-build/src"
[ -d SRB2 ] || git clone --depth 1 --branch "$TAG" https://github.com/STJr/SRB2.git SRB2
cd SRB2
git rev-parse --verify -q ps4 >/dev/null || git checkout -q -b ps4
# a fresh branch (still at the upstream base, nothing changed): apply the port
if [ "$(git rev-parse --short HEAD)" = "$(git rev-parse --short "$BASE")" ] && git diff --quiet HEAD; then
    [ -s "$PATCH" ] || { echo "missing $PATCH" >&2; exit 1; }
    git apply "$PATCH"
    git add -A
    git commit -q -m "PS4 port (patches/srb2-ps4.patch)"
fi
git log -2 --format='%h %ci %s'
