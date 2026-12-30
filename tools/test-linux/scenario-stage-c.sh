# Stage C: mono audio & balance, screen rotation, lid with external monitor, hotspot
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"; STAND_INS=$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)
SESSION=$(bus "$SERVICES/bus.conf"); Z1=$(mktemp)
DBUS_SYSTEM_BUS_ADDRESS=$SESSION "$STAND_INS" org.kde > "$Z1" 2>&1 & sleep 1
DBUS_SESSION_BUS_ADDRESS=$SESSION leven-settings accessibility >"$HOME/record/$NAME-acc.log" 2>&1 & SPID=$!; sleep 3; read -r NX NY W H < <(window); screenshot sc-acc
input wheelTurn $((NX+W/2)) $((NY+H/2)) 20; sleep 0.8; screenshot sc-acc-mid
kill $SPID 2>/dev/null || true; sleep 0.5

leven-settings screen >"$HOME/record/$NAME-screen.log" 2>&1 & SPID=$!; sleep 3; read -r NX NY W H < <(window); screenshot sc-screen
kill $SPID 2>/dev/null || true; sleep 0.5

DBUS_SYSTEM_BUS_ADDRESS=$SESSION DBUS_SESSION_BUS_ADDRESS=$SESSION leven-settings power >"$HOME/record/$NAME-power.log" 2>&1 & SPID=$!; sleep 3; read -r NX NY W H < <(window)
input wheelTurn $((NX+W/2)) $((NY+H/2)) 30; sleep 0.8; screenshot sc-power
kill $SPID 2>/dev/null || true; sleep 0.5

over "no errors in accessibility log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-acc.log"
over "no errors in screen log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-screen.log"
over "no errors in power log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-power.log"
