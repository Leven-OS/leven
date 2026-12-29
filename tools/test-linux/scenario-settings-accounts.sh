# Online accounts in Settings and Files against a stand-in ZimaOS
# KDE's wallet would ask for a new wallet password, the stand-in takes its name
closeHere -x ksecretd; sleep 1
T=$(mktemp -d); . "$(dirname "$SCENARIO")/accounts-server.sh"; start_zima "$T"
export LEVEN_TRIAL_ZT_HELPER=$BUILD/leven-zerotier
dbus-update-activation-environment LEVEN_TRIAL_SCAN LEVEN_TRIAL_SMB_PORT LEVEN_TRIAL_ZT_ROOT LEVEN_TRIAL_ZT_HELPER XDG_CONFIG_HOME XDG_RUNTIME_DIR XDG_DATA_HOME
openSettings; leven-settings account; sleep 2.5; echo "window: $NX $NY"; screenshot a-page
n click 1096 548; sleep 4; screenshot a-search
read -r _ _ _ NH < <(window); n click 600 $((NH/2+4)); sleep 0.8; input writeOut "$USER"; input key_cap enter; sleep 0.3
input writeOut wrong; input key_cap enter; sleep 3; screenshot a-wrong
input key_cap ctrla; input writeOut "right password"; input key_cap enter; sleep 6; screenshot a-added
F=$XDG_CONFIG_HOME/$ID/accounts.json
over "the account is saved" grep -q "ZimaOS-HD" "$F"
over "without the password" bash -c '! grep -q "right password" "$1"' _ "$F"
n click 700 548; sleep 1; screenshot a-detail
drive() { python3 -c 'import json,sys; print([d[sys.argv[3]] for d in json.load(open(sys.argv[1]))[0]["drives"] if d["name"]==sys.argv[2]][0])' "$F" "$1" "$2"; }
HD=$(drive ZimaOS-HD path)
over "the drive is an ordinary folder" [ -f "$HD/note.txt" ]
leven-files >/dev/null 2>&1 & sleep 3; read -r FX FY _ < <(window files); input click $((FX+96)) $((FY+388)); sleep 2; screenshot a-files
closeHere -x leven-files; sleep 0.8
# A silent server: the page says so and offers to try again
ZIMA=${SERVERS%% *}; kill -STOP $ZIMA
timeout 100 busctl --user --timeout=90 call $ID.Accounts /Accounts $ID.Accounts Connect s "zimaos:$USER@$Z" >/dev/null; sleep 1; screenshot a-problem
kill -CONT $ZIMA; n click 1079 139; sleep 4; screenshot a-again
over "trying again brings it back" bash -c 'grep -q "\"problem\": \"\"" "$1"' _ "$F"
n click 1117 234; sleep 2.5; screenshot a-drive-off
over "a drive can be switched off" equals "$(drive Photos on)" False
n click 1087 411; sleep 0.8; screenshot a-remove
input key_cap enter; sleep 3; screenshot a-removed
over "the account can be removed" equals "$(tr -d ' \n' <"$F")" "[]"
over "its drive is disconnected" [ ! -e "$HD/note.txt" ]
# The same server by its ID, through the helper and a stand-in ZeroTier
n click 1096 548; sleep 4; screenshot b-search
read -r _ _ NW NH < <(window); n click $((NW/2-110)) $((NH/2+60)); sleep 0.8
input writeOut 1234567890abcdef; screenshot b-id
input key_cap enter; sleep 1.5; screenshot b-signin
input writeOut "$USER"; input key_cap enter; sleep 0.3; input writeOut "right password"; input key_cap enter; sleep 8; screenshot b-added
C=$LEVEN_TRIAL_ZT_ROOT/calls
over "the account is added by ID" grep -q '"network": "1234567890abcdef"' "$F"
over "the computer joined without names or default route" bash -c 'grep -q "join 1234567890abcdef" "$1" && grep -q "allowDNS=0" "$1" && grep -q "allowDefault=0" "$1"' _ "$C"
n click 700 548; sleep 1; screenshot b-detail
n click 1087 411; sleep 0.8; input key_cap enter; sleep 3; screenshot b-removed
over "removing it leaves the network" grep -q "leave 1234567890abcdef" "$C"
over "no errors in the log" bash -c '! grep -qE "TypeError|ReferenceError|Unable to assign" "$1"' _ "$HOME/record/$NAME-settings.log"
fusermount3 -uz "$XDG_RUNTIME_DIR/gvfs" 2>/dev/null; kill $SERVERS 2>/dev/null; rm -rf "$T"
