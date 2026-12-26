# Background program icon and its menu
python3 "$(dirname "$SCENARIO")/is_running.py" >/tmp/is_running-$NAME 2>&1 & is_running=$!; sleep 1.5; screenshot i-panel
X=1714
input click $X 1048; sleep 0.5
over "the click reaches the program" grep -q click /tmp/is_running-$NAME
input toRight $X 1048; sleep 0.8; screenshot i-menu
input click $X 947; sleep 0.5; screenshot i-nested
input click $X 995; sleep 0.6
over "a choice from a submenu reaches the program" grep -q "chosenCount 32" /tmp/is_running-$NAME
kill $is_running; sleep 0.8; screenshot i-po
