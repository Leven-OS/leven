# Store: real Flathub list, installs from a local test source; images need network
LIST=~/.local/share/flatpak/appstream/flathub/x86_64/active
D=$(mktemp -d -p ~/.cache/zkousky); T=$(dirname "$SCENARIO")
export LEVEN_TRIAL_LIST=$LIST LEVEN_TRIAL_ORIGIN_SOURCE=$(bash "$T/source-ref-of-apps.sh" "$D/sourceRef" 4000 "$T/source-ref-of-apps.sh")
export XDG_DATA_DIRS=$XDG_DATA_HOME/flatpak/exports/share:$XDG_DATA_DIRS
export FLATPAK_SYSTEM_HELPER_ON_SESSION=1
dbus-update-activation-environment FLATPAK_SYSTEM_DIR FLATPAK_SYSTEM_HELPER_ON_SESSION LEVEN_TRIAL_LIST LEVEN_TRIAL_ORIGIN_SOURCE XDG_DATA_HOME XDG_STATE_HOME XDG_RUNTIME_DIR LANG LANGUAGE PATH
I() { "$Q" "$ID.Installation" /Installation "$ID.Installation.$@"; }
status() { I status | python3 -c 'import json,sys; d=json.load(sys.stdin); u={x["id"]:x for x in d["tasks"]}; n=d["installed"]; sys.exit(not eval(sys.argv[1]))' "$1"; }
wait() { for _ in $(seq 40); do status "$1" && return; sleep 0.3; done; return 1; }
leven-store >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 5; read -r X Y W V < <(window); echo "window $X $Y $W $V"
s() { input "$1" $((X+$2)) $((Y+$3)); sleep 0.8; }
screenshot oo-home
# The test source is unsigned
flatpak remote-modify --user --no-gpg-verify flathub
s click $((236+(W-236)/3)) 220; sleep 4; screenshot oo-krita
over "a link opens the second window in the first" bash -c 'timeout 5 leven-store appstream://org.gimp.GIMP.desktop'
sleep 3; screenshot oo-gimp
over "there is only one window" bash -c "[[ '$(window store)' =~ ^[0-9\ ]+$ ]]"
leven-store appstream://org.kde.krita; sleep 2
s click 500 240; sleep 1.5; screenshot oo-isDownloading
over "Get starts the download" status '"org.kde.krita" in u'
over "the app gets installed" wait '"org.kde.krita" in n'
sleep 1; screenshot oo-done
input wheelTurn 1100 700 10; sleep 1; screenshot oo-below
s click 100 62; input writeOut photoshop; sleep 1.5; screenshot oo-searching
input key_cap esc; sleep 0.5; s click 100 246; sleep 2.5; screenshot oo-partition
input wheelTurn 1100 700 8; sleep 1; screenshot oo-section2
input wheelTurn 1100 700 40; sleep 1; input click 700 890; sleep 1.5; screenshot oo-entire
/usr/libexec/flatpak-system-helper --session --no-idle-exit 2>/dev/null & helper=$!; sleep 0.5
flatpak remote-add --system --no-gpg-verify flathub "file://$D/sourceRef/repo"; flatpak install --system -y --noninteractive flathub org.gimp.GIMP >/dev/null 2>&1
over "a common app is among mine" wait 'n.get("org.gimp.GIMP", {}).get("system")'
s click 100 438; sleep 1; screenshot oo-mine
s click 1065 199; screenshot oo-removeButton; input key_cap tab; input key_cap enter; sleep 0.5
over "removing deletes the app" wait '"org.kde.krita" not in n'
sleep 1; s click 1155 140; screenshot oo-remove2; input key_cap tab; input key_cap enter; sleep 0.5
over "a common one can be removed too" wait '"org.gimp.GIMP" not in n'
kill $helper
s click 100 482; sleep 1; screenshot oo-updates
kill "$(cat "$D/sourceRef/server.pid")"; rm -rf "$D"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|Služba na instalaci' $HOME/record/$NAME-settings.log"
