# Clock: add alarm, timer with app closed, stop, snooze, shell crash while ringing
B="$XDG_CONFIG_HOME/$ID/alarms.json"; S="$XDG_CONFIG_HOME/$ID/ringing.json"
ringing() { [ "$("$Q" "$ID.Shell" /Alarms "$ID.Alarms.somethingRings")" = "$1" ]; }
option() { python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); sys.exit(not eval(sys.argv[2]))' "$1" "$2"; }
# Entry written from outside as if by the app: timer in N seconds
countdown() { python3 - "$B" "$1" <<'P'
import datetime,json,os,sys
p,n=sys.argv[1:]; t=datetime.datetime.now(datetime.timezone.utc)+datetime.timedelta(seconds=int(n))
d=json.load(open(p)); d["countdown"]={"end":t.strftime("%Y-%m-%dT%H:%M:%S.000Z"),"len":60,"remaining":0}
json.dump(d,open(p+".n","w")); os.replace(p+".n",p)
P
}
clock() { "$BUILD/leven-clock" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; read -r X Y W V < <(window); echo "window $X $Y $W $V"; }
s() { input "$1" $((X+$2)) $((Y+$3)); sleep 0.7; }
clock; screenshot h-generic
s click $((W/2)) $((V-34)); input writeOut 730; sleep 0.4; screenshot h-fresh; input key_cap enter; sleep 0.8; screenshot h-alarm
over "the alarm was saved once" option "$B" 'len(d["alarms"])==1 and d["alarms"][0]["time"]==450 and d["alarms"][0]["turnedOn"]'
s click $((W/2)) 64; screenshot h-countdown
s click $((W/2+70)) 64; s click $((W/2-50)) $((V/2+80)); sleep 1; screenshot h-stopwatch
closeHere -x leven-clock; sleep 0.5
countdown 2; sleep 3.5; screenshot h-ringing
over "the timer rings even with the app closed" ringing true
over "a sound plays" here -x pw-play
again; over "keeps ringing after a shell crash" ringing true
screenshot h-afterCrash
over "the popup is not an ordinary window" [ "$(detect 'workspace.stackingOrder.filter(w=>w.normalWindow&&w.minimizable).length')" = 0 ]
"$Q" "$ID.Shell" /Alarms "$ID.Alarms.stash"; sleep 0.5
over "snooze goes silent" ringing false
over "the snooze was saved" option "$S" 'any(v["stashed"] for v in d["statuses"].values())'
clock; screenshot h-stashed; closeHere -x leven-clock
countdown 1; sleep 2.5; over "a new timer rings" ringing true
input click 1085 42; sleep 0.7; screenshot h-is_off
over "the Turn off button stops it" ringing false
sleep 1; over "the sound went silent" bash -c "! pgrep -x pw-play >/dev/null"
Z=/usr/lib/x86_64-linux-gnu/libexec/kscreenlocker_greet
countdown 1; sleep 2.5
LEVEN_TRIAL=1 "$Z" --testing --shell "$ID" >"/tmp/lockscreen-$NAME" 2>&1 & lockscreen=$!; sleep 3; screenshot h-lockscreen
over "rings on the lock screen" ringing true
input click 830 142; sleep 0.8; screenshot h-lockscreen-quiet
over "the alarm can be turned off even without the password" ringing false
kill $lockscreen; sleep 0.4
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type' $HOME/record/$NAME-settings.log $HOME/record/$NAME-shell.log"
