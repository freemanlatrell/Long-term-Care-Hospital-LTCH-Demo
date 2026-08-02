#!/usr/bin/env bash
#
# Build + run helper for the CMS LTCH PPS Pricer (GnuCOBOL / cobc).
#
# This is a DEVELOPMENT convenience script (not part of the CMS pricer
# deliverable). It compiles every pricer module to a loadable GnuCOBOL
# module (.so), compiles the RUNPRICE test harness, and runs one sample
# FY2021 LTCH claim end to end.
#
# Usage:
#   harness/build.sh          # compile everything + run the sample claim
#   harness/build.sh --lint   # syntax-check every program, no run
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/Original/cobol"
CPY="$ROOT/Original/copybooks"
BUILD="$ROOT/build"
STD=(-std=ibm -I "$CPY")

mkdir -p "$BUILD"

if [[ "${1:-}" == "--lint" ]]; then
  echo "== Syntax-checking all COBOL programs =="
  rc=0
  for f in "$SRC"/*.cbl; do
    if cobc -fsyntax-only -frelax-syntax-checks "${STD[@]}" "$f" 2>/tmp/lint.err; then
      echo "  OK   $(basename "$f")"
    else
      echo "  FAIL $(basename "$f")"
      sed 's/^/       /' /tmp/lint.err
      rc=1
    fi
  done
  exit $rc
fi

echo "== Compiling pricer modules (LTCAL*, LTDRV212, LTOPN212) =="
for f in "$SRC"/LTCAL*.cbl "$SRC"/LTDRV212.cbl "$SRC"/LTOPN212.cbl; do
  base="$(basename "$f" .cbl)"
  cobc -m "${STD[@]}" -o "$BUILD/$base.so" "$f" 2>/dev/null
  echo "  built $base.so"
done

echo "== Compiling RUNPRICE test harness =="
cobc -x "${STD[@]}" -o "$BUILD/RUNPRICE" "$ROOT/harness/RUNPRICE.cbl" 2>/dev/null
echo "  built RUNPRICE"

echo "== Running sample FY2021 LTCH claim =="
COB_LIBRARY_PATH="$BUILD" "$BUILD/RUNPRICE"
