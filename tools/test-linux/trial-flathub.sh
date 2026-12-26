#!/bin/bash
# Large real install from Flathub with a network outage. Args: build-dir PROJECT_ID [app]
T="$(cd "$(dirname "$0")" && pwd)"; V=$(mktemp -d -p ~/.cache); trap 'pkill -f "$V/" 2>/dev/null; rm -rf "$V"' EXIT
export XDG_DATA_HOME=$V/data XDG_STATE_HOME=$V/status XDG_CACHE_HOME=$V/cache XDG_RUNTIME_DIR=$V/run FLATPAK_SYSTEM_DIR=$V/system LEVEN_TRIAL_KDOKOLI=1 LANG=cs_CZ.UTF-8
mkdir -p "$V"/{data,status,cache,run,system}; chmod 700 "$V/run"
dbus-run-session -- python3 "$T/trial-flathub.py" "$1/trial-installation-window" "$2" "${3:-org.libreoffice.LibreOffice}" 2>"$V/errors"; k=$?
grep -E "^(org\.|Traceback|[A-Za-z]*Error)" "$V/errors" | tail -5; exit $k
