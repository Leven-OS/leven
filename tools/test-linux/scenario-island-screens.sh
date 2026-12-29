# Island in light theme and on two screens; run with SCREEN_COUNT=2
. "$(dirname "$SCENARIO")/island.inc"
apply dark false; leven-editor >/dev/null 2>&1 & sleep 3
kde() { detect 'workspace.stackingOrder.filter(w=>!w.minimizable&&w.frameGeometry.width===368&&w.frameGeometry.height===200).map(w=>w.output.name).join()'; }
activeOutput() { detect 'workspace.activeWindow.output.name'; }
send Pošta mail-message "Petra Malá" "Dorazíte zítra? Vezměte prosím i ty fotky, co jsme minule prohlíželi u babičky"; screenshot o-light
over "is where the window is" equals "$(kde)" "$(activeOutput)"
send Kalendář office-calendar "Zubař" "Za hodinu"
detect '(()=>{const w=workspace.activeWindow,o=workspace.screens.find(s=>s!==w.output);workspace.sendClientToScreen(w,o)})()' >/dev/null; sleep 1.5; screenshot o-secondOne
over "follows the window to the second one" equals "$(kde)" "$(activeOutput)"
over "still only one" equals "$(islandWindows)" 1
islandErrors
