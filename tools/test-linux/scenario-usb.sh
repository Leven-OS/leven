# USB stick: notice, open, eject from panel and Files; UDisks is faked
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"; STAND_INS=$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)
export DISKS_FAKE=$(mktemp -d) DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf"); Z1=$(mktemp)
"$STAND_INS" UDisks2 > "$Z1" 2>&1 & sleep 1
disk() { busctl --address="$DBUS_SYSTEM_BUS_ADDRESS" call org.freedesktop.UDisks2 / org.levenos.Drives "$@" >/dev/null; }
# What Files said; shell messages are only detected by the visible popup
shown() { equals "$(detect 'workspace.stackingOrder.filter(w=>!w.minimizable&&w.frameGeometry.width===368&&w.frameGeometry.height===200).length')" "$1"; }
Z2=$(mktemp); stdbuf -oL dbus-monitor --session "interface='org.freedesktop.Notifications',member='Notify'" > "$Z2" 2>/dev/null &
said() { grep -qF "$1" "$Z2"; }
called() { grep -c "$1(a{sv})" "$Z1"; }
again
sleep 1; over "the internal disk of the computer is not announced" shown 0
disk plugIn; sleep 1.5; screenshot fl-inserted
over "an inserted flash drive is announced" shown 1
over "it does not mount by itself" equals "$(called Mount)" 0
input click 1085 42; sleep 3; read -r NX NY _ < <(window); echo "window: $NX $NY"; screenshot fl-files
over "Open mounts it" equals "$(called Mount)" 1
over "and shows it in Files" bash -c "[ '$(detect 'String(workspace.activeWindow.caption)')' = 'PHOTOS 2026' ]"
# The Pictures folder may be missing, the stick is one row lower with it
sleep 5; n click 180 $((538 + ($([ -d "$HOME/Pictures" ] && echo 40 || echo 0)))); sleep 1.2; screenshot fl-ejected
over "eject from Files unmounts and powers it off" equals "$(called Unmount) $(called PowerOff)" "1 1"
over "says it can be removed" said "PHOTOS 2026 můžete vytáhnout"
over "Files leaves the folder" bash -c "[ '$(detect 'String(workspace.activeWindow.caption)')' != 'PHOTOS 2026' ]"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign' $HOME/record/$NAME-shell.log"
