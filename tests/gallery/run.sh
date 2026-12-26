#!/bin/sh
# tests/gallery/run.sh — build the gallery and write its page.
#
#   sh tests/gallery/run.sh [out.html]      default build/gallery/index.html
#
# One self-contained HTML file: every picture is inside it. Exits 1 if any
# of the gallery's checks fails.
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT" || exit 1
CC="${HOST_CC:-${CC:-cc}}"
OUT="${1:-build/gallery/index.html}"
mkdir -p build/gallery "$(dirname "$OUT")"
aetherc --lib "$ROOT" tests/gallery/gallery.ae build/gallery/gallery.c > build/gallery/build.log 2>&1 \
  && "$CC" -O2 -w build/gallery/gallery.c $(ae cflags) -o build/gallery/gallery >> build/gallery/build.log 2>&1 \
  || { echo "gallery: did not build"; tail -20 build/gallery/build.log; exit 1; }
AE2D_REV="$(git rev-parse --short HEAD 2>/dev/null)$(git diff --quiet 2>/dev/null || echo ' with changes')" \
AE2D_WHERE="$(uname -sm)" AE2D_WHEN="$(date -u '+%Y-%m-%d %H:%M UTC')" AE2D_GALLERY="$OUT" build/gallery/gallery
