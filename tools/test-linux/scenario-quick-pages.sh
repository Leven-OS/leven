# Quick settings with Wi-Fi and Bluetooth: more than six tiles, paged
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"
export DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf")
"$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)" >/dev/null 2>&1 & sleep 1; again
invoke toggleQuickSettings; sleep 1; screenshot rs-first
input wheelTurn 1700 750 1; sleep 0.8; screenshot rs-secondOne
input click 1800 712; sleep 2.5; screenshot rs-accessibility
over "tile from second page opens Accessibility" [ -n "$(window settings)" ]
over "card closes" [ "$(invoke isQuickSettingsOpen)" = false ]
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign' $HOME/record/$NAME-shell.log"
