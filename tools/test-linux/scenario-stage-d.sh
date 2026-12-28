# Stage D: window behavior (focus, titlebar, Alt+Tab) and separate formats / 12h clock / first day of week
leven-settings windows >"$HOME/record/$NAME-win.log" 2>&1 & SPID=$!; sleep 3.5; read -r NX NY W H < <(window)
n click 600 675; sleep 1; screenshot sd-win-more
# Toggle Super+drag off (5th row in Focus and clicks)
n click 1117 424; sleep 0.8; screenshot sd-win-changed
over "Super+drag off writes kwinrc" grep -q "CommandAll1=Nothing" "$XDG_CONFIG_HOME/kwinrc"
kill $SPID 2>/dev/null || true; sleep 0.5

leven-settings language >"$HOME/record/$NAME-lang.log" 2>&1 & SPID=$!; sleep 3.5; read -r NX NY W H < <(window); screenshot sd-lang
input wheelTurn $((NX+W/2)) $((NY+H/2)) 35; sleep 0.8
input click $((NX+W/2+100)) $((NY+H-60)); sleep 1; screenshot sd-lang-more
input wheelTurn $((NX+W/2)) $((NY+H/2)) 35; sleep 0.8; screenshot sd-lang-formats
kill $SPID 2>/dev/null || true; sleep 0.5

over "no errors in windows log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-win.log"
over "no errors in language log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-lang.log"
