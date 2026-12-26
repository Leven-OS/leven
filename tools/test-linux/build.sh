#!/bin/bash
# Builds the shell and the test click tool into ~/sestaveni and runs core tests
set -eu
sourceRef=$(cd "$(dirname "$0")/../.." && pwd); B=${BUILD:-$HOME/build}
[ -f "$B/build.ninja" ] || cmake -G Ninja -S "$sourceRef" -B "$B" -DCMAKE_BUILD_TYPE=RelWithDebInfo -Wno-dev >"$B.cmake.log" 2>&1 || { tail -20 "$B.cmake.log"; exit 1; }
ninja -C "$B" ${CORES:+-j$CORES} >"$B.ninja.log" 2>&1 || { grep -E "error|FAILED" -A4 "$B.ninja.log" | cut -c1-260 | head -40; exit 1; }
if [ "$sourceRef/tools/test-linux/input.c" -nt "$B/input" ]; then
    X=/usr/share/plasma-wayland-protocols/fake-input.xml
    wayland-scanner client-header "$X" "$B/fake-input.h"
    wayland-scanner private-code "$X" "$B/fake-input.c"
    gcc -I"$B" -o "$B/input" "$sourceRef/tools/test-linux/input.c" "$B/fake-input.c" -lwayland-client
fi
cd "$B" && LANG=cs_CZ.UTF-8 ctest --output-on-failure | grep -E "FAIL!|Actual|Expected|Loc:|tests passed"
