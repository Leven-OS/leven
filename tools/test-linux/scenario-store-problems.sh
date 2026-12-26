# Store failures: low space, unverified author, offline; needs the Flathub list
LIST=~/.local/share/flatpak/appstream/flathub/x86_64/active
D=$(mktemp -d -p ~/.cache/zkousky); T=$(dirname "$SCENARIO"); mkdir "$D/list"; ln -s "$(readlink -f $LIST)"/* "$D/list/"; rm "$D"/list/appstream.xml*
python3 - $LIST "$D/list" <<'P'
import gzip,os,re,sys
c=sys.argv[1]+"/appstream.xml"; t=open(c,encoding="utf8").read() if os.path.exists(c) else gzip.open(c+".gz","rt",encoding="utf8").read()
t=re.sub(r"<component[^>]*>(?:(?!</component>).)*?<id>org\.gimp\.GIMP(?:\.desktop)?</id>.*?</component>",lambda m:m[0].replace("flathub::verification::verified","x"),t,count=1,flags=re.S)
gzip.open(sys.argv[2]+"/appstream.xml.gz","wt",encoding="utf8",compresslevel=1).write(t); open(sys.argv[2]+"/appstream.xml","w",encoding="utf8").write(t)
P
export LEVEN_TRIAL_LIST=$D/list LEVEN_TRIAL_ORIGIN_SOURCE=$(bash "$T/source-ref-of-apps.sh" "$D/sourceRef" 3000 "$T/source-ref-of-apps.sh")
export XDG_DATA_DIRS=$XDG_DATA_HOME/flatpak/exports/share:$XDG_DATA_DIRS
( cd "$D/sourceRef"; printf '[Session Bus Policy]\norg.freedesktop.Flatpak=talk\n' >>apps/org.gimp.GIMP/metadata; flatpak build-export --disable-sandbox -s 2 repo apps/org.gimp.GIMP stable && flatpak build-update-repo repo ) >/dev/null
. "$T/service-test.inc"
mkdir -p "$XDG_STATE_HOME/$ID"; echo '{"queue":[{"id":"org.gimp.GIMP","kind":"installation","refs":["app/org.gimp.GIMP/x86_64/stable"],"label":"GIMP","attempts":1,"error":"spot","isMissing":1340000000}]}' >"$XDG_STATE_HOME/$ID/installation.json"
dbus-update-activation-environment LEVEN_TRIAL_LIST LEVEN_TRIAL_ORIGIN_SOURCE XDG_DATA_HOME XDG_STATE_HOME XDG_RUNTIME_DIR LANG LANGUAGE PATH
I() { "$Q" "$ID.Installation" /Installation "$ID.Installation.$@"; }
status() { I status | python3 -c 'import json,sys; d=json.load(sys.stdin); u={x["id"]:x for x in d["tasks"]}; n=d["installed"]; sys.exit(not eval(sys.argv[1]))' "$1"; }
wait() { for _ in $(seq ${2:-40}); do status "$1" && return; sleep 0.3; done; return 1; }
leven-store appstream://org.gimp.GIMP >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 7; screenshot ox-spot
over "a failed installation stayed even after a restart" status 'u["org.gimp.GIMP"]["error"]=="spot"'
read -r X Y W V < <(window); input click $((X+W-133)) $((Y+322)); sleep 4; screenshot ox-freeUp; over "Free up space opens Settings" here -x leven-settings; closeHere -x leven-settings; sleep 0.6
I forget org.gimp.GIMP; sleep 1; screenshot ox-unverified
flatpak remote-modify --user --no-gpg-verify flathub
leven-store appstream://org.kde.krita; sleep 3; I install app/org.kde.krita/x86_64/stable Krita org.kde.krita; sleep 2.5
kill -9 "$(cat "$D/sourceRef/server.pid")"; over "an outage waits for the internet" wait 'u["org.kde.krita"]["status"]=="offlineCount"' 80; sleep 0.8; screenshot ox-offlineCount
( cd "$D/sourceRef"; echo 40000 >speed; exec python3 server.py "$(cat port)" >/dev/null 2>&1 ) & server=$!
over "and then finishes by itself" wait '"org.kde.krita" in n' 130; sleep 1; screenshot ox-then
kill $server; pkill -f "server.py $(cat "$D/sourceRef/port")"; rm -rf "$D"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type' $HOME/record/$NAME-settings.log"
