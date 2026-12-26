# Windows replacements: reach by search, find without diacritics, open ours
RECORD=$HOME/record
leven-settings app/"Programy z Windows" >>"$RECORD/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY _ < <(window); screenshot na-overview
n click 700 128; input writeOut poznamkovy; sleep 0.8; screenshot na-searching
n click 1098 235; sleep 3; screenshot na-editor
over "the Open button launches Text Editor" bash -c "[[ '$(detect 'String(workspace.activeWindow.resourceClass)')' == *editor* ]]"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|FINAL|is not a type' $RECORD/$NAME-settings.log"
