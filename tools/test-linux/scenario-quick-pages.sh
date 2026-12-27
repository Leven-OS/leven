# Quick settings with Wi-Fi and Bluetooth: more than six tiles, paged
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"
export DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf")
"$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)" >"$XDG_RUNTIME_DIR/standIns" 2>&1 & sleep 1; again
invoke toggleQuickSettings; sleep 1; screenshot rs-first
input click 1800 855; sleep 0.8; screenshot rs-power
input key_cap down; input key_cap down; input key_cap down; input key_cap enter; sleep 1.2; screenshot rs-power-full
over "power mode can be switched" grep -q "Set ActiveProfile = performance" "$XDG_RUNTIME_DIR/standIns"
input wheelTurn 1700 750 1; sleep 0.8; screenshot rs-secondOne
input click 1600 785; sleep 2.5; screenshot rs-accessibility
over "tile from second page opens Accessibility" [ -n "$(window settings)" ]
over "card closes" [ "$(invoke isQuickSettingsOpen)" = false ]
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign' $HOME/record/$NAME-shell.log"
