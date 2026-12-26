#!/usr/bin/env bash
# Downloads the app font (Alexandria, SIL Open Font License) into app/fonts/.
# It is not kept in Git; the version and checksums are fixed here.
set -euo pipefail
cd "$(dirname "$0")/../app"

BASE=https://raw.githubusercontent.com/google/fonts/8eef4a78eb0ff75c3a214ad254948c8150c5f42e/ofl/alexandria
SUMS="db8ae03b62d55a65aa4e04307878df8c00d6e5388e4800635cbe0e22b6411b64  fonts/Alexandria.ttf
56372aed19c2701f50e6e784110af55bf8796ed51648805324ad1adb0a3860bb  fonts/OFL.txt"

if ! sha256sum --status -c <<<"$SUMS" 2>/dev/null; then
  mkdir -p fonts
  curl -fsSL -o fonts/Alexandria.ttf "$BASE/Alexandria%5Bwght%5D.ttf"
  curl -fsSL -o fonts/OFL.txt "$BASE/OFL.txt"
  sha256sum --quiet -c <<<"$SUMS"
fi
