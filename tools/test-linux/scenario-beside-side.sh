# Two windows side by side in both modes
launch dolphin; sleep 3
hotkey "Window Quick Tile Left"
launch kcalc; sleep 2.5
hotkey "Window Quick Tile Right"; p=$(window); input click 400 600; sleep 0.5; l=$(window); echo "with gaps: $l | $p"
over "with gaps: left half" equals "$l" "8 8 948 1004"
over "with gaps: right half, 8 px between windows" equals "$p" "964 8 948 1004"
screenshot v-spaces
apply spaces false; sleep 1; l=$(window); input click 1400 600; sleep 0.5; p=$(window); echo "without gaps: $l | $p"
over "without gaps: left half" equals "$l" "0 0 960 1028"
over "without gaps: right one adjoins" equals "$p" "960 0 960 1028"
screenshot v-without
