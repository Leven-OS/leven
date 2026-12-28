# Stage F: night light warmth, wallpaper fit, visual bell, on-screen keyboard, drive action, printers manual add
leven-settings screen >"$HOME/record/$NAME-screen.log" 2>&1 & SPID=$!; sleep 3; read -r NX NY W H < <(window); screenshot sf-screen
kill $SPID 2>/dev/null || true; sleep 0.5
leven-settings computer/more >"$HOME/record/$NAME-comp.log" 2>&1 & SPID=$!; sleep 3; read -r NX NY W H < <(window); screenshot sf-comp-more
kill $SPID 2>/dev/null || true; sleep 0.5
leven-settings accessibility >"$HOME/record/$NAME-acc.log" 2>&1 & SPID=$!; sleep 3; read -r NX NY W H < <(window)
input wheelTurn $((NX+W/2)) $((NY+H/2)) 35; sleep 0.8; screenshot sf-acc
kill $SPID 2>/dev/null || true; sleep 0.5
over "no errors in screen log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-screen.log"
over "no errors in computer log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-comp.log"
over "no errors in accessibility log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-acc.log"
