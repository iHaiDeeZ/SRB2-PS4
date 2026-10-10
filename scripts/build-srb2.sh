#!/usr/bin/env bash
# Build SRB2 for PS4 (run configure-srb2.sh first). Extra args go to ninja.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/ps4-env.sh"
ninja -C "$PS4_BUILD_ROOT/build/srb2" -j"${JOBS:-12}" "$@"
