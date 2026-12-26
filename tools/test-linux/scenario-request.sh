# Install app dialog requested by another program; only the window and its answer
T=$(mktemp -d); window() { : > "$T/v"; printf '%s' "$1" | "$BUILD/leven-confirm" >"$T/v" 2>>"$T/errors" & p=$!; }
is_running() { kill -0 $p; }
ICON=$(dirname "$SCENARIO")/data/org.gimp.GIMP.png
KRITA='{"id":"org.kde.krita","label":"Krita","author":"Krita Foundation","verified":true,"downloadSize":307724472,"takesSpace":733080064,"smi":["files","internet","sound"],"requester":"claude (Konsole)","icon":"'$ICON'"}'
window "$KRITA"; input key_cap enter; sleep 0.3; input key_cap enter; sleep 1.7
over "Enter while typing neither approves nor rejects" bash -c "[ ! -s $T/v ] && kill -0 $p"
kill $p 2>/dev/null; window "$KRITA"; sleep 2.5; screenshot z-window
input click 200 200; sleep 0.5; over "click outside closes nothing" is_running
input key_cap esc; sleep 1; over "Esc rejects" equals "$(cat "$T/v")" ne
window "$KRITA"; sleep 2.5; input key_cap tab; input key_cap enter; sleep 1; over "Tab and Enter on the button installs" equals "$(cat "$T/v")" yes
window '{"id":"org.neco.Podezrele","nazev":"Něco s opravdu dlouhým názvem, který se na jeden řádek vůbec nevejde","autor":"","overeno":false,"stahne":1200000,"zabere":4000000,"smi":["system","internet","zarizeni","tisk"],"zadatel":""}'; sleep 2.5; screenshot z-neovereny
input key_cap esc; sleep 0.8
window '{"id":"org.kde.krita","removeButton":true,"label":"Krita","author":"Krita Foundation","takesSpace":733080064,"requester":"claude (Konsole)","icon":"'$ICON'"}'; sleep 2.5; screenshot z-removeButton
input key_cap esc; sleep 0.8; cat "$T/errors" | grep -vE "libEGL|MESA|portal" | head
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign|Cannot|unavailable' $T/errors"
