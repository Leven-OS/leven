# All Settings pages over fake services on a private bus
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"
export DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf")
export PATH="$SERVICES:$PATH"
"$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)" > /tmp/standIns-$NAME 2>&1 & sleep 1
leven-settings internet >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3
for s in overview internet ports bluetooth phone notification account language time apps computer design windows panel screen sound; do
    leven-settings $s >/dev/null 2>&1; sleep 1.1; screenshot ns-$s
done
leven-settings app >/dev/null 2>&1; sleep 1.5; read -r X Y W V < <(window)
input click $((X+130)) $((Y+130)); input writeOut "programy z win"; sleep 1; screenshot ns-searching; input key_cap enter; sleep 1.5; screenshot ns-standIns
over "Settings is running" here -x leven-settings
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign' $HOME/record/$NAME-settings.log"
