# Panel as a dock and auto-hide
apply panelDock true; sleep 1; screenshot d-dock
input key_cap meta; sleep 1; screenshot d-dock-menu; input key_cap esc; sleep 0.6
invoke toggleQuickSettings; sleep 1; screenshot d-dock-quick; invoke toggleQuickSettings; sleep 0.6
launch dolphin; sleep 3
apply panelAutohide true; sleep 0.5; input relocate 900 400; sleep 1.5; hotkey "Window Maximize"; sleep 0.6; echo "maximized: $(window)"
over "while hiding, the window reaches the bottom" equals "$(window)" "8 8 1904 1064"
screenshot d-concealed
input relocate 960 1079; sleep 1.2; screenshot d-slidOut; sleep 0.5; screenshot d-slidOut2; echo "panel windows: $(detect 'workspace.stackingOrder.filter(w=>w.dock||w.specialWindow).map(w=>w.resourceName+" "+w.frameGeometry+" "+w.layer).join(" | ")')"
input relocate 900 400; sleep 1.8; screenshot d-zase
apply panelAutohide false; sleep 1; echo "visible again: $(window)"
over "a maximized window makes way after panel hiding is turned off and the gaps stay" equals "$(window)" "8 8 1904 1004"
apply panelAutohide true; sleep 1
over "and stretches again after it is turned on" equals "$(window)" "8 8 1904 1064"
