# Desktop icons; a cell is 104×108, the first starts at 12, 12
mkdir "$AREA/Household"; echo a > "$AREA/Smlouva o pronájmu.txt"; ffmpeg -y -nostdin -loglevel error -f lavfi -i gradients=s=800x600:d=1 -frames:v 1 "$AREA/Zimní forest.png"
sleep 1.2; screenshot q-icons
input stroke 64 160 688 376; sleep 0.8
input toRight 688 376; sleep 0.6; screenshot q-menu; input key_cap esc; input click 1000 700; sleep 0.4
over "position of moved icon was saved" grep -q '"Smlouva o pronájmu.txt"' "$XDG_STATE_HOME/$ID/area.json"
input click 688 376; sleep 0.3; input key_cap f2; sleep 0.4; screenshot q-renaming; input writeOut abc; input key_cap enter; sleep 0.8
over "F2 renames" [ -f "$AREA/abc.txt" ]
input stroke 300 20 60 300; sleep 0.4; screenshot q-selection
input click 688 376; sleep 0.3; input key_cap delete; sleep 1.5; screenshot q-erased
over "Delete moves to trash" bash -c '[ ! -e "$AREA/abc.txt" ] && [ -e "$XDG_DATA_HOME/Trash/files/abc.txt" ]'
proxy() { printf '[Desktop Entry]\nType=Application\nName=%s\nExec=touch %s\nIcon=calamares\n' "$1" "$HOME/launched-$1" >"$AREA/$1.desktop"; }
proxy duveryhodny; chmod +x "$AREA/duveryhodny.desktop"; sleep 1.5; proxy foreign; sleep 1.5; screenshot q-proxies
input doubleClick 64 168; sleep 2; over "double click on shortcut starts the program" [ -e "$HOME/launched-duveryhodny" ]
input doubleClick 64 384; sleep 2; screenshot q-foreign; over "shortcut without permission does not start" [ ! -e "$HOME/launched-foreign" ]
input click 1000 700; sleep 0.4
input doubleClick 64 60; sleep 3; over "double click opens folder" bash -c '[ -n "$1" ]' _ "$(detect 'workspace.stackingOrder.filter(w=>w.normalWindow).map(w=>w.caption).join()')"
screenshot q-end
