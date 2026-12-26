# USB stick busy, slow writing and damaged; from the panel menu, UDisks is faked
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"; STAND_INS=$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)
export DISKS_FAKE=$(mktemp -d) DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf"); Z1=$(mktemp)
"$STAND_INS" UDisks2 > "$Z1" 2>&1 & sleep 1
disk() { busctl --address="$DBUS_SYSTEM_BUS_ADDRESS" call org.freedesktop.UDisks2 / org.levenos.Drives "$@" >/dev/null; }
# What Files said; shell messages are only detected by the visible popup
shown() { equals "$(detect 'workspace.stackingOrder.filter(w=>!w.minimizable&&w.frameGeometry.width===368&&w.frameGeometry.height===160).length')" "$1"; }
Z2=$(mktemp); stdbuf -oL dbus-monitor --session "interface='org.freedesktop.Notifications',member='Notify'" > "$Z2" 2>/dev/null &
said() { grep -qF "$1" "$Z2"; }
called() { grep -c "$1(a{sv})" "$Z1"; }
again
disk status s holds; disk plugIn; sleep 7
panel() { input click 1692 1048; sleep 0.6; input click 1650 $1; sleep "${2:-1}"; }
panel 951 2; input click 1692 1048; sleep 0.8; screenshot fl-menu; input key_cap esc
over "the panel menu opens it" equals "$(called Mount)" 1
panel 996; screenshot fl-holds
over "does not power off a flash drive in use" equals "$(called PowerOff)" 0
over "and says so" shown 1
disk status s slowly; sleep 6.5; panel 996 2.2; screenshot fl-slowly
over "warns while saving" shown 1
over "does not power it off while saving" equals "$(called PowerOff)" 0
for i in $(seq 24); do [ "$(called PowerOff)" = 1 ] && break; sleep 0.5; done; sleep 0.8; screenshot fl-done
over "powers it off after saving" equals "$(called PowerOff)" 1
disk status s broken_one; sleep 6; disk plugIn; sleep 7; panel 951; screenshot fl-broken_one
over "reports a damaged one" shown 1
disk pullOut; sleep 0.8; screenshot fl-gone
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign' $HOME/record/$NAME-shell.log"
