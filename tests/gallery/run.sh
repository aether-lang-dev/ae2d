#!/bin/sh
# tests/gallery/run.sh — build the gallery and write its page.
#
#   sh tests/gallery/run.sh [out.html]      default build/gallery/index.html
#
# Two self-contained HTML files, every picture inside them: the tiger, and
# beside it svg2009.html, a picture of nested groups. Exits 1 if any of the
# gallery's checks fails.
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT" || exit 1
CC="${HOST_CC:-${CC:-cc}}"
OUT="${1:-build/gallery/index.html}"
mkdir -p build/gallery "$(dirname "$OUT")"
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
one nested AE2D_NESTED "$(dirname "$OUT")/svg2009.html" > build/gallery/nested.out 2>&1 &
second=$!
one gallery AE2D_GALLERY "$OUT"
first_rc=$?
wait "$second"
second_rc=$?
cat build/gallery/nested.out
[ "$first_rc" -eq 0 ] && [ "$second_rc" -eq 0 ]
