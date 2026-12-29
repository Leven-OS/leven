#!/bin/bash
# Runs our shell over headless KWin with a scenario: shell.sh scenario.sh shots-dir [w h]
set -u
scenario=$(readlink -f "$1"); export_folder=$(readlink -f "$2"); breadth=${3:-1920} tallness=${4:-1080}
name=$(basename "$scenario" .sh)
export ID=$(sed -n 's/^set(PROJECT_ID "\([^"]*\)".*/\1/p' "$(dirname "$0")/../../platform/cmake/Base.cmake")
export NAME=$name SCENARIO=$scenario FOLDER=$export_folder BUILD=${BUILD:-$HOME/build}
unset PULSE_SERVER; export XDG_RUNTIME_DIR=$(mktemp -d) XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 XDG_MENU_PREFIX=plasma-
# Without a GPU KWin would disable window animations
export LANG=cs_CZ.UTF-8 LANGUAGE=cs QT_LOGGING_RULES="kwin_scripting*=true;js*=true"  KWIN_EFFECTS_FORCE_ANIMATIONS=1 KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 KWIN_WAYLAND_NO_PERMISSION_CHECKS=1
# CARD=1 renders on the GPU (WSL), GPU_LABEL picks one
KWIN=(kwin_wayland)
# Otherwise X11 apps would open windows on the Windows desktop
unset DISPLAY
# WSL mounts the X11 folder read-only, give KWin its own empty one
case $SCENARIO in *appimage*) KWIN=(bwrap --dev-bind / / --perms 1777 --tmpfs /tmp/.X11-unix kwin_wayland --xwayland);; esac
if [ "${CARD:-0}" = 1 ]; then . "$(dirname "$0")/../demo/card.sh"; else export LIBGL_ALWAYS_SOFTWARE=1; fi
export QML_IMPORT_PATH=$BUILD/qml PLASMA_DEFAULT_SHELL=$ID
export QT_PLUGIN_PATH=$BUILD/plugins${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH} PATH=$BUILD:$PATH XDG_DATA_DIRS=$BUILD/share:$HOME/icons-sets/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}
# Store and Firefox only for demo; more pinned apps would move the fixed click spots
case $SCENARIO in *store*|*firefox*) XDG_DATA_DIRS=$XDG_DATA_DIRS:/var/lib/flatpak/exports/share;; esac
# Own settings, so tests do not affect each other
export XDG_CONFIG_HOME=$(mktemp -d) XDG_STATE_HOME=$(mktemp -d) XDG_DATA_HOME=$(mkdir -p ~/.cache/zkousky; mktemp -d -p ~/.cache/zkousky)
# Own empty system Flatpak dir, so the Store cannot touch real apps
case $SCENARIO in *firefox*) ;; *) export FLATPAK_SYSTEM_DIR=$XDG_DATA_HOME/computer; mkdir -p "$FLATPAK_SYSTEM_DIR";; esac
# Data on a regular disk: KDE creates no trash on tmpfs
export XDG_CONFIG_DIRS=$BUILD/config:${XDG_CONFIG_DIRS:-/etc/xdg}
export AREA=$XDG_DATA_HOME/Area; mkdir -p "$AREA"; printf 'XDG_DESKTOP_DIR="%s"\n' "$AREA" > "$XDG_CONFIG_HOME/user-dirs.dirs"
# KWin settings come from the shipped $BUILD/config, as the user sees them
mkdir -p "${RECORD:-$HOME/record}"; rm -f "${RECORD:-$HOME/record}/$NAME-settings.log"
# Only the welcome scenario tests the new user welcome
mkdir -p "$XDG_CONFIG_HOME/$ID"; # No Store in the panel, scenarios click fixed positions
python3 - "$ID" >"$XDG_CONFIG_HOME/$ID/settings.json" <<'P'
import json,sys
n=lambda *j:[sys.argv[1]+"."+x for x in j]; f=["org.mozilla.firefox","firefox_firefox","firefox"]
print(json.dumps({"version":4,"introDone":True,"pinnedPanel":f+n("files","photos","player"),"pinnedMenu":f+n("files","photos","player","editor","pdf","calculator")+["org.kde.kolourpaint","org.kde.ark","org.kde.konsole"]+n("screenshot","settings")}))
P
# HZ=165 sets another refresh rate; SCREEN_COUNT=2 with SECOND_ONE configures the second screen
[ -z "${HZ:-}" ] || python3 "$(dirname "$0")/../demo/screen.py" "$XDG_CONFIG_HOME/kwinoutputconfig.json" "$breadth" "$tallness" "${SCALE_FACTOR:-1}" "$HZ" ${SECOND_ONE:-}
inside=$(mktemp); chmod +x "$inside"
cat > "$inside" <<'U'
#!/bin/bash
unset QT_QUICK_BACKEND LD_PRELOAD
# The portal service started before the screen and crashed, it restarts when needed
dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_CONFIG_HOME XDG_CONFIG_DIRS XDG_DATA_DIRS QT_PLUGIN_PATH QML_IMPORT_PATH 2>/dev/null
pkill -s 0 -f xdg-desktop-portal
Q=$(command -v qdbus6 || echo /usr/lib/qt6/bin/qdbus)
screenshot() { timeout 20 spectacle -b -n -f -o "$FOLDER/$1.png" 2>/dev/null; [ -s "$FOLDER/$1.png" ] && echo "screenshot $1"; }
invoke() { timeout 5 "$Q" "$ID.Shell" /Shell "$ID.Shell.$@"; }
input() { "$BUILD/input" "$@"; }
over() { local description=$1; shift; if "$@" >/dev/null 2>&1; then echo "OK    $description"; else echo "FAIL  $description"; fi; }
# Own system bus for fake services, ends with the test
bus() { local a c; { read -r a; read -r c; } < <(dbus-daemon --config-file="$1" --fork --print-address=1 --print-pid=1); echo "$c" >>"$XDG_RUNTIME_DIR/bus.pid"; echo "$a"; }
# Processes of this test only, others run alongside; same options as pgrep
here() { local p v=1; for p in $(pgrep "$@"); do grep -qz "^XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR$" /proc/$p/environ 2>/dev/null && { echo $p; v=0; }; done; return $v; }
closeHere() { local p; for p in $(here "$@"); do kill $p; done; }
menu() { [ "$(invoke isMenuOpened)" = "$1" ]; }
again() { kill $shell; wait $shell 2>/dev/null; "$BUILD/leven-shell" >>"${RECORD:-$HOME/record}/$NAME-shell.log" 2>&1 & shell=$!; sleep 2.5; }
# apply key value: changes a saved setting from outside, the shell rereads it
apply() { python3 - "$XDG_CONFIG_HOME/$ID/settings.json" "$1" "$2" <<'P'
import json,os,sys
p,k,v=sys.argv[1:]; d=json.load(open(p)) if os.path.exists(p) else {"version":1}
d[k]=json.loads(v); os.makedirs(os.path.dirname(p),exist_ok=True); json.dump(d,open(p+".n","w"),indent=4); os.replace(p+".n",p)
P
sleep 0.8; }
saved() { python3 -c 'import json,sys; sys.exit(json.load(open(sys.argv[1])).get(sys.argv[2])!=json.loads(sys.argv[3]))' "$XDG_CONFIG_HOME/$ID/settings.json" "$1" "$2"; }
# detect expression: evaluates it inside KWin and prints the result
detect() { local f=$(mktemp --suffix=.js) c="checksum$RANDOM"
  echo "let r; try { r = $1 } catch (e) { r = 'FAIL ' + e } callDBus('org.freedesktop.DBus','/','$ID.Trial','$c',String(r));" > "$f"
  timeout 3 dbus-monitor --session "interface='$ID.Trial'" > "$f.out" 2>/dev/null & sleep 0.4
  "$Q" org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$f" "$c" >/dev/null; "$Q" org.kde.KWin /Scripting org.kde.kwin.Scripting.start >/dev/null; sleep 0.6
  "$Q" org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript "$c" >/dev/null; sed -n 's/^   string "\(.*\)"$/\1/p' "$f.out" | grep -v '^:1' | head -1; rm -f "$f" "$f.out"; }
# window: active window geometry as "x y w h"; window name: windows of that app
G='w=>{const g=w.frameGeometry;return [g.x,g.y,g.width,g.height].map(Math.round).join(" ")}'
window() { if [ $# = 0 ]; then detect "($G)(workspace.activeWindow)"; else detect "workspace.stackingOrder.filter(w=>w.normalWindow&&String(w.resourceClass).includes('$1')).map($G).join(' | ')"; fi; }
# waitWindow <title part>: wait until a window with that title is on top
waitWindow() { for _ in 1 2 3 4 5 6 7 8; do [ "$(detect "workspace.activeWindow?String(workspace.activeWindow.caption).includes('$1'):false")" = true ] && return; sleep 0.3; done; echo "   window $1 did not appear"; }
hotkey() { "$Q" org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "$1"; sleep 0.9; }
equals() { [ "$1" = "$2" ] || { echo "   is: $1, should be: $2"; false; }; }
# openSettings: open Settings and note its position; n click / n handDrag are relative to its corner
openSettings() { leven-settings >>"${RECORD:-$HOME/record}/$NAME-settings.log" 2>&1 & sleep 3; read -r NX NY _ < <(window); }
n() { if [ $# = 5 ]; then input "$1" $((NX+$2)) $((NY+$3)) $((NX+$4)) $((NY+$5)); else input "$1" $((NX+$2)) $((NY+$3)); fi; sleep 0.7; }
launch() { "$@" >/dev/null 2>&1 & }
{ kbuildsycoca6 2>/dev/null
pipewire & sleep 0.3; wireplumber & pipewire-pulse & sleep 0.6
for z in Reproduktory Headphones; do pw-cli create-node adapter "{ factory.name=support.null-audio-sink node.name=$z node.description=$z media.class=Audio/Sink object.linger=true audio.position=[FL FR] }"; done >/dev/null
# Keeps the mouse connected, else windows never learn that the pointer left them
"$BUILD/input" hold 200 &
"$BUILD/leven-shell" >"${RECORD:-$HOME/record}/$NAME-shell.log" 2>&1 & shell=$!
sleep 3
. "$SCENARIO"
kill -0 $shell 2>/dev/null && echo "shell is running" || echo "SHELL CRASHED"; } >"${RECORD:-$HOME/record}/$NAME.log" 2>&1
touch "$FOLDER/.done-$NAME"
U
rm -f "$export_folder/.done-$NAME"
setsid dbus-run-session -- "${KWIN[@]}" --virtual --socket "leven-$NAME" --width "$breadth" --height "$tallness" ${SCREEN_COUNT:+--output-count $SCREEN_COUNT} --exit-with-session "$inside" </dev/null >"${RECORD:-$HOME/record}/$NAME-kwin.log" 2>&1 &
pid=$!
trap 'kill -- -$pid $(cat "$XDG_RUNTIME_DIR/bus.pid" 2>/dev/null) 2>/dev/null; rm -rf "$inside" "$XDG_CONFIG_HOME" "$XDG_STATE_HOME" "$XDG_DATA_HOME" "$XDG_RUNTIME_DIR"' EXIT INT TERM
for _ in $(seq 1 ${CAS:-110}); do [ -e "$export_folder/.done-$NAME" ] && break; kill -0 $pid 2>/dev/null || break; sleep 1; done
cat "${RECORD:-$HOME/record}/$NAME.log"; echo "--- shell.log"; grep -hv tesser "${RECORD:-$HOME/record}/$NAME-shell.log" "${RECORD:-$HOME/record}/$NAME-settings.log" 2>/dev/null | head -${LINE_COUNT:-25}
rm -f "$export_folder/.done-$NAME"
