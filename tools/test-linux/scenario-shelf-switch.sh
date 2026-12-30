# Shelf on switching to another window: stays by default, can close, a drag into it never closes it
sh() { "$Q" "$ID.Shell" /Shell "$ID.Shell.$1" "${@:2}"; }
kept() { grep -c '"address"' "${XDG_DATA_HOME:-$HOME/.local/share}/$ID/stash.json" 2>/dev/null || echo 0; }
closed() { [ -z "$(sh opened)" ]; }
D=$(mktemp -d); echo one > "$D/first.txt"
dolphin "$D" >/dev/null 2>&1 & sleep 3.5; read -r X Y S V < <(window)
F="$((X+240)) $((Y+130))"; ELSEWHERE="$((X+420)) $((Y+330))"
sh toggleSidebar 2; sleep 1; input click $ELSEWHERE; sleep 1.5
over "by default the Shelf stays open after switching windows" equals "$(sh opened)" sidebar
sh toggleSidebar 2; sleep 0.6; apply shelfStays false; sleep 0.6
sh toggleSidebar 2; sleep 1; screenshot sw-open; input click $ELSEWHERE; sleep 1.8
over "switched off, switching windows closes it" closed
sh toggleSidebar 2; sleep 1; input dragHold $F 1750 400; sleep 1; screenshot sw-dropped
over "a file dragged in from another window is kept" equals "$(kept)" 1
over "and the Shelf did not close under the drag" equals "$(sh opened)" sidebar
input click $ELSEWHERE; sleep 0.3; sh toggleSidebar 2; sleep 0.3; [ "$(sh opened)" = sidebar ] || sh toggleSidebar 2; sleep 1
input click $ELSEWHERE; sleep 1.8
over "after the drop it closes on the next switch" closed
apply shelfStays true
