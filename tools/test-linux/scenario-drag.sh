# Drags on the desktop, to and from Files, the menu and the panel; widgets on the icon grid
# A cell is 104×108, the first starts at 12, 12
cx() { echo $((12 + 104 * $1 + 52)); }; cy() { echo $((12 + 108 * $1 + 40)); }
cellOf() { python3 -c 'import json,sys; print(*json.load(open(sys.argv[1]))["icons"].get(sys.argv[2],["-","-"]))' "$XDG_STATE_HOME/$ID/area.json" "$1"; }
read -r W H < <(detect '[workspace.virtualScreenSize.width, workspace.virtualScreenSize.height].join(" ")')
# MT is the top of the open menu, PY the middle of the panel
MT=$((H > 848 ? H - 840 : 8)); PY=$((H - 35))
# Only programs every build has, so the click spots do not move
apply pinnedMenu "[\"$ID.files\",\"org.kde.kolourpaint\",\"org.kde.ark\",\"org.kde.konsole\",\"$ID.settings\"]"
apply pinnedPanel "[\"$ID.files\"]"
# No personal folders besides Desktop, so the sidebar entries do not move
for d in DOCUMENTS DOWNLOAD MUSIC PICTURES VIDEOS; do echo "XDG_${d}_DIR=\"$HOME/\""; done >>"$XDG_CONFIG_HOME/user-dirs.dirs"
# Files sits right of the first four columns, so the desktop stays free on every screen
place() { detect "(workspace.activeWindow.frameGeometry={x:440,y:20,width:$((W - 460)),height:$((H - 100))}, 1)" >/dev/null; sleep 0.8; read -r X Y S V < <(window); }
bookmarks() { cat "$XDG_CONFIG_HOME/gtk-3.0/bookmarks" 2>/dev/null; }
mkdir "$AREA/Household"; echo a > "$AREA/a.txt"; echo b > "$AREA/b.txt"; sleep 4; screenshot d-start
input stroke $(cx 0) $(cy 1) $(cx 4) $(cy 3); sleep 0.8
over "icon moves to the cell it is dropped on" equals "$(cellOf a.txt)" "4 3"
input stroke $(cx 4) $(cy 3) $(cx 0) $(cy 0); sleep 1.5; screenshot d-into-folder
over "dropping a file on a folder moves it in" [ -f "$AREA/Household/a.txt" -a ! -e "$AREA/a.txt" ]
printf '[Desktop Entry]\nType=Application\nName=Opener\nExec=cp %%f %s\nIcon=calamares\n' "$HOME/record/opened-$$" >"$AREA/opener.desktop"; chmod +x "$AREA/opener.desktop"; sleep 1.5
screenshot d-before-program
# b stayed at line 2, the shortcut took the freed line 1
input stroke $(cx 0) $(cy 2) $(cx 0) $(cy 1); sleep 2
over "dropping a file on a program opens it there" [ -f "$HOME/record/opened-$$" ]
screenshot d-program
# Files: a window on the right half, drag out to the desktop and back
mkdir "$XDG_DATA_HOME/Source"; echo c > "$XDG_DATA_HOME/Source/from-files.txt"
leven-files "$XDG_DATA_HOME/Source" >>"$HOME/record/$NAME-files.log" 2>&1 & sleep 3; place; echo "files: $X $Y $S $V"
screenshot d-files
# Rows are 42 high, the first at Y+150
input stroke $((X+270)) $((Y+150)) $(cx 2) $(cy 4); sleep 2; screenshot d-from-files
over "a file dragged from Files lands on the cell, moved on the same disk" [ -f "$AREA/from-files.txt" -a ! -e "$XDG_DATA_HOME/Source/from-files.txt" ]
over "and keeps the place it was dropped on" equals "$(cellOf from-files.txt)" "2 4"
input stroke $(cx 2) $(cy 4) $((X+600)) $((Y+450)); sleep 2; screenshot d-to-files
over "a desktop icon dragged into Files moves to that folder" [ -f "$XDG_DATA_HOME/Source/from-files.txt" -a ! -e "$AREA/from-files.txt" ]
# Home and Desktop entries, then the pinned one
input stroke $(cx 0) $(cy 0) $((X+100)) $((Y+V-60)); sleep 2; screenshot d-sidebar-pin
over "a folder dragged onto the sidebar is pinned" grep -q "/Area/Household" <(bookmarks)
over "and stays where it was" [ -f "$AREA/Household/a.txt" ]
input toRight $((X+100)) $((Y+218)); sleep 0.8; screenshot d-sidebar-menu; input key_cap down; input key_cap enter; sleep 1
over "a pinned folder can be unpinned" bash -c "! grep -q Household '$XDG_CONFIG_HOME/gtk-3.0/bookmarks'"
input stroke $(cx 0) $(cy 2) $((X+100)) $((Y+V-60)); sleep 1
over "a file is not pinned, it stays put" [ -z "$(bookmarks)" -a -f "$AREA/b.txt" ]
pkill -s 0 -x leven-files; sleep 1
# A program from the menu to the desktop and the panel
input key_cap super; sleep 1.2; screenshot d-menu
# order <key> <id> <id>: the first comes before the second in the saved list
order() { python3 -c 'import json,sys; l=json.load(open(sys.argv[1]))[sys.argv[2]]; sys.exit(not l.index(sys.argv[3])<l.index(sys.argv[4]))' "$XDG_CONFIG_HOME/$ID/settings.json" "$@"; }
pinned() { python3 -c 'import json,sys; sys.exit(sys.argv[3] not in json.load(open(sys.argv[1]))[sys.argv[2]])' "$XDG_CONFIG_HOME/$ID/settings.json" "$@"; }
input stroke 185 $((MT+167)) $(cx 8) $(cy 2); sleep 2; screenshot d-shortcut
over "a program dragged from the menu to the desktop makes a shortcut" [ -x "$AREA/org.kde.kolourpaint.desktop" ]
over "at the cell it was dropped on" equals "$(cellOf org.kde.kolourpaint.desktop)" "8 2"
input key_cap esc; input click $((W-300)) $((H-200)); sleep 0.5; input key_cap super; sleep 1.2
input stroke 491 $((MT+167)) 55 $((MT+167)); sleep 1; screenshot d-menu-order
over "pinned programs in the menu can be reordered" order pinnedMenu "$ID.settings" "$ID.files"
input stroke 120 $((MT+368)) 600 $PY; sleep 1.5; screenshot d-panel-pin
over "a program dragged from the menu onto the panel is pinned" pinned pinnedPanel org.kde.ark
input key_cap esc; input click $((W-300)) $((H-200)); sleep 0.8
input stroke $(cx 8) $(cy 2) 600 $PY; sleep 1.5; screenshot d-panel-shortcut
over "a shortcut dragged onto the panel is pinned" pinned pinnedPanel org.kde.kolourpaint
over "the shortcut stays on the desktop" [ -e "$AREA/org.kde.kolourpaint.desktop" ]
# Panel order: the last icon goes before the first
screenshot d-panel-before; input stroke 199 $PY 75 $PY; sleep 1.5; screenshot d-panel-order
# A file held over a minimized program's panel icon brings its window up
leven-files "$XDG_DATA_HOME/Source" >>"$HOME/record/$NAME-files.log" 2>&1 & sleep 3; place
screenshot d-panel-window; input click $((X+S-88)) $((Y+21)); sleep 1
over "panel icons can be reordered" order pinnedPanel org.kde.kolourpaint "$ID.files"
window_() { detect "workspace.stackingOrder.find(w=>w.resourceClass=='$ID.files').$1"; }
screenshot d-minimized; echo "minimized: $(window_ minimized)"
# Files icon is second on the panel, one for the pin and the window
input dragHold $(cx 0) $(cy 2) 149 $PY; sleep 1; screenshot d-raised
over "a file held over a panel icon brings the window up" [ "$(window_ minimized)" = false ]
over "no errors in log" bash -c "! grep -hqE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-*.log"
