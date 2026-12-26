# Fullscreen film or game: notifications stay silent and are listed afterwards
. "$(dirname "$SCENARIO")/island.inc"
leven-editor >/dev/null 2>&1 & sleep 3
detect 'workspace.activeWindow.fullScreen=true' >/dev/null; sleep 1.2
send Pošta mail-message "Petra Malá" "Dorazíte zítra?"; send Kalendář office-calendar "Zubař" "Za hodinu"; posli Pošta mail-message "Petr Novák" "Photos"
over "nothing shows over a film" equals "$(islandWindows)" 0
sleep 13; detect 'workspace.activeWindow.fullScreen=false' >/dev/null; sleep 1.5
over "they do not all pop up after the film" equals "$(islandWindows)" 0
input click 1862 1046; sleep 1.5; screenshot f-list
islandErrors
