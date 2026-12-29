# Desktop widgets: saved ones show, sit on the icon grid, drag like icons; a note saves
# A cell is 104×108, the first starts at 12, 12
cx() { echo $((12 + 104 * $1 + 52)); }; cy() { echo $((12 + 108 * $1 + 40)); }
saved_() { python3 -c 'import json,sys; w=json.load(open(sys.argv[1]))["widgets"]; print(*[w[int(sys.argv[2])][k] for k in ("right","line")]) if int(sys.argv[2])<len(w) else print("-")' "$XDG_STATE_HOME/$ID/area.json" $1; }
mkdir -p "$XDG_STATE_HOME/$ID"; printf '{"version":1,"icons":{},"widgets":[{"kind":"clock","right":0,"line":0,"text":""},{"kind":"note","right":0,"line":2,"text":"Koupit mléko"},{"kind":"calendar","right":3,"line":0,"text":""}]}' > "$XDG_STATE_HOME/$ID/area.json"
echo a > "$AREA/a.txt"
again; screenshot w-widgets
read -r W H < <(detect '[workspace.virtualScreenSize.width, workspace.virtualScreenSize.height].join(" ")')
# The panel strip below takes no cells
COLS=$(((W - 16) / 104)); ROWS=$(((H - 64 - 16) / 108)); echo "grid: $COLS × $ROWS"
# Clock to the middle of the screen: press its middle, move eight columns left and one line down
X=$(($(cx $((COLS - 2))) )); Y=$(cy 0)
input dragHold $X $Y $((X - 832)) $((Y + 108)) & sleep 2.2; screenshot w-dragging; wait $!; sleep 1
echo "clock is at: $(saved_ 0)"
over "a dragged widget snaps to the grid" equals "$(saved_ 0)" "8 1"
screenshot w-moved
# Onto the calendar: it takes the nearest free block, never overlaps
input stroke $((X - 832)) $((Y + 108)) $(cx $((COLS - 5))) $(cy 1); sleep 1; screenshot w-onto
over "a widget does not cover another" python3 - "$XDG_STATE_HOME/$ID/area.json" $COLS <<'P'
import json,sys
size={"clock":(3,2),"note":(3,2),"calendar":(3,3)}; cols=int(sys.argv[2])
cells=[(x,y) for w in json.load(open(sys.argv[1]))["widgets"] for x in range(cols-size[w["kind"]][0]-w["right"],cols-w["right"]) for y in range(w["line"],w["line"]+size[w["kind"]][1])]
sys.exit(len(cells)!=len(set(cells)))
P
# An icon cannot be dropped under a widget
input stroke $(cx 0) $(cy 0) $(cx $((COLS - 2))) $(cy 0); sleep 1; screenshot w-icon
over "an icon stays off the widget" python3 - "$XDG_STATE_HOME/$ID/area.json" $COLS <<'P'
import json,sys
d=json.load(open(sys.argv[1])); cols=int(sys.argv[2]); c,l=d["icons"]["a.txt"]
size={"clock":(3,2),"note":(3,2),"calendar":(3,3)}
sys.exit(any(cols-size[w["kind"]][0]-w["right"]<=c<cols-w["right"] and w["line"]<=l<w["line"]+size[w["kind"]][1] for w in d["widgets"]))
P
# The first click in a note starts writing
input click $(cx $((COLS - 2))) $(cy 2); sleep 0.4; input writeOut abc; sleep 1.2
over "note is saved" grep -q 'abc' "$XDG_STATE_HOME/$ID/area.json"
input click 700 700; sleep 0.4
input toRight 700 500; sleep 0.6; screenshot w-menu; input key_cap esc; sleep 0.4
over "no errors in log" bash -c "! grep -hqE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-*.log"
