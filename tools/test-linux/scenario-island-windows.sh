# Island and windows: strip under maximized, nothing in films, alarm always, no focus steal
. "$(dirname "$SCENARIO")/island.inc"
B="$XDG_CONFIG_HOME/$ID/alarms.json"
countdown() { python3 - "$B" "$1" <<'P'
import datetime,json,os,sys
p=sys.argv[1]; t=datetime.datetime.now(datetime.timezone.utc)+datetime.timedelta(seconds=int(sys.argv[2]))
d=json.load(open(p)) if os.path.exists(p) else {"version":1,"alarms":[]}
d["countdown"]={"end":t.strftime("%Y-%m-%dT%H:%M:%S.000Z"),"len":60,"remaining":0}
os.makedirs(os.path.dirname(p),exist_ok=True); open(p+".n","w").write(json.dumps(d)); os.replace(p+".n",p)
P
}
countdown 90; sleep 1.5; screenshot o-countdown; over "the timer shows up" equals "$(islandWindows)" 1
leven-editor >/dev/null 2>&1 & sleep 3
detect 'workspace.activeWindow.setMaximize(true,true)' >/dev/null; sleep 1; screenshot o-maximized
send Pošta mail-message "Petra Malá" "Dorazíte zítra?"; screenshot o-above-oknem
input writeOut ahoj; sleep 0.5; over "typing stays in the window" [ "$(detect 'workspace.activeWindow.minimizable')" = true ]; screenshot o-isTyping
detect 'workspace.activeWindow.fullScreen=true' >/dev/null; sleep 1.2; screenshot o-film
over "does not show over a film" equals "$(islandWindows)" 0
countdown 1; sleep 3; screenshot o-alarm; over "the alarm does" equals "$(islandWindows)" 1
islandErrors
