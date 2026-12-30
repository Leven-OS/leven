# Mouse settings: right click method on the page, rare options one level down
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"; STAND_INS=$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)
SESSION=$(bus "$SERVICES/bus.conf"); Z1=$(mktemp)
DBUS_SYSTEM_BUS_ADDRESS=$SESSION "$STAND_INS" org.kde > "$Z1" 2>&1 & sleep 1
DBUS_SESSION_BUS_ADDRESS=$SESSION leven-settings mouse >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY W H < <(window); screenshot mm-page
# The right click switch is the sixth switch on the page
if [ "$H" -ge 800 ]; then n click 1117 712
over "right click in the corner reaches the touchpad" grep -q "event3 Set clickMethodAreas = true" "$Z1"; fi
down() { input wheelTurn $((NX+W/2)) $((NY+H/2)) 20; sleep 1; }
down; screenshot mm-end
over "scrolling changes no value" bash -c "! grep -q scrollFactor $Z1"
input click $((NX+W/2+100)) $((NY+H-60)); sleep 1; screenshot mm-more
n click 1117 174; screenshot mm-changed
over "a rare switch reaches the mouse" grep -q "event2 Set middleEmulation = true" "$Z1"
if [ "$H" -ge 800 ]; then
  n click 1117 294; sleep 0.5
  over "turning off middle-click paste writes kwinrc" grep -q "EnablePrimarySelection=false" "$XDG_CONFIG_HOME/kwinrc"
fi
down; input click $((NX+401)) $((NY+H-${RESTORE:-50})); sleep 0.8; screenshot mm-restored
if [ "$H" -ge 800 ]; then
  over "restore turns the rare switch off again" grep -q "event2 Set middleEmulation = false" "$Z1"
  over "restore turns middle-click paste on again" grep -q "EnablePrimarySelection=true" "$XDG_CONFIG_HOME/kwinrc"
fi
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-settings.log"
