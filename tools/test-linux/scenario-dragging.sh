# Window drag: layout bar on top, edge snapping, frame buttons
toolRow() { [ "$(detect "workspace.stackingOrder.some(w=>w.layer>=0&&String(w.resourceName||w.resourceClass).includes('toolRow'))")" = true ]; }
launch dolphin; sleep 2.5; launch kolourpaint; sleep 2.5
read -r X Y S _ < <(window)
# Holds the window over the left part of the second layout, screenshots, releases
input dragHold $((X+200)) $((Y+21)) 760 40 & sleep 2.2; screenshot t-toolRow
wait $!; sleep 1.2
# The other window is offered for the free half
screenshot t-offer; input click 1440 545; sleep 1.2; echo "after release: $(window kolourpaint) | $(window dolphin)"
over "dropping on the bar places window left" equals "$(window kolourpaint)" "8 8 948 1004"
over "second window fills the right half" equals "$(window dolphin)" "964 8 948 1004"
screenshot t-placed
input stroke 400 29 700 400; sleep 1; read -r X Y S _ < <(window); echo "floating: $(window)"
input dragHold $((X+200)) $((Y+21)) 900 300 & sleep 2.2; screenshot t-peeking; wait $!; sleep 0.8
read -r X Y S _ < <(window)
input stroke $((X+200)) $((Y+21)) 1919 500; sleep 1.2; input key_cap esc; sleep 0.8; echo "to edge: $(window)"
over "dragging to edge snaps to half" equals "$(window)" "964 8 948 1004"
read -r X Y S _ < <(window); input click $((X+S-56)) $((Y+21)); sleep 1
over "Maximize button" equals "$(window)" "8 8 1904 1004"
screenshot t-maximized
input click $((8+1904-88)) 29; sleep 1
over "Minimize button" [ "$(detect 'workspace.stackingOrder.find(w=>w.resourceClass=="org.kde.kolourpaint").minimized')" = true ]
apply tilingBar false; sleep 0.8; read -r X Y S _ < <(window dolphin); input click $((X+300)) $((Y+21)); sleep 0.4
input dragHold $((X+200)) $((Y+21)) 760 40 & sleep 2.2; screenshot t-turnedOff; wait $!; sleep 0.8
