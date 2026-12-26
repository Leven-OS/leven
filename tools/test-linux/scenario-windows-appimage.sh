# Windows program (.exe) from double-click to removal in the Store
. "$(dirname "$SCENARIO")/windows-trial.inc"
poklepej $S/npp*.exe; screenshot ww-replacement; secondField 304; sleep 0.8; screenshot ww-question
a=$(date +%s); main; sleep 3; screenshot ww-isInstalling
over "Notepad++ installs" cekejNa 150 eval '[ -n "$(menu notepad)" ]'; echo "   $(( $(date +%s)-a )) s"; cekejNa 5 false; screenshot ww-done
main; over "and opens" cekejNa 40 maOkno notepad; sleep 4; screenshot ww-npp; I=$(idFrom notepad)
over "download window closed" bash -c "! pgrep -s 0 -x leven-downloads"
over "Documents lead to a visible folder" bash -c "[ \"\$(readlink $W/$I/room/prefix/drive_c/users/$USER/Documents)\" = '$DOCK/Notepad++' ]"
echo "   name: $(sed -n 's/^Name=//p' "$(menu notepad)"), icon $(stat -c %s "$W/$I/icon-0.png") B, paměť $(ps -eo rss=,args= | grep -iE 'org.winehq|\.exe|wineserver' | grep -v grep | awk '{s+=$1} END {print int(s/1024)}') MB"
P=$(inSandbox 'notepad\+\+\.exe' | tail -1); over "sees only its own folders" bash -c "! ls /proc/$P/root$HOME | grep -vE '^(\.cache|\.var)$'; [ -d '/proc/$P/root$DOCK/Notepad++' ] && [ ! -e '/proc/$P/root$AREA' ]"
zNabidky notepad; sleep 4; inSandbox wineserver | xargs -r ps -o pid=,ppid=,comm=,args= -p | cut -c1-160; servers=$(inSandbox wineserver | xargs -r ps -o args= -p | grep -c '^[^ ]*wineserver *$'); over "second launch goes to the same sandbox" [ "$servers" = 1 ]
leven-store >>"$L" 2>&1 & sleep 5; read -r X Y A V < <(window); input click $((X+100)) $((Y+438)); sleep 1.5; screenshot ww-mine
O() { input click $((X+1065)) $((Y+257)); sleep 1; screenshot "$1"; input key_cap tab; input key_cap enter; sleep 1.5; }
input click $((X+1065)) $((Y+257)); sleep 1; screenshot ww-is_running; input key_cap enter; sleep 0.6; over "running program is not removed" test -d "$W/$I"
kill $(inSandbox 'notepad\+\+\.exe'); over "sandbox ends after closing" cekejNa 20 bezServeru; sleep 1
O ww-removeButton; over "Remove deletes program, menu entry and empty folder" cekejNa 20 bash -c "[ ! -e '$W/$I' ] && [ ! -e '$DOCK/Notepad++' ] && ! ls '$N'/windows-notepad*"; screenshot ww-removed
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|is not a function|Cannot assign' $L"
