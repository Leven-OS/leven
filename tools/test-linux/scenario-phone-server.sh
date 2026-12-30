# Connect to home server Leven Connect by code; server and tablet are faked
S=$XDG_DATA_HOME/Stažené; mkdir -p "$S"; printf 'XDG_DOWNLOAD_DIR="%s"\n' "$S" >> "$XDG_CONFIG_HOME/user-dirs.dirs"
"$BUILD/phone" "$XDG_DATA_HOME/server" server 60 > "$XDG_DATA_HOME/codes.txt" 2>/dev/null & W=$!
status() { busctl --user --json=short call "$ID.Devices" /Devices "$ID.Devices" status | python3 -c 'import json,sys; d=json.loads(json.load(sys.stdin)["data"][0]); print(eval(sys.argv[1]))' "$1"; }
openSettings; leven-settings phone; sleep 1.5; screenshot ts-blankMessage
n click 1097 458; sleep 0.8; screenshot ts-code
input writeOut nesmysl; input key_cap enter; sleep 1; screenshot ts-is_bad
sed -n 1p "$XDG_DATA_HOME/codes.txt" | tr -d '\n' | wl-copy; input key_cap ctrla; input key_cap ctrlv; sleep 0.3; input key_cap enter; sleep 2.5; screenshot ts-done
over "computer is in the family" equals "$(status 'd["household"]["label"]')" Novákovi
input key_cap enter; sleep 0.5
PHONE_LABEL="Tablet Jany" timeout 30 "$BUILD/phone" "$XDG_DATA_HOME/jana" input "$(sed -n 2p "$XDG_DATA_HOME/codes.txt")" >/dev/null; sleep 2; screenshot ts-household
over "Jana's tablet appears by itself" equals "$(status '[z["person"] for z in d["devices"]]')" "['Jana']"
kill $W
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign|Binding loop' $HOME/record/$NAME-settings.log"
