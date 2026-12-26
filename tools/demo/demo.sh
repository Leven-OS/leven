#!/bin/bash
# Runs the desktop in a Windows window. Args: [width height scale Hz], WINDOW=0.8 for a window
set -u
here=$(cd "$(dirname "$0")" && pwd); root=$(cd "$here/../.." && pwd); breadth=${1:-1920} tallness=${2:-1080} scaleFactor=${3:-1}
# KWin delivers about 62 full frames per second at most; HZ=165 to try
hz=${HZ:-60}
export BUILD=$HOME/build ID=$(sed -n 's/^set(PROJECT_ID "\([^"]*\)".*/\1/p' "$root/platform/cmake/Base.cmake")
# SAMPLE=folder runs the demo with different settings
D=${SAMPLE:-$HOME/demo}; mkdir -p "$D/config" "$D/state" "$HOME/record"
exec 9>>"$D/lockscreen"
if ! flock -n 9; then kill "$(cat "$D/pid")" 2>/dev/null; flock -w 8 9 || { echo "Cannot stop the previous demo."; exit 1; }; fi
echo $$ > "$D/pid"
echo "Preparing, one moment…"
# Build must not swamp the computer
CORES=${CORES:-6} nice -n 15 "$root/tools/test-linux/build.sh" >"$HOME/record/demo-build.log" 2>&1 || { tail -20 "$HOME/record/demo-build.log"; exit 1; }
{ cmake -G Ninja -S "$here" -B "$HOME/build-demo" -DCMAKE_BUILD_TYPE=Release && ninja -C "$HOME/build-demo"; } >"$HOME/record/demo-window.log" 2>&1 || { tail -20 "$HOME/record/demo-window.log"; exit 1; }
export WIN_EXE=$here/build/Frame.exe
if [ "$here/Frame.cs" -nt "$WIN_EXE" ]; then
  mkdir -p "$here/build"; echo '*' >"$here/build/.gitignore"
  /mnt/c/Windows/Microsoft.NET/Framework64/v4.0.30319/csc.exe /nologo /codepage:65001 /optimize /platform:x64 /target:winexe "/out:$(wslpath -w "$here/build")\\Frame.exe" "$(wslpath -w "$here/Frame.cs")" </dev/null || exit 1
fi
export BREADTH=$breadth TALLNESS=$tallness
export XDG_RUNTIME_DIR=$(mktemp -d /tmp/demo-XXXX) XDG_CONFIG_HOME=$D/config XDG_STATE_HOME=$D/state
export XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 XDG_MENU_PREFIX=plasma-
# Without a GPU KWin would turn window animations off
export LANG=cs_CZ.UTF-8 LANGUAGE=cs KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 KWIN_EFFECTS_FORCE_ANIMATIONS=1 KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1
export QML_IMPORT_PATH=$BUILD/qml PLASMA_DEFAULT_SHELL=$ID
export QT_PLUGIN_PATH=$BUILD/plugins PATH=$BUILD:$PATH XDG_DATA_DIRS=$BUILD/share:$HOME/icons-sets/share:$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share
# Screen size from the monitor; scale follows Settings, a new monitor gets its own
python3 "$here/screen.py" "$D/config/kwinoutputconfig.json" "$breadth" "$tallness" "$scaleFactor" "$hz"
[ -f "$D/config/kwinrc" ] || printf '[Plugins]\nblurEnabled=true\ncontrastEnabled=true\n[Effect-blur]\nBlurStrength=13\nNoiseStrength=0\n' > "$D/config/kwinrc"
[ -f "$D/config/kxkbrc" ] || printf '[Layout]\nLayoutList=cz\nUse=true\n' > "$D/config/kxkbrc"
# GPU renders, CARD=0 switches to CPU
KWIN=(kwin_wayland)
if [ "${CARD:-1}" = 1 ] && [ -e /dev/dxg ]; then . "$here/card.sh"; else export LIBGL_ALWAYS_SOFTWARE=1; fi
# Flathub apps are sandboxed: give them our fonts and theme
mkdir -p ~/.local/share/fonts; cp -ru "$BUILD/share/fonts/$ID" ~/.local/share/fonts/; fc-cache ~/.local/share/fonts
command -v flatpak >/dev/null && flatpak override --user --filesystem=xdg-config/gtk-4.0:ro --filesystem=xdg-config/gtk-3.0:ro
unset WAYLAND_DISPLAY DISPLAY
# Sound goes to Windows; the second output is silent, only for testing switching
mkdir -p "$D/config/pipewire/pipewire-pulse.conf.d"; cat > "$D/config/pipewire/pipewire-pulse.conf.d/demo.conf" <<'P'
pulse.cmd = [
  { cmd = "load-module" args = "module-tunnel-sink server=unix:/mnt/wslg/PulseServer sink_name=windows sink_properties='device.description=Windows priority.session=2000'" }
  { cmd = "load-module" args = "module-null-sink sink_name=test sink_properties='device.description=\"Zkušební výstup (bez zvuku)\"'" }
]
P
unset PULSE_SERVER
inside=$XDG_RUNTIME_DIR/inside; cat > "$inside" <<'U'
#!/bin/bash
unset QT_QUICK_BACKEND LD_PRELOAD
# The portal service started before the screen and crashed, it restarts on demand
dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_CONFIG_HOME XDG_DATA_DIRS QT_PLUGIN_PATH QML_IMPORT_PATH 2>/dev/null
pkill -s 0 -f xdg-desktop-portal
kbuildsycoca6 2>/dev/null
( while :; do "$BUILD/leven-shell"; echo "shell exited ($?)"; sleep 1; done ) >"$HOME/record/demo-shell.log" 2>&1 &
sleep 2
"$HOME/build-demo/demo" "$XDG_RUNTIME_DIR/demo" "$WIN_EXE" "${WINDOW:-whole_word}" >"$HOME/record/demo.log" 2>&1
U
chmod +x "$inside"
cat > "$XDG_RUNTIME_DIR/start" <<'U'
#!/bin/bash
pipewire & sleep 0.4; wireplumber & pipewire-pulse & sleep 0.6
# No lock screen: the test account has no password
exec "$@" --no-lockscreen --virtual --socket demo --width "$BREADTH" --height "$TALLNESS" --exit-with-session "$XDG_RUNTIME_DIR/inside"
U
chmod +x "$XDG_RUNTIME_DIR/start"
setsid dbus-run-session -- "$XDG_RUNTIME_DIR/start" "${KWIN[@]}" </dev/null >"$HOME/record/demo-kwin.log" 2>&1 9>&- &
pid=$!
trap 'kill -- -$pid 2>/dev/null; sleep 0.5; rm -rf "$XDG_RUNTIME_DIR"' EXIT; trap exit INT TERM HUP
echo "Running. To quit: Alt+F4 in the demo, or close this window."
wait $pid
grep -v tesser "$HOME/record/demo.log" | head -5
