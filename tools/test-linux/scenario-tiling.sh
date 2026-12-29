# Layout menu in foreign title bars; menu opens it, cast x y clicks in it
menu() { read -r X Y S _ < <(window); input toRight $((X+S-56)) $((Y+21)); sleep 0.9; }
cast() { input click $((X+S-288+$1)) $((Y+44+$2)); sleep 1.2; }
# Second window after the first, or the slower Dolphin would end up on top
je() { for _ in $(seq 40); do [ -n "$(window "$1")" ] && break; sleep 0.25; done; sleep 1; }
launch dolphin; je dolphin; launch kolourpaint; je kolourpaint
# The other window is offered for the free part; pick it there, then go back to the first one
activate() { detect "(()=>{const w=workspace.stackingOrder.find(w=>w.normalWindow&&String(w.resourceClass).includes('$1'));w.minimized=false;workspace.activeWindow=w})()" >/dev/null; sleep 0.5; }
offered() { [ "$(detect 'String(workspace.activeWindow.minimizable)')" = false ]; }
pick() { input click $1 $2; sleep 1.2; activate kolourpaint; }
VERSIONS_BEFORE=$(window); menu; input key_cap esc; sleep 0.8
over "right click does not move the window" equals "$(window)" "$VERSIONS_BEFORE"
for m in 3 0; do read -r X Y S _ < <(window); input click $((X+S-56)) $((Y+21)); sleep 1.2
  over "left click maximizes and restores ($m)" equals "$(detect 'String(workspace.activeWindow.maximizeMode)')" $m; done
over "window is back where it was" equals "$(window)" "$VERSIONS_BEFORE"
menu; screenshot r-menu; cast 162 37
screenshot r-poloviny
over "right half" equals "$(window kolourpaint)" "964 8 948 1004"
over "the other window is offered" offered
pick 482 510
over "second window fills the left half" equals "$(window dolphin)" "8 8 948 1004"
menu; cast 218 37; pick 1582 510; echo "65/35: $(window kolourpaint) | $(window dolphin)"
over "wide left part" equals "$(window kolourpaint)" "8 8 1236 1004"
over "second window into the narrow one" equals "$(window dolphin)" "1252 8 660 1004"
screenshot r-65
input stroke 1246 500 1046 500; sleep 0.8; echo "after dragging the divider: $(window kolourpaint) | $(window dolphin)"
menu; cast 51 99; pick 324 510; echo "thirds: $(window kolourpaint) | $(window dolphin)"
over "middle third" equals "$(window kolourpaint)" "644 8 632 1004"
menu; cast 162 111; pick 482 510; echo "quarter: $(window kolourpaint) | $(window dolphin)"
over "bottom right quarter" equals "$(window kolourpaint)" "964 514 948 498"
menu; cast 100 175
over "floating window is restored" [ "$(window kolourpaint | cut -d' ' -f3)" != 948 ]
input key_cap superz; sleep 0.9; read -r X Y S _ < <(window kolourpaint); screenshot r-superz; cast 50 37
over "Super+Z and full screen" equals "$(window kolourpaint)" "8 8 1904 1004"
menu; cast 100 141
over "hide to panel" [ "$(detect 'workspace.stackingOrder.find(w=>w.resourceClass=="org.kde.kolourpaint").minimized')" = true ]
# Keyboard and edge snapping offer it too; Escape leaves everything as it was
activate kolourpaint
hotkey "Window Quick Tile Left"; over "offered after a keyboard snap" offered; screenshot r-offer
BEFORE=$(window dolphin); input key_cap esc; sleep 0.8
over "Escape closes the offer" [ "$(detect 'String(workspace.activeWindow.minimizable)')" = true ]
over "and moves nothing" equals "$(window dolphin)" "$BEFORE"
hotkey "Window Quick Tile Right"; input click 482 510; sleep 1.2
over "the picked window fills the other half" equals "$(window dolphin)" "8 8 948 1004"
detect 'workspace.stackingOrder.filter(w=>w.normalWindow).forEach(w=>w.tile=null)' >/dev/null; sleep 1
activate kolourpaint; read -r X Y S _ < <(window); input stroke $((X+S/3)) $((Y+20)) 1 500; sleep 1.5; screenshot r-offer-edge
over "offered after dragging to the edge" offered
input click 1900 1000; sleep 0.8
over "a click outside closes the offer" [ "$(detect 'String(workspace.activeWindow.minimizable)')" = true ]
detect 'workspace.stackingOrder.filter(w=>w.normalWindow).forEach(w=>w.tile=null)' >/dev/null; sleep 1
apply snapAssist false; activate kolourpaint; hotkey "Window Quick Tile Left"
over "nothing is offered when switched off" [ "$(detect 'String(workspace.activeWindow.minimizable)')" = true ]
