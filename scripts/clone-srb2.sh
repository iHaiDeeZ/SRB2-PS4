#!/usr/bin/env bash
# Clone upstream SRB2 at the tag in patches/BASE.txt into ~/srb2ps4-build/src/SRB2, link the repo
# space-free (~/srb2ps4) and apply the PS4 patch on a "ps4" branch.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
TAG="$(awk '/^tag:/{print $2}' "$HERE/../patches/BASE.txt")"
ln -sfn "$(cd "$HERE/.." && pwd)" "$HOME/srb2ps4"
mkdir -p "$HOME/srb2ps4-build/src" "$HOME/srb2ps4-build/logs"
cd "$HOME/srb2ps4-build/src"
[ -d SRB2 ] || git clone --depth 1 --branch "$TAG" https://github.com/STJr/SRB2.git SRB2
cd SRB2
if ! git rev-parse --verify -q ps4 >/dev/null; then
    git checkout -q -b ps4
    [ -s "$HERE/../patches/srb2-ps4.patch" ] && git apply "$HERE/../patches/srb2-ps4.patch"
fi
git log -1 --format='%h %ci %s'
