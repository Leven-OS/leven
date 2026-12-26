# Stash: drag from a window, list, no-gaps mode
sh() { "$Q" "$ID.Shell" /Shell "$ID.Shell.$1" "${@:2}"; }
D=$(mktemp -d); ffmpeg -y -nostdin -loglevel error -f lavfi -i gradients=s=800x600:d=1 -frames:v 1 "$D/Zimní forest.png"; echo text > "$D/Smlouva o pronájmu.txt"
dolphin "$D" >/dev/null 2>&1 & sleep 3.5; read -r X Y S V < <(window); screenshot b-pred
# Drag a file from a window onto the Stash panel icon
input stroke $((X+240)) $((Y+130)) 1740 1048; sleep 1.5; screenshot b-draggedOver
over "a file dragged onto the icon is in the Shelf" bash -c "grep -q '\"address\"' ${XDG_DATA_HOME:-$HOME/.local/share}/$ID/stash.json"
input stroke $((X+365)) $((Y+130)) 1740 1048; sleep 1
[ "$(sh opened)" = sidebar ] || sh toggleSidebar 2; sleep 0.8; screenshot b-stash
apply spaces false; sleep 0.5; screenshot b-without; apply spaces true
input key_cap esc; sleep 0.5
