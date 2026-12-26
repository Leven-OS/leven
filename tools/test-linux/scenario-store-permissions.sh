# Store asks when an update wants new permissions; needs the Flathub list
LIST=~/.local/share/flatpak/appstream/flathub/x86_64/active
D=$(mktemp -d -p ~/.cache/zkousky); T=$(dirname "$SCENARIO")
export LEVEN_TRIAL_LIST=$LIST LEVEN_TRIAL_ORIGIN_SOURCE=$(bash "$T/source-ref-of-apps.sh" "$D/sourceRef" 4000 "$T/source-ref-of-apps.sh")
export XDG_DATA_DIRS=$XDG_DATA_HOME/flatpak/exports/share:$XDG_DATA_DIRS
. "$(dirname "$SCENARIO")/service-test.inc"
dbus-update-activation-environment LEVEN_TRIAL_LIST LEVEN_TRIAL_ORIGIN_SOURCE XDG_DATA_HOME XDG_STATE_HOME XDG_RUNTIME_DIR LANG LANGUAGE PATH
I() { "$Q" "$ID.Installation" /Installation "$ID.Installation.$@"; }
status() { I status | python3 -c 'import json,sys; d=json.load(sys.stdin); u={x["id"]:x for x in d["tasks"]}; n=d["installed"]; sys.exit(not eval(sys.argv[1]))' "$1"; }
wait() { for _ in $(seq 40); do status "$1" && return; sleep 0.3; done; return 1; }
leven-store appstream://org.gimp.GIMP >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 5; read -r X Y W V < <(window)
s() { input "$1" $((X+$2)) $((Y+$3)); sleep 0.8; }
flatpak remote-modify --user --no-gpg-verify flathub
I install app/org.gimp.GIMP/x86_64/stable GIMP ""; over "installs" wait '"org.gimp.GIMP" in n'
( cd "$D/sourceRef"; echo 2 >apps/org.gimp.GIMP/files/version; sed -i 's/^filesystems=host;/filesystems=host;\ndevices=all;/' apps/org.gimp.GIMP/metadata; flatpak build-export --disable-sandbox -s 2 repo apps/org.gimp.GIMP stable && flatpak build-update-repo repo ) >/dev/null
I checkNow true; over "knows in advance that it wants more" wait 'd["newPermissions"].get("org.gimp.GIMP")==["devices"]'
s click 100 482; sleep 1; screenshot op-list
s click ${FOR_UPDATE:-1140 244}; sleep 0.8; screenshot op-question
over "nothing happens without consent" status 'not u and any("GIMP" in x for x in d["updates"])'
input key_cap tab; input key_cap enter; over "updates after consent" wait 'not u and not any("GIMP" in x for x in d["updates"])'; screenshot op-done
kill "$(cat "$D/sourceRef/server.pid")"; rm -rf "$D"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type' $HOME/record/$NAME-settings.log"
