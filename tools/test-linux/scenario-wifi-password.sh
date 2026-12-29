# Saved Wi-Fi password shown on request, against the made-up network service
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"; STAND_INS=$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)
export DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf")
"$STAND_INS" NetworkManager >/dev/null 2>&1 & sleep 1
leven-settings internet >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY _ < <(window); screenshot wp-page
n click 970 156; sleep 1.2; screenshot wp-details
n click 1094 295; sleep 1; screenshot wp-shown
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-settings.log"
