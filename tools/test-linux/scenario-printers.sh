# Printers against fake CUPS commands, the test Linux has none
export CUPS_FAKE=$(mktemp -d); mkdir "$CUPS_FAKE/bin"
for j in lpstat lpoptions lp cancel; do cp "$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet/cups" "$CUPS_FAKE/bin/$j"; chmod +x "$CUPS_FAKE/bin/$j"; done
export PATH="$CUPS_FAKE/bin:$PATH"; S=$CUPS_FAKE
printf '%-23s %-13s %8.0f   %s\n' HP_LaserJet_Pro_M15w-12 "$(id -un)" 348160 "Thu Dec 24 05:00:00 2026" Office-9 somebody-differs 1024 "Thu Dec 24 05:00:00 2026" > "$S/queue"
openSettings; leven-settings printers; sleep 2.5; echo "window: $NX $NY"; screenshot ti-notRunning
touch "$S/is_running"; sleep 6.5; screenshot ti-list
n click 1091 496; sleep 0.8
over "Cancel print cancels own document" bash -c "! grep -q 'M15w-12' $S/queue"
over "foreign document stays" grep -q somebody-differs "$S/queue"
n click 1079 140; sleep 0.5; screenshot ti-selection; n click 440 415; sleep 0.8
over "printer only found on network can be selected" equals "$(cat "$S/defaults")" Canon_TS3300
n click 1067 258; sleep 2.5; screenshot ti-chosenCount
over "test page goes to the right printer" grep -qE '^lp -d HP_LaserJet_Pro_M15w ' "$S/record"
over "test page is a real PDF" test -s "$S/printed.pdf"
over "no temporary file left after test page" bash -c "! ls /tmp/test-page-*.pdf"
cp "$S/printed.pdf" "$FOLDER/ti-page.pdf"
n click 100 187; sleep 1; K=$(wc -l < "$S/record"); sleep 6
over "with the page closed nobody queries printers" equals "$(wc -l < "$S/record")" "$K"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign' $HOME/record/$NAME-settings.log"
