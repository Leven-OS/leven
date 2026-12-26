# Window and desktop overview (Super+Tab)
ef() { [ "$("$Q" org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded "$1")" = "$2" ]; }
is_running() { [ "$("$Q" org.kde.KWin /Effects org.kde.kwin.Effects.activeEffects | grep -c "$ID.overview")" = "${1:-1}" ]; }
is_active() { detect "workspace.activeWindow.resourceClass"; }
over "our overview is running" ef "$ID.overview" true
over "KWin overview is off" ef overview false
launch kate; sleep 1.5; launch konsole; sleep 1.5; launch dolphin; sleep 1.5; launch leven-calculator; sleep 2.5
pred=$(is_active); input key_cap supertab; sleep 1.2; screenshot pr-windows
over "Super+Tab opens it" is_running
input key_cap esc; sleep 0.8; over "Esc closes" is_running 0
over "Esc keeps the active window" equals "$(is_active)" "$pred"
input key_cap supertab; sleep 1; input key_cap toLeft; sleep 0.3; screenshot pr-selection; input key_cap enter; sleep 1
po=$(is_active); over "arrow and Enter switch to another window ($pred → $po)" [ -n "$po" -a "$po" != "$pred" ]
input key_cap supertab; sleep 1; input click 960 44; sleep 1; screenshot pr-areas
over "Add desktop adds a second one" equals "$(detect 'workspace.desktops.length')" 2
onDesktopArea() { detect "workspace.stackingOrder.filter(w=>w.normalWindow&&String(w.resourceClass).includes('$1')).map(w=>w.desktops.map(d=>workspace.desktops.indexOf(d)+1).join()).join()"; }
input stroke 1206 840 1006 90; sleep 1; screenshot pr-draggedOver
over "window dragged to second desktop is there" equals "$(onDesktopArea calculator)" 2
input click 1006 90; sleep 1; screenshot pr-secondOne
over "click on a desktop switches to it" equals "$(detect 'workspace.desktops.indexOf(workspace.currentDesktop)+1')" 2
over "overview stays open" is_running
input key_cap delete; sleep 1.5; over "Delete closes the selected window" equals "$(onDesktopArea calculator)" ""
input key_cap esc; sleep 0.8; screenshot pr-panel
ted() { detect 'workspace.desktops.indexOf(workspace.currentDesktop)+1'; }
input click ${FIRST:-1689} 1046; sleep 0.8; over "switcher in panel switches to first desktop" equals "$(ted)" 1
input key_cap supertab; sleep 1
input relocate 1000 90; sleep 0.4; input click 1113 172; sleep 1
over "desktop can be removed" equals "$(detect 'workspace.desktops.length')" 1
input key_cap esc; sleep 0.8; screenshot pr-panel1; apply dark false; sleep 1.5; input key_cap supertab; sleep 1.2; screenshot pr-light; input click 30 600; sleep 0.8
over "click outside closes" is_running 0
over "no errors in log" bash -c "! grep -a 'overview/contents' $HOME/record/$NAME-kwin.log | grep -qE 'TypeError|ReferenceError|Cannot|Unable'"
