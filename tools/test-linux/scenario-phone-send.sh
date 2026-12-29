# Send to phone from Files, clipboard and Stash; phone is examples/phone.rs
S=$XDG_DATA_HOME/Stažené; mkdir -p "$S"; printf 'XDG_DOWNLOAD_DIR="%s"\n' "$S" >> "$XDG_CONFIG_HOME/user-dirs.dirs"
R=$ID.Devices; T=$XDG_DATA_HOME/phone; phone() { timeout 40 "$BUILD/phone" "$T" "$@"; }
service() { busctl --user --json=short call "$R" /Devices "$R" "$1" | python3 -c 'import json,sys; d=json.loads(json.load(sys.stdin)["data"][0]); print(eval(sys.argv[1]))' "$2"; }
phone pair "$(service code 'd["text"]')" >/dev/null; echo "smlouva o nájmu" > "$S/smlouva.txt"; sleep 0.5
leven-files "$S" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; read -r NX NY _ < <(window); echo "window $(window)"
phone listen 7 >/dev/null & sleep 0.7
input toRight $((NX+300)) $((NY+${LINE:-150})); sleep 0.6; screenshot tp-menu
n click 342 282; sleep 0.8; n click 350 ${SEND:-168}; sleep 2.5; screenshot tp-sent; wait $!
over "file from Files arrives at the phone" cmp "$S/smlouva.txt" "$T/received/smlouva.txt"
apply clipboardHistory true; printf 'Sraz v 18:00 u nádraží' | timeout 3 wl-copy; sleep 0.6
"$Q" "$ID.Shell" /Shell "$ID.Shell.toggleClipboard"; sleep 1; input motion ${OVER_TEXT:-1700 200}; sleep 0.5; screenshot tp-clipboard
input click ${PHONE_TEXT:-1812 162}; sleep 1
over "clipboard text waits for the powered off phone" [ "$(service status '[o["text"] for o in d["outgoing"]]')" = "['Sraz v 18:00 u nádraží']" ]
screenshot tp-waiting; phone listen 7 >/dev/null; sleep 0.5
over "and is sent as soon as the phone connects" [ "$(service status 'len(d["outgoing"])')" = 0 ]
input key_cap esc; sleep 0.4; ffmpeg -y -nostdin -loglevel error -f lavfi -i gradients=s=1200x700:d=1 -frames:v 1 "$S/hory.png"
leven-photos "$S/hory.png" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; input toRight 700 400; sleep 0.7; screenshot tp-photos
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign' $HOME/record/$NAME-settings.log $HOME/record/$NAME-shell.log"
