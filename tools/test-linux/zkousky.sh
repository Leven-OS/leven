#!/bin/bash
# Builds the shell and runs all or listed scenarios in parallel. Args: folder [menu panel …]
cd "$(dirname "$0")"; goal=$(mkdir -p "$1" && readlink -f "$1"); shift
bash build.sh || exit 1
[ $# -gt 0 ] || set -- $(ls scenario-*.sh | sed 's/scenario-//; s/\.sh//')
for s in "$@"; do while [ "$(jobs -rp | wc -l)" -ge 4 ]; do wait -n; done; timeout 125 bash shell.sh "scenario-$s.sh" "$goal" >"$goal/$s.txt" 2>&1 & done; wait
# A cut-off test must not look like a success
for s in "$@"; do grep -qE "^(shell is running|SHELL CRASHED)" "$goal/$s.txt" || echo "FAIL test $s did not finish" >>"$goal/$s.txt"; echo "== $s"; cat "$goal/$s.txt"; done
! grep -qE "^ERROR|SHELL CRASHED" "$goal"/*.txt
