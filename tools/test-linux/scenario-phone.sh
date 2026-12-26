# Phone link from adding to removal; phone is faked, network is this computer only
S=$XDG_DATA_HOME/Stažené; mkdir -p "$S" "$XDG_DATA_HOME/f"; printf 'XDG_DOWNLOAD_DIR="%s"\n' "$S" >> "$XDG_CONFIG_HOME/user-dirs.dirs"
R=$ID.Devices; phone() { timeout 30 "$BUILD/phone" "$XDG_DATA_HOME/phone" "$@"; }
service() { busctl --user --json=short call "$R" /Devices "$R" "$1" | python3 -c 'import json,sys; d=json.loads(json.load(sys.stdin)["data"][0]); print(eval(sys.argv[1]))' "$2"; }
openSettings; leven-settings phone; sleep 1.5; echo "window: $NX $NY $(window)"; screenshot te-blankMessage
over "without a phone the service does not listen" equals "$(service status 'd["is_running"]')" False
n click 395 336; sleep 1.2; screenshot te-apps
n click 740 592; sleep 0.8; screenshot te-connect
CODE=$(service code 'd["text"]')
over "phone connects" phone pair "$CODE"
sleep 1; screenshot te-is_attached
input key_cap esc; sleep 0.6; screenshot te-list
leven-settings overview; sleep 0.5
for i in 1 2 3; do head -c 90000 /dev/urandom > "$XDG_DATA_HOME/f/IMG_204$i.jpg"; done
phone file "$XDG_DATA_HOME"/f/IMG_204?.jpg >/dev/null; sleep 2.6; screenshot te-photos
over "photos are in Downloads" cmp "$XDG_DATA_HOME/f/IMG_2042.jpg" "$S/IMG_2042.jpg"
input click 1085 42; sleep 2.5; screenshot te-folder
over "Show in folder opens Files" [ -n "$(window files)" ]
over "handled card disappears in the service too" equals "$(service status 'len(d["things"])')" 0
closeHere -x leven-files; sleep 0.8
printf 'MZ' > "$XDG_DATA_HOME/f/hra-setup.exe"; phone file "$XDG_DATA_HOME/f/hra-setup.exe" >/dev/null; sleep 2.4
phone text "tajneheslo123" >/dev/null; sleep 1; screenshot te-program-text
input click 995 84; sleep 0.9; screenshot te-uncovered
input click 1085 42; sleep 0.9; input motion 300 900
over "text can be copied" equals "$(timeout 3 wl-paste -n)" tajneheslo123
phone link "https://www.idos.cz/vlaky" >/dev/null; sleep 7; again; sleep 2; screenshot te-po-startup
over "unhandled link is reminded after panel start" equals "$(service status '[v["kind"] for v in d["things"]]')" "['link']"
leven-settings phone; sleep 1; n click 1121 257; sleep 0.5; screenshot te-removeButton; n click 767 480; sleep 1; screenshot te-removed
over "phone can be removed" [ ! -e "$XDG_DATA_HOME/$ID/devices/paired" ]
over "removed one sends nothing anymore" bash -c '! timeout 20 "$0/phone" "$1/phone" text foreign | grep -q Delivered' "$BUILD" "$XDG_DATA_HOME"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign' $HOME/record/$NAME-settings.log $HOME/record/$NAME-shell.log"
