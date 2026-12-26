# Files: strip of the three newest images above the list, own temporary folder
D=$(mktemp -d /tmp/pas-XXXXXX); A="$D/Dovolená"; mkdir -p "$A/Mapy"; T="$(dirname "$SCENARIO")/../../design/wallpapers"
i=1; for t in stone mint blue raspberry; do cp "$T/$t.jpg" "$A/$t.jpg"; touch -d "2026-12-2$i 10:00" "$A/$t.jpg"; i=$((i+1)); done
for n in "Letenky.txt" "Seznam věcí.txt" "Ubytování.txt"; do echo x > "$A/$n"; done
"$BUILD/leven-files" "$A" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r X Y W V < <(window); echo "window $X $Y $W $V"
s() { input "$1" $((X+$2)) $((Y+$3)); sleep 0.8; }
screenshot sp-list
s click 400 200; screenshot sp-chosenCount
input key_cap f2; sleep 0.4; input writeOut nova; input key_cap enter; sleep 1; screenshot sp-onRenamed
over "click in the strip selects the same file" ls "$A"/nova* >/dev/null
s toRight 800 200; screenshot sp-menu; input key_cap esc; sleep 0.4
s doubleClick 400 200; sleep 2; screenshot sp-opened
over "double click opens image" [ "$(detect 'workspace.stackingOrder.filter(w=>w.normalWindow).length')" -ge 2 ]
closeHere leven-photos 2>/dev/null; rm "$A"/mint.jpg "$A"/blue.jpg; sleep 1.5; screenshot sp-low
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop' $HOME/record/$NAME-settings.log"
rm -rf "$D"
