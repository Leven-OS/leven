# Common context menu by keyboard only: arrows, Enter, Esc, focus returns
F=$(mktemp --suffix=.txt); printf 'single two' > "$F"
leven-editor "$F" >>"$HOME/record/$NAME-editor.log" 2>&1 & sleep 3; read -r X Y S V < <(window)
input click $((X+S/2)) $((Y+V/2)); input toRight $((X+S/2)) $((Y+V/2)); sleep 0.6; screenshot na-expanded
input key_cap esc; sleep 0.4; input writeOut x; sleep 0.4; input key_cap ctrls; sleep 0.8
over "Esc closes and typing continues" equals "$(cat "$F")" "single twox"
input toRight $((X+S/2)) $((Y+V/2)); sleep 0.5; input key_cap up; input key_cap up; sleep 0.3; screenshot na-sipky; input key_cap enter; sleep 0.4
input writeOut y; sleep 0.4; input key_cap ctrls; sleep 0.8; screenshot na-then
over "arrows and Enter select all, typing overwrites it" equals "$(cat "$F")" "y"
input key_cap ctrlq; sleep 0.8
over "no errors in log" bash -c "! grep -hqE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-*.log"
