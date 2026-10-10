#!/usr/bin/env bash
# Download the game data of the SRB2 release the port is based on (SRB2-v2215-Full.zip from
# STJr's GitHub release, ~179 MB) and keep its *.pk3 files in ~/srb2ps4-build/assets.
set -euo pipefail
URL="${SRB2_FULL_ZIP:-https://github.com/STJr/SRB2/releases/download/SRB2_release_2.2.15/SRB2-v2215-Full.zip}"
DL="$HOME/srb2ps4-build/download"
ASSETS="$HOME/srb2ps4-build/assets"
mkdir -p "$DL" "$ASSETS"
ZIP="$DL/$(basename "$URL")"
[ -f "$ZIP" ] || curl -fL -o "$ZIP" "$URL"
unzip -o -j "$ZIP" '*.pk3' -d "$ASSETS"
ls -la "$ASSETS"
