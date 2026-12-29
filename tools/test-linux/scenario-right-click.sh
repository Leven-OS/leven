# Right click on the desktop must open its menu in every state; the first item (New folder) proves it
folders() { find "$AREA" -mindepth 1 -maxdepth 1 -type d | wc -l; }
read -r W H < <(detect '[workspace.virtualScreenSize.width, workspace.virtualScreenSize.height].join(" ")')
# Positions are given for 1920×1080 and scaled; WX is the left edge of a widget at the top right
px() { echo $(($1 * W / 1920)); }; py() { echo $(($1 * H / 1080)); }
WX=$((12 + 104 * ((W - 16) / 104 - 3) + 4))
# proves <x> <y>: right click there, then the menu keyboard must create a folder
chosenFirst() { local b=$(folders); input key_cap down; input key_cap enter; sleep 0.8; input key_cap esc; sleep 0.3; [ "$(folders)" -gt "$b" ]; }
opens() { input toRight "$1" "$2"; sleep 0.6; chosenFirst; }
reset() { input key_cap esc; input click $(px 1500) $(py 900); sleep 0.5; }
mkdir -p "$XDG_STATE_HOME/$ID"; printf '{"version":1,"icons":{},"widgets":[{"kind":"calendar","r":24,"y":24,"text":""}]}' > "$XDG_STATE_HOME/$ID/area.json"
again
over "plain right click" opens $(px 700) $(py 400); reset
input toRight $(px 500) $(py 300); sleep 0.6; input toRight $(px 900) $(py 500); sleep 0.6; screenshot r-second
over "right click while the menu is open moves the menu" chosenFirst; reset
launch dolphin; sleep 3; read -r X Y S V < <(window); echo "window: $X $Y $S $V"
input click $((X+S/2)) $((Y+V/2)); sleep 0.4
over "right click after working in a window" opens $(px 100) $(py 700); reset
input click $((X+S/2)) $((Y+V/2)); sleep 0.4; input toRight $(px 100) $(py 700); sleep 0.6; screenshot r-left-before; input click $((X+S/2)) $((Y+V/2)); sleep 0.6; screenshot r-left-open
over "right click after leaving an open menu for a window" opens $(px 100) $(py 800); reset
pkill -s 0 dolphin; sleep 1
input toRight $(px 700) $(py 400); sleep 0.6; input key_cap super; sleep 1; input key_cap esc; sleep 0.8
over "right click after the start menu" opens $(px 800) $(py 600); reset
screenshot r-end
# Menu left open, start menu opened on top of it
input toRight $(px 500) $(py 300); sleep 0.6; input key_cap super; sleep 1; input key_cap esc; sleep 0.8; screenshot r-after-start
over "right click after the start menu closed an open one" opens $(px 800) $(py 600); reset
# Widget day button
input toRight $((WX + 96)) 228; sleep 0.6
screenshot r-day-menu; input key_cap down; input key_cap enter; sleep 1
over "right click on a calendar day offers to remove the widget" grep -q '"widgets": \[\s*\]' <(tr -d '\n' < "$XDG_STATE_HOME/$ID/area.json"); reset
# Widget at the top right: its free space and a day button
input toRight $((WX + 144)) 330; sleep 0.6; screenshot r-widget-day
input key_cap esc; input click $(px 1500) $(py 900); sleep 0.4
over "no errors in log" bash -c "! grep -hqE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-*.log"
