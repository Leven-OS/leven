# Mouse, power and per-app notifications, Settings on private buses
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"; STAND_INS=$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)
export DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf")
SESSION=$(bus "$SERVICES/bus.conf"); Z1=$(mktemp)
"$STAND_INS" UPower hadess >/dev/null 2>&1 &
DBUS_SYSTEM_BUS_ADDRESS=$SESSION "$STAND_INS" org.kde > "$Z1" 2>&1 & sleep 1
settingsCmd() { DBUS_SESSION_BUS_ADDRESS=$SESSION leven-settings "$@"; }
settingsCmd mouse >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; read -r NX NY _ < <(window); echo "window: $NX $NY"
screenshot np-mouse
n click 1117 293
over "the left-handed switch reaches the mouse" grep -q "event2 Set leftHanded = true" "$Z1"
n click 1117 233
over "turning acceleration off enables flat movement" grep -q "event2 Set pointerAccelerationProfileFlat = true" "$Z1"
n click 900 173
over "speed is sent as a number between -1 and 1" grep -qE "event2 Set pointerAcceleration = 0\.[0-9]" "$Z1"
over "mouse settings do not touch the touchpad" bash -c "! grep -q 'event3 Set' $Z1"
screenshot np-mouse2
input motion 1100 600; input wheelTurn 1100 600 8; sleep 1; screenshot np-mouse-end
input click 1200 370; sleep 0.8
over "scrolling speed reaches the mouse" grep -qE "event2 Set scrollFactor = 1\.[0-9]" "$Z1"
settingsCmd power; sleep 1.2; screenshot np-power
n click 1084 317; sleep 0.5; screenshot np-selection
n click 400 555
over "Never is saved for power from the cable" bash -c "grep -A3 -F '[AC][Display]' '$XDG_CONFIG_HOME/powerdevilrc' | grep -q 'TurnOffDisplayWhenIdle=false'"
over "battery power is unchanged" bash -c "! grep -qF '[Battery]' '$XDG_CONFIG_HOME/powerdevilrc'"
over "the power service learns of the change" grep -q refreshStatus "$Z1"
# Notifications: the test's real bus, where our shell receives them
export DBUS_SYSTEM_BUS_ADDRESS
send() { gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications --method org.freedesktop.Notifications.Notify "Dolphin" 0 "folder" "$1" "Kopírování skončilo" "[]" "{'desktop-entry': <'org.kde.dolphin'>}" -- -1 >/dev/null; sleep 1.5; }
send "Hotovo"
over "shell si aplikaci zapamatuje" grep -rq "org.kde.dolphin" "$XDG_CONFIG_HOME/plasmanotifyrc"
# Notification popup, same measure as in island.inc
shown() { equals "$(detect 'workspace.stackingOrder.filter(w=>!w.minimizable&&w.frameGeometry.width===368&&w.frameGeometry.height===160).length')" "$1"; }
over "povolená aplikace oznámení ukáže" shown 1
closeHere -f "leven-settings mouse"; sleep 0.5
leven-settings notification >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; input motion 300 1000
sleep 5; n click 1117 435; sleep 1; screenshot np-muted
send "Tohle nemá být vidět"
over "umlčená aplikace už nic neukáže" shown 0
n click 1117 435; sleep 1; input motion 300 1000
over "po povolení se nevynoří stará oznámení" shown 0
send "Zase vidět"; screenshot np-zase
over "po povolení v Nastavení se oznámení zase ukáže" shown 1
over "bez chyb v záznamu" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign' $HOME/record/$NAME-settings.log $HOME/record/$NAME-shell.log"
