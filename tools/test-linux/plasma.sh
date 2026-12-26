#!/bin/bash
# Runs headless Plasma in WSL, takes a screenshot: plasma.sh out.png [w h] [-- app command]
set -u
export FILE=${1:?chybí file}; shift
breadth=1600 tallness=900
if [ $# -ge 2 ] && [ "$1" != -- ]; then breadth=$1 tallness=$2; shift 2; fi
[ "${1:-}" = -- ] && shift
export XDG_RUNTIME_DIR=/run/user/$(id -u) XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland KDE_FULL_SESSION=true KDE_SESSION_VERSION=6
export XDG_MENU_PREFIX=plasma- LANG=cs_CZ.UTF-8 LANGUAGE=cs LIBGL_ALWAYS_SOFTWARE=1 KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 WAIT=${WAIT:-9}
export APP="$*"
inside=$(mktemp); chmod +x "$inside"
cat > "$inside" <<'U'
#!/bin/bash
kbuildsycoca6
plasmashell &
[ -n "$APP" ] && { sleep 3; $APP & }
sleep "$WAIT"
timeout 20 spectacle -b -n -f -o "$FILE"
U
rm -f "$FILE"
# Own process group, or services started via D-Bus would linger
setsid dbus-run-session -- kwin_wayland --virtual --socket leven-0 --width "$breadth" --height "$tallness" --exit-with-session "$inside" </dev/null >"$HOME/plasma.log" 2>&1 &
pid=$!
trap 'kill -- -$pid 2>/dev/null; rm -f "$inside"' EXIT INT TERM
for _ in $(seq 1 $((WAIT + 35))); do [ -s "$FILE" ] && { sleep 1; exit 0; }; kill -0 $pid 2>/dev/null || break; sleep 1; done
[ -s "$FILE" ] || { echo "No screenshot, see ~/plasma.log"; exit 1; }
