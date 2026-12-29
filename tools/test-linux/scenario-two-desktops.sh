# Desktop on two screens, main display, Shelf drops; run with SCREEN_COUNT=2 and two equal screens
read -r W H < <(detect 'workspace.screens[0].geometry.width+" "+workspace.screens[0].geometry.height')
second() { echo $((W+$1)); }
saved_area() { python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); exec("print("+sys.argv[2]+")")' "$XDG_STATE_HOME/$ID/area.json" "$1" 2>/dev/null; }
on() { saved_area "(d['icons'].get('$1',[0,0])+['main'])[2]"; }
column() { saved_area "d['icons']['$1'][0]"; }
shelf() { grep -q "$1" "$XDG_DATA_HOME/$ID/stash.json" 2>/dev/null; }
# Icon centres of the first column, counted from the top left of a screen
x0=64; row() { echo $((66+108*$1)); }

printf 'text' > "$AREA/letter.txt"; printf 'two' > "$AREA/second.txt"; mkdir "$AREA/Folder"; sleep 2.5

input toRight $(second 600) 300; sleep 1; screenshot td-menu-second
input click $(second 640) 322; sleep 1.5; input key_cap enter; sleep 1.5
over "New folder from the second desktop" test -d "$AREA/Nová složka"
over "the new folder stands on the second screen" equals "$(on 'Nová složka')" Virtual-1

# First column: Folder, letter.txt, second.txt
input stroke $x0 $(row 1) $(second 500) 500; sleep 1.2; screenshot td-moved-over
over "an icon dragged to the second screen stays there" equals "$(on letter.txt)" Virtual-1
over "and it lands under the pointer" equals "$(column letter.txt)" 4
over "the file is still on the desktop" test -f "$AREA/letter.txt"

input stroke $(second 300) 200 $(second 700) 700; sleep 0.8; screenshot td-selection
input key_cap delete; sleep 1.5
over "a rectangle on the second screen selects, Delete moves to trash" test ! -f "$AREA/letter.txt"

# The early screenshot must already show the icon at its new place
input stroke $x0 $(row 2) 900 500; sleep 0.05; screenshot td-landed-early; sleep 1
over "an icon moves on the first screen" equals "$(column second.txt)" 8

input toRight $(second 1000) 300; sleep 1
for _ in 1 2 3 4; do input key_cap down; done; input key_cap enter; sleep 1.5; screenshot td-widget
over "a widget added on the second screen stays there" equals "$(saved_area "d['widgets'][0].get('screen')")" Virtual-1

input stroke $x0 $(row 0) $((W-180)) $((H-32)); sleep 1.5
over "a desktop folder dropped on the Shelf icon is kept" shelf /Folder
input key_cap esc; sleep 0.8

printf 'drop' > "$AREA/drop.txt"; sleep 1.5
invoke toggleSidebar 2; sleep 1
input stroke $x0 $(row 1) $((W-220)) 180; sleep 1.5; screenshot td-shelf-open
over "the open Shelf takes a file from the desktop" shelf drop.txt
over "and stays open" equals "$(invoke opened)" sidebar
# The newest item is the first tile
rm "$AREA/drop.txt"; printf 'away' > "$HOME/.cache/zkousky/$NAME-away.txt"
input click $((W/3)) $((H/2)); sleep 0.8
over "a click on the empty desktop closes it" equals "$(invoke opened)" ""
python3 - "$XDG_DATA_HOME/$ID/stash.json" "$HOME/.cache/zkousky/$NAME-away.txt" <<'P'
import json,sys,datetime
p,f=sys.argv[1:]; d=json.load(open(p)); d["things"]=[{"address":"file://"+f,"pinned":False,"time":datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")}]
json.dump(d,open(p,"w"))
P
again; invoke toggleSidebar 2; sleep 1
input stroke $((W-320)) 350 $((W/3)) $((H-200)); sleep 2; screenshot td-shelf-out
over "a Shelf item drags out to the desktop" test -f "$AREA/$NAME-away.txt"
invoke closeUp; rm -f "$HOME/.cache/zkousky/$NAME-away.txt"; sleep 0.8

# Turning the second display off brings its icons to the first one
leven-settings screen >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 4; read -r X Y _ _ < <(window)
input click $((X+861)) $((Y+322)); sleep 1; input click $((X+1116)) $((Y+608)); sleep 2; input key_cap tab; input key_cap enter; sleep 2
closeHere -f leven-settings; sleep 1; screenshot td-second-off
over "the second display is off" equals "$(detect 'workspace.screens.length')" 1
input stroke $x0 $(row 1) $((W-180)) $((H-32)); sleep 1.5
over "icons of a display that is off show on the first one" shelf "/Nov"
input key_cap esc; input click $((W/3)) $((H/2)); sleep 0.8
leven-settings screen >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 4; read -r X Y _ _ < <(window)
# The switched off display stands apart in the arrangement and has its own switch
input click $((X+868)) $((Y+262)); sleep 1; input click $((X+1117)) $((Y+549)); sleep 2; input key_cap tab; input key_cap enter; sleep 2
closeHere -f leven-settings; sleep 1; screenshot td-second-back
over "both displays are on again" equals "$(detect 'workspace.screens.length')" 2
over "and the icon is remembered for the second one" equals "$(on 'Nová složka')" Virtual-1

# Main display in Settings: icons without a screen of their own follow it
leven-settings screen >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 4; read -r X Y _ _ < <(window)
input click $((X+861)) $((Y+322)); sleep 1; input click $((X+1115)) $((Y+669)); sleep 2; screenshot td-main-switched
over "the second display became the main one" equals "$(detect 'workspace.screenOrder[0].name')" Virtual-1
closeHere -f leven-settings; sleep 1; screenshot td-main-icons
input stroke $(second $x0) $(row 0) $((W-180)) $((H-32)); sleep 1.5
over "the desktop icons moved to the new main display" shelf /Folder

over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-shell.log"
