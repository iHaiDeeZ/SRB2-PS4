#!/usr/bin/env bash
# Commit the work in ~/srb2ps4-build/src/SRB2 (branch ps4) and export it as
# patches/srb2-ps4.patch against the upstream tag recorded in patches/BASE.txt.
#   save-patch.sh "commit message"
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="${SRB2_SRC:-$HOME/srb2ps4-build/src/SRB2}"
BASE="$(awk '/^base:/{print $2}' "$HERE/../patches/BASE.txt")"
git -C "$SRC" add -A
git -C "$SRC" diff --cached --quiet || git -C "$SRC" commit -q -m "${1:-PS4 port work}"
git -C "$SRC" diff "$BASE" HEAD > "$HERE/../patches/srb2-ps4.patch"
echo "patches/srb2-ps4.patch: $(grep -c '^diff --git' "$HERE/../patches/srb2-ps4.patch") files"
