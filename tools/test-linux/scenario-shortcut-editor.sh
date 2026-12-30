# Own shortcut editor: lists the real keys, changes one and adds one that starts a program
leven-settings language >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY W H < <(window)
down() { input wheelTurn $((NX+W/2)) $((NY+H/2)) 30; sleep 1; }
down; input click $((NX+W/2+100)) $((NY+H-60)); sleep 1.2; down
n click 735 622; sleep 1.2; screenshot sc-list
down; screenshot sc-end
sed -n "/^\[$ID/,/^$/p" "$XDG_CONFIG_HOME/kglobalshortcutsrc" | head -30
up() { input wheelTurn $((NX+W/2)) $((NY+H/2)) -30; sleep 1; }
up; n click 1097 354; sleep 0.8; screenshot sc-edit
input key ctrla; input writeOut "ctrl+s"; sleep 0.6; input key enter; sleep 1; screenshot sc-changed
over "the new combination is saved" grep -qi "^files=Ctrl+S" "$XDG_CONFIG_HOME/kglobalshortcutsrc"
input key ctrls; sleep 2.5; screenshot sc-pressed
over "pressing it opens Files" test -n "$(window files)"
closeHere -x leven-files; sleep 0.8
down; screenshot sc-bottom; n click ${ADDX:-1068} ${ADDY:-694}; sleep 0.8; screenshot sc-add
rm -f /tmp/scq; input writeOut test; input key enter; input writeOut "touch /tmp/scq"; input key enter; input writeOut "ctrl+q"; sleep 0.6; screenshot sc-filled; input key enter; sleep 1.2; down; screenshot sc-added
input key ctrlq; sleep 1.5
over "the own shortcut runs its command" test -e /tmp/scq
grep -A4 leven-custom "$XDG_CONFIG_HOME/kglobalshortcutsrc"; rm -f /tmp/scq
down; screenshot sc-before-restore; n click 440 ${RESTOREY:-754}; sleep 2; down; screenshot sc-restored
over "restore brings back the Files combination" grep -qi "^files=Meta+E" "$XDG_CONFIG_HOME/kglobalshortcutsrc"
over "restore removes the own shortcut" bash -c "! ls $XDG_DATA_HOME/applications/leven-custom-* 2>/dev/null"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-settings.log"
