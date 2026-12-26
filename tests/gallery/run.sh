#!/bin/sh
# tests/gallery/run.sh — build the gallery and write its page.
#
#   sh tests/gallery/run.sh [directory]      default build/gallery
#
# Two self-contained HTML files, every picture inside them: tiger.html, and
# svg2009.html, a picture of nested groups. With them the site's front page
# (web/), which links to both. Exits 1 if any of the
# gallery's checks fails.
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT" || exit 1
CC="${HOST_CC:-${CC:-cc}}"
OUT="${1:-build/gallery}"
mkdir -p build/gallery "$OUT"
cp web/index.html web/compare.html web/ae3d-table.jpg "$OUT/"
one() {   # program, page's variable, page
    aetherc --lib "$ROOT" "tests/gallery/$1.ae" "build/gallery/$1.c" > "build/gallery/$1.log" 2>&1 \
      && "$CC" -O2 -w "build/gallery/$1.c" $(ae cflags) -o "build/gallery/$1" >> "build/gallery/$1.log" 2>&1 \
      || { echo "gallery: $1 did not build"; tail -20 "build/gallery/$1.log"; return 1; }
    env "$2=$3" "build/gallery/$1"
}
AE2D_REV="$(git rev-parse --short HEAD 2>/dev/null)$(git diff --quiet 2>/dev/null || echo ' with changes')"
AE2D_WHERE="$(uname -sm)"
AE2D_WHEN="$(date -u '+%Y-%m-%d %H:%M UTC')"
export AE2D_REV AE2D_WHERE AE2D_WHEN
# Both at once; what each says is kept whole.
one nested AE2D_NESTED "$OUT/svg2009.html" > build/gallery/nested.out 2>&1 &
second=$!
one dial AE2D_SITE "$OUT" > build/gallery/dial.out 2>&1 &
third=$!
one rules AE2D_RULES "$OUT/rules.html" > build/gallery/rules.out 2>&1 &
fourth=$!
one gallery AE2D_GALLERY "$OUT/tiger.html"
first_rc=$?
wait "$second"
second_rc=$?
wait "$third"
third_rc=$?
wait "$fourth"
fourth_rc=$?
cat build/gallery/nested.out build/gallery/dial.out build/gallery/rules.out
[ "$first_rc" -eq 0 ] && [ "$second_rc" -eq 0 ] && [ "$third_rc" -eq 0 ] && [ "$fourth_rc" -eq 0 ]
