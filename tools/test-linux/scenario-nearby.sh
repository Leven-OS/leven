# "Everyone" mode from the desktop: tile, panel symbol, the question about a stranger's file
S=$XDG_DATA_HOME/Stažené; mkdir -p "$S" "$XDG_DATA_HOME/f"; printf 'XDG_DOWNLOAD_DIR="%s"\n' "$S" >> "$XDG_CONFIG_HOME/user-dirs.dirs"
R=$ID.Devices; API=https://127.0.0.1:53317/api/localsend/v2
service() { busctl --user --json=short call "$R" /Devices "$R" status | python3 -c 'import json,sys; d=json.loads(json.load(sys.stdin)["data"][0]); print(eval(sys.argv[1]))' "$1"; }
read -r W H < <(detect 'workspace.virtualScreenSize.width+" "+workspace.virtualScreenSize.height')
# stranger name file…|--text words: curl plays a LocalSend device that is not ours
stranger() { python3 - "$API" "$XDG_DATA_HOME/f" "$@" <<'P' &
import json,os,subprocess,sys
api,folder,name,*files=sys.argv[1:]
def curl(url,*more): return subprocess.run(["curl","-sk","-m","90","-X","POST",url,"-w","\n%{http_code}",*more],capture_output=True,text=True).stdout.rsplit("\n",1)
if files[0]=="--text":
    offer={"m":{"id":"m","fileName":"m.txt","size":len(files[1].encode()),"fileType":"text/plain","preview":files[1]}}
else:
    offer={f:{"id":f,"fileName":f,"size":os.path.getsize(folder+"/"+f),"fileType":"application/octet-stream"} for f in files}
body,code=curl(api+"/prepare-upload","-H","Content-Type: application/json","-d",json.dumps({"info":{"alias":name,"version":"2.1","deviceType":"mobile","fingerprint":"0"*64,"port":53317,"protocol":"https"},"files":offer}))
open(folder+"/answer","w").write(code)
if code=="200":
    a=json.loads(body)
    for f,token in a["files"].items():
        curl(f"{api}/upload?sessionId={a['sessionId']}&fileId={f}&token={token}","--data-binary","@"+folder+"/"+f)
P
sleep 1.6; }
answered() { for _ in $(seq 30); do [ -s "$XDG_DATA_HOME/f/answer" ] && break; sleep 0.2; done; cat "$XDG_DATA_HOME/f/answer"; rm -f "$XDG_DATA_HOME/f/answer"; }
for i in 1 2; do head -c 90000 /dev/urandom > "$XDG_DATA_HOME/f/IMG_204$i.jpg"; done
listening() { ss -Hlnt 'sport = :53317' | grep -q .; }
over "no port before it is turned on" bash -c '! ss -Hlnt "sport = :53317" | grep -q .'
invoke toggleQuickSettings; sleep 1.2; screenshot ls-quick
input click $((W-120)) $((H-294)); sleep 1; screenshot ls-menu
input click $((W-186)) $((H-165)); sleep 2
over "Everyone in the tile opens the port" listening
screenshot ls-everyone
input key_cap esc; sleep 0.8; screenshot ls-panel
stranger "Phone Petr" IMG_2041.jpg IMG_2042.jpg; screenshot ls-question
CX=$((W/2)) CY=$((H/2))
accept() { input click $((CX+163)) $((CY+$1)); sleep 1.5; }
reject() { input click $((CX+75)) $((CY+$1)); sleep 1.5; }
asking() { service 'int(bool(d["offer"]))'; }
over "the sender is asked about" equals "$(asking)" 1
over "nothing is saved before Accept" [ -z "$(ls "$S")" ]
accept 72; over "Accept saves the files" cmp "$XDG_DATA_HOME/f/IMG_2042.jpg" "$S/IMG_2042.jpg"
over "and the question is gone" equals "$(asking)" 0
screenshot ls-arrived
rm -f "$XDG_DATA_HOME/f/answer"
stranger "Phone Petr" --text "tajneheslo123"; screenshot ls-message
reject 62; over "Reject answers the sender with a refusal" equals "$(answered)" 403
stranger "Phone Petr" IMG_2041.jpg; reject 62; over "the second refusal too" equals "$(answered)" 403
stranger "Phone Petr" IMG_2041.jpg; screenshot ls-third
input click $((CX-40)) $((CY+62)); sleep 2
over "Turn off sharing refuses" equals "$(answered)" 403
over "and closes the port" bash -c '! ss -Hlnt "sport = :53317" | grep -q .'
over "only two files are in Downloads" equals "$(ls "$S" | wc -l)" 2
invoke toggleQuickSettings; sleep 1; input click $((W-120)) $((H-294)); sleep 0.8; input click $((W-186)) $((H-165)); sleep 1.5; input key_cap esc; sleep 0.8
input motion $((CX)) $((CY)); stranger "Phone Petr" IMG_2041.jpg
input click $CX $((CY-60)); sleep 0.5; input key_cap esc; sleep 1.5
over "Esc rejects once the person is in the window" equals "$(answered)" 403
apply doNotDisturb true
stranger "Phone Petr" IMG_2041.jpg; screenshot ls-quiet
over "under Do not disturb it waits without an answer" equals "$(asking)" 1
pkill -s 0 -f "curl -sk -m 90"; sleep 2
over "a sender who gave up is noted" equals "$(service '"missed" in [v["kind"] for v in d["things"]]')" True
apply doNotDisturb false; sleep 0.5; screenshot ls-missed
# The notification counter next to the clock pushes the symbol left
input click $((W-236)) $((H-34)); sleep 2
over "the panel symbol turns Everyone off" bash -c '! ss -Hlnt "sport = :53317" | grep -q .'
screenshot ls-off
openSettings; leven-settings phone; sleep 1.5; screenshot ls-settings
