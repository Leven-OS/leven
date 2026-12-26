# Two monitors at 100 % and 125 % scale; run with SCREEN_COUNT=2
over "KWin has two different screens" equals "$(detect 'workspace.screens.map(s=>[s.geometry.x,s.geometry.width,s.geometry.height,s.devicePixelRatio].join(",")).join(" ")')" "0,1920,1080,1 1920,1536,864,1.25"
panels() { detect 'workspace.stackingOrder.filter(w=>w.dock).map(w=>w.frameGeometry).map(g=>[g.x,g.y,g.width].map(Math.round).join(",")).sort().join(" ")'; }
over "panel spans the full width of each" equals "$(panels)" "0,1020,1920 1920,804,1536"
windows() { detect 'workspace.stackingOrder.filter(w=>!w.dock&&!w.desktopWindow&&w.frameGeometry.width>300&&w.frameGeometry.height>300).map(w=>[w.frameGeometry.x,w.frameGeometry.y,w.frameGeometry.width,w.frameGeometry.height].map(Math.round).join(",")).join(" ")'; }
input click 1950 834; sleep 1.2; screenshot ro-menu; echo "menu: $(windows)"
over "menu is whole on the second one" bash -c 'IFS=, read -r x y s v <<<"'"$(windows)"'"; [ "$x" -ge 1920 ] && [ $((x+s)) -le 3456 ] && [ $((y+v)) -le 864 ]'
input key_cap esc; sleep 0.8
leven-calculator >/dev/null 2>&1 & sleep 3; echo "window: $(windows)"
# Drag a window there and back: its logical size must not change
a=$(windows); IFS=, read -r x y s v <<<"$a"
if [ "$x" -ge 1920 ]; then goal=700; else goal=2900; fi
input relocate $((x+s/2-80)) $((y+16)) "$goal" 120; sleep 1.2; b=$(windows); echo "after dragging: $b"; IFS=, read -r x2 y2 s2 v2 <<<"$b"; screenshot ro-window
over "window moved to second monitor" bash -c "[ \$(( ($x < 1920) != ($x2 < 1920) )) = 1 ]"; over "and has the same size" equals "$s2,$v2" "$s,$v"
input key_cap meta; sleep 1; input key_cap esc
openSettings; n click 90 322; sleep 0.8; screenshot ro-settings
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-shell.log"
