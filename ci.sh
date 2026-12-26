#!/bin/sh
# ci.sh — everything that holds ae2d to account, on this machine.
#
#   ./ci.sh
#
# 1. ae2d stands by itself: no toolkit, no engine, nothing but Aether's own
#    library (and, in ae2d.gl alone, the OpenGL the host has current).
# 2. tests/test_*.ae, each linked with nothing but libaether.
# 3. ae2d.gl on this machine's OpenGL with no window (tests/gl), held to the
#    device in memory and to the CPU's pictures; SKIP where there is none.
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT" || exit 1
CC="${HOST_CC:-${CC:-cc}}"
FAIL=0
mkdir -p build

if grep -rnE "aether_ui_|^import (ui|vg|ae3d)( |\.|$)" ae2d --include='*.ae' | grep -v "^ae2d/[a-z_/]*\.ae:[0-9]*: *//"; then
    echo "  FAIL ae2d names a toolkit or an engine (the lines above)"; FAIL=$((FAIL + 1))
else
    echo "  OK   ae2d stands by itself"
fi

for t in tests/test_*.ae; do
    name="$(basename "$t" .ae)"
    if aetherc --lib "$ROOT" "$t" "build/$name.c" > "build/$name.log" 2>&1 \
       && "$CC" -w "build/$name.c" $(ae cflags) -o "build/$name" >> "build/$name.log" 2>&1 \
       && "build/$name" > "build/$name.run" 2>&1; then
        echo "  OK   $name"
    else
        echo "  FAIL $name"; tail -15 "build/$name.log" "build/$name.run" 2>/dev/null | sed 's/^/       /'
        FAIL=$((FAIL + 1))
    fi
done

gl_line="$(HOST_CC="$CC" sh tests/gl/run.sh 2>&1)"
echo "  $gl_line"
case "$gl_line" in FAIL*) FAIL=$((FAIL + 1)) ;; esac

if [ "$FAIL" -eq 0 ]; then echo "=== ae2d: all passed ==="; else echo "=== ae2d: $FAIL failed ==="; exit 1; fi
