#!/usr/bin/env bash
# Configure + build with logs (~/srb2ps4-build/logs/{configure,build}.log) and an error summary.
#   rebuild-srb2.sh [clean]
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
[ "${1:-}" = clean ] && rm -rf "$HOME/srb2ps4-build/build/srb2"
bash "$HERE/logrun.sh" configure bash "$HERE/configure-srb2.sh" || { tail -30 "$HOME/srb2ps4-build/logs/configure.log"; exit 1; }
bash "$HERE/logrun.sh" build bash "$HERE/build-srb2.sh" -k 0
L="$HOME/srb2ps4-build/logs/build.log"
tail -1 "$L"; echo "errors: $(grep -c 'error:' "$L")"
grep "error:" "$L" | sed 's/.*src\/SRB2\///' | sort | uniq -c | sort -rn | head -${TOP:-60}
