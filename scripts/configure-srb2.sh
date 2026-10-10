#!/usr/bin/env bash
# Configure SRB2 for PS4: software renderer presented through VideoOut, SDL2 (PS4 port) for
# audio, controllers and threads. Run through ~/srb2ps4 (no space in the path).
#   configure-srb2.sh [extra cmake args...]
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/ps4-env.sh"
SRC="${SRB2_SRC:-$PS4_BUILD_ROOT/src/SRB2}"
BUILD="$PS4_BUILD_ROOT/build/srb2"
export PKG_CONFIG_LIBDIR="$OPENORBIS/usr/lib/pkgconfig"
unset PKG_CONFIG_PATH
ps4_cmake -S "$SRC" -B "$BUILD" -G Ninja \
    "-DCMAKE_PROJECT_SRB2_INCLUDE=$HERE/../toolchain/ps4-love-style.cmake" \
    -DPS4_PAID="${PS4_PAID:-0x3800000000000035}" \
    -DSRB2_CONFIG_HWRENDER=OFF -DSRB2_CONFIG_USE_GME=OFF \
    -DSRB2_CONFIG_EXECINFO=OFF -DSRB2_SDL2_EXE_NAME=srb2 \
    "$@"
