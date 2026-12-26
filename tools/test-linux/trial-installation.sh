#!/bin/bash
# Tests the app install service against a local source. Args: service PROJECT_ID [parts]
T="$(cd "$(dirname "$0")" && pwd)"; S=$1 ID=$2; shift 2; [ $# -gt 0 ] || set -- progress cancellation network updates requests permissions automatically system spot
V=$(mktemp -d -p ~/.cache); trap 'pkill -f "$V/" 2>/dev/null; kill $(cat "$V"/*/sourceRef/server.pid 2>/dev/null) 2>/dev/null; rm -rf "$V"' EXIT
cast() {
  local D=$V/$1; mkdir -p "$D/data" "$D/run"; chmod 700 "$D/run"
  export XDG_DATA_HOME=$D/data XDG_STATE_HOME=$D/status XDG_CACHE_HOME=$D/cache XDG_RUNTIME_DIR=$D/run LANG=cs_CZ.UTF-8
  # Own empty system-wide folder, changed by the Flatpak helper on the test bus
  export FLATPAK_SYSTEM_DIR=$D/system FLATPAK_SYSTEM_HELPER_ON_SESSION=1; mkdir -p "$D/system"
  export LEVEN_TRIAL_ORIGIN_SOURCE=$(bash "$T/source-ref-of-apps.sh" "$D/sourceRef" 8000 "$T/source-ref-of-apps.sh")
  # Requests from other programs: a copy of the service runs a stand-in instead of the window
  local s=$(dirname "$S")/trial-installation-window; if [ "$1" != requests ]; then export LEVEN_TRIAL_KDOKOLI=1; else export TEST_WINDOW=$D LEVEN_TRIAL_WINDOW=$T/window-replacement.sh LEVEN_TRIAL_WAITING=2500; fi
  # Full disk: apps folder is a small in-memory disk in its own namespace
  local pred=(); [ "$1" != spot ] || pred=(unshare --user --map-current-user --keep-caps --mount bash -c 'mount -t tmpfs -o size=600M trial "$XDG_DATA_HOME" && exec "$@"' x)
  timeout 100 "${pred[@]}" dbus-run-session -- python3 "$T/trial-installation.py" "$s" "$D/sourceRef" "$ID" "$1" >"$V/$1.txt" 2>"$V/$1.err" && return
  echo "FAIL part $1 ended early" >>"$V/$1.txt"; grep -v "dbus-daemon\|waitforname" "$V/$1.err" | tail -3 >>"$V/$1.txt"; tail -5 "$D/sourceRef/service.log" >>"$V/$1.txt"
}
for c in "$@"; do cast "$c" & done; wait
for c in "$@"; do echo "== $c"; cat "$V/$c.txt"; done
! grep -q "^ERROR" "$V"/*.txt
