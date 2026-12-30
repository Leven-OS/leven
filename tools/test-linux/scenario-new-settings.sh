# Settings ported from Antigravity: every page opens without errors and the new rows show
open() { leven-settings "$1" >"$HOME/record/$NAME-settings-$2.log" 2>&1 & SPID=$!; sleep 3.5; read -r NX NY W H < <(window); screenshot "ns-$2"; }
shut() { kill $SPID 2>/dev/null; sleep 0.6; }
down() { input wheelTurn $((NX+W/2)) $((NY+H/2)) 30; sleep 1; screenshot "ns-$1-end"; }
for p in language/editShortcuts:shortcuts language:language computer:computer ports:ports screen:screen account:account mouse:mouse power:power printers:printers accessibility:accessibility notification:notifications; do
  open "${p%%:*}" "${p##*:}"; down "${p##*:}"; shut
done
over "no errors in logs" bash -c "! grep -hE 'TypeError|ReferenceError|is not a|Unable to assign|is not defined|QDBus' $HOME/record/$NAME-settings-*.log"
grep -hE 'TypeError|ReferenceError|is not a|Unable to assign|is not defined|QDBus|qml:' "$HOME/record/$NAME"-settings-*.log | sort | uniq -c | head -20
grep -c . "$XDG_CONFIG_HOME/kglobalshortcutsrc"; grep -A40 "^\[$ID.shell" "$XDG_CONFIG_HOME/kglobalshortcutsrc" | head -20
# The editor itself, opened the way a person gets there
leven-settings language >"$HOME/record/$NAME-settings-editor.log" 2>&1 & SPID=$!; sleep 3.5; read -r NX NY W H < <(window)
input wheelTurn $((NX+W/2)) $((NY+H/2)) 30; sleep 1; input click $((NX+W/2+100)) $((NY+H-60)); sleep 1.2; screenshot ns-more
input wheelTurn $((NX+W/2)) $((NY+H/2)) 30; sleep 1; screenshot ns-more-end
