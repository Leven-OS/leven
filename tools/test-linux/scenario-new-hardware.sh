# Fingerprint and Thunderbolt against stand-ins, real hardware is not available
export DBUS_SYSTEM_BUS_ADDRESS=$(bus "$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet/bus.conf")
calls=$XDG_RUNTIME_DIR/calls
STAND_INS=$(find "$BUILD" -name standIns -type f -perm -u+x | head -1); "$STAND_INS" Accounts >/dev/null 2>&1 & accounts=$!
python3 "$(dirname "$SCENARIO")/trial-fingerprint.py" "$calls" & replacement=$!; sleep 1
leven-settings account >"$HOME/record/$NAME-settings.log" 2>&1 & SPID=$!; sleep 3.5; read -r NX NY W H < <(window); screenshot nh-account
n click ${FX:-1076} ${FY:-492}; sleep 1.2; screenshot nh-enrolling; sleep 5; screenshot nh-saved
over "the reader is claimed and enrolled" grep -q "enroll right-index-finger" "$calls"
over "the reader is released after enrolling" grep -q "^release" "$calls"
n click ${TX:-1121} ${TY:-490}; sleep 1.5
over "removing claims the reader and deletes" bash -c "grep -A1 '^claim' $calls | grep -q '^delete'"
kill $SPID; sleep 0.6
leven-settings computer >>"$HOME/record/$NAME-settings.log" 2>&1 & SPID=$!; sleep 3.5; read -r NX NY W H < <(window)
input wheelTurn $((NX+W/2)) $((NY+H/2)) 30; sleep 1; input click $((NX+W/2+100)) $((NY+H-60)); sleep 1.2
input wheelTurn $((NX+W/2)) $((NY+H/2)) 30; sleep 1; screenshot nh-computer
kill $replacement $accounts
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-settings.log"
cat "$calls"
