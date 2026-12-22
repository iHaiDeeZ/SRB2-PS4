#!/usr/bin/env bash
# Package the PS4 SRB2 build (after configure-srb2.sh + build-srb2.sh) as SRB2, title SRBP00001
# (IV0000-SRBP00001_00-SRB2PS4000000000.pkg), with the game data in /app0/assets.
#   SRB2_VERSION=01.00 package-srb2.sh [upload]
# Game data: the *.pk3 files of the matching SRB2 release, in ~/srb2ps4-build/assets
# (scripts/fetch-assets.sh), or SRB2_ASSETS=<dir>.
# upload: puts the pkg in the console's /data/pkg (install it with GoldHEN's Package Installer).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/ps4-env.sh"
BUILD="$PS4_BUILD_ROOT/build/srb2"
ELF="$BUILD/bin/srb2"
# made and checked by the build (ps4_add_eboot in toolchain/ps4-love-style.cmake)
EBOOT="$BUILD/src/SRB2SDL2_eboot/eboot.bin"
OELF="$BUILD/src/SRB2SDL2_eboot/SRB2SDL2.oelf"
ASSETS="${SRB2_ASSETS:-$PS4_BUILD_ROOT/assets}"
VERSION="${SRB2_VERSION:-01.00}"
HOST="ftp://${PS4_HOST:-192.168.0.137}:${PS4_FTP_PORT:-2121}"

[ -f "$EBOOT" ] || { echo "missing $EBOOT: build first" >&2; exit 1; }
[[ "$VERSION" =~ ^[0-9][0-9]\.[0-9][0-9]$ ]] || { echo "version must look like 01.00" >&2; exit 1; }
ls "$ASSETS"/srb2.pk3 >/dev/null 2>&1 || { echo "no srb2.pk3 in $ASSETS (scripts/fetch-assets.sh)" >&2; exit 1; }

STAGE="$PS4_BUILD_ROOT/build/srb2-stage"
rm -rf "$STAGE"
mkdir -p "$STAGE/sce_sys" "$STAGE/assets"
cp "$EBOOT" "$STAGE/eboot.bin"
cp "$HERE/../sce_sys/icon0.png" "$STAGE/sce_sys/"
cp "$ASSETS"/*.pk3 "$STAGE/assets/"
shopt -s nullglob
for f in "$ASSETS"/*.dta "$ASSETS"/*.txt; do cp "$f" "$STAGE/assets/"; done
shopt -u nullglob
echo "$VERSION" > "$STAGE/version.txt"
# PkgTool's pkg_build crashes ("Sequence contains no elements") on empty folders.
find "$STAGE" -type d -empty -delete
# No Piglet: the plain homebrew identity, no Sony modules bundled.
PKG="$(SFO_STYLE=plain NO_RIGHT_SPRX=1 DOLPHIN_PS4_MODULES_DIR=/nonexistent "$HERE/make-pkg.sh" "$STAGE" SRBP00001 "Sonic Robo Blast 2" "$VERSION" SRB2PS4 "$PS4_BUILD_ROOT/out" | tail -1)"
ls -la "$PKG"
# a copy next to the repo (E:\PS4 Projects\Sonic\out), easy to find from Windows; *.pkg is ignored by git
mkdir -p "$HERE/../out"
cp "$PKG" "$HERE/../out/SRB2-PS4-v$VERSION.pkg"
# Keep the symbols of every packaged build: crash logs must be symbolized against the exact binary.
mkdir -p "$PS4_BUILD_ROOT/oelf"
cp "$OELF" "$PS4_BUILD_ROOT/oelf/v$VERSION.oelf"
cp "$ELF" "$PS4_BUILD_ROOT/oelf/v$VERSION.elf"
if [ "${1:-}" = upload ]; then
    # versioned name, like the other projects' uploads (prune_build_pkgs.py --ps4 groups by it)
    NAME="SRB2-PS4-v$VERSION.pkg"
    curl -sS -T "$PKG" "$HOST/data/pkg/$NAME"
    # readback: the console's copy must match byte for byte before anything older is removed
    BACK="$(mktemp)"
    curl -sS -o "$BACK" "$HOST/data/pkg/$NAME"
    if cmp -s "$PKG" "$BACK"; then
        echo "uploaded /data/pkg/$NAME (readback verified, $(stat -c %s "$BACK") bytes)"
    else
        echo "readback of /data/pkg/$NAME does NOT match the local pkg" >&2
        rm -f "$BACK"
        exit 1
    fi
    rm -f "$BACK"
fi
