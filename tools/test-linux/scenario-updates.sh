# App update settings against a local source, real apps are untouched
D=$(mktemp -d -p ~/.cache/zkousky); T=$(dirname "$SCENARIO")
export LEVEN_TRIAL_ORIGIN_SOURCE=$(bash "$T/source-ref-of-apps.sh" "$D/sourceRef" 40000 "$T/source-ref-of-apps.sh") LEVEN_TRIAL_SHORTWAIT=yes LEVEN_TRIAL_CHECKSUM=2500
export XDG_DATA_DIRS=$XDG_DATA_HOME/flatpak/exports/share:$XDG_DATA_DIRS
. "$(dirname "$SCENARIO")/service-test.inc"
dbus-update-activation-environment LEVEN_TRIAL_ORIGIN_SOURCE LEVEN_TRIAL_SHORTWAIT XDG_DATA_HOME XDG_STATE_HOME XDG_RUNTIME_DIR LANG LANGUAGE PATH
I() { "$Q" "$ID.Installation" /Installation "$ID.Installation.$@"; }
status() { I status | python3 -c 'import json,sys; d=json.load(sys.stdin); n=d["installed"]; h=d["history"]; sys.exit(not eval(sys.argv[1]))' "$1"; }
wait() { for _ in $(seq 40); do status "$1" && return; sleep 0.3; done; return 1; }
version() { cat "$XDG_DATA_HOME/flatpak/app/$1/current/active/files/version"; }
publishRelease() { ( cd "$D/sourceRef"; echo "$2" >"apps/$1/files/version"; X=apps/$1/files/share/app-info/xmls/$1.xml.gz; zcat "$X" | sed "s/release version=\"[^\"]*\"/release version=\"$2\"/" | gzip >"$X.n"; mv "$X.n" "$X"; flatpak build-export --disable-sandbox -s "$2" repo "apps/$1" stable; flatpak build-update-repo repo ) >/dev/null; }
I specifics app/org.gimp.GIMP/x86_64/stable >/dev/null; flatpak remote-modify --user --no-gpg-verify flathub
I install app/org.kde.krita/x86_64/stable Krita ""; I install app/org.gimp.GIMP/x86_64/stable GIMP ""; wait '"org.kde.krita" in n and "org.gimp.GIMP" in n and not d["tasks"]'
openSettings; leven-settings updates; sleep 1.5; screenshot ak-newer
sed -i 's/^filesystems=host;/filesystems=host;\ndevices=all;/' "$D/sourceRef/apps/org.gimp.GIMP/metadata"; publishRelease org.gimp.GIMP 2; publishRelease org.kde.krita 2
again
over "after login the app updates itself" wait 'len(h)==1 and h[0]["isAutomatic"] and not d["tasks"]'
sleep 0.8; screenshot ak-automatically; over "one that wants new permissions waits" equals "$(version org.gimp.GIMP)" 1
[ -z "${ONLY_IMAGE:-}" ] || { apply dark false; sleep 1; screenshot ak-light; return 0 2>/dev/null || exit 0; }
n click 1098 468; sleep 0.8; screenshot ak-question
input key_cap enter; over "the app can be rolled back" wait 'h[0].get("wasRolledBack") and not d["tasks"]'
over "and has the earlier version" equals "$(version org.kde.krita)" 1
sleep 1; screenshot ak-wasRolledBack
n click 1117 290; sleep 1; over "the switch is saved" status 'd["automatically"] is False'
closeHere -x leven-settings; pkill -s 0 -f 'leven-installation|trial-installation-window'; sleep 1
sed -i 's/"checkedAt": [0-9]*/"checkedAt": 1/' "$XDG_STATE_HOME/$ID/installation.json"
konsole --fullscreen >/dev/null 2>&1 & hra=$!; sleep 2.5; again; sleep 4
over "waits during a game" status 'd["checkedAt"]==1 and not d["isChecking"]'
kill $hra; sleep 1; again; over "asks after the game" wait 'd["checkedAt"]>1'
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop' $HOME/record/$NAME-settings.log $HOME/record/$NAME-shell.log"
kill "$(cat "$D/sourceRef/server.pid")"; rm -rf "$D"
