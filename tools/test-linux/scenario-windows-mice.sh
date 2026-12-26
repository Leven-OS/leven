# The same by mouse: drag to edge, detach, title double-click, drag the shared border
open_up() { "$@" >/dev/null 2>&1 & sleep 2.6; }
open_up leven-files "$HOME"; g0=$(window); read -r x y s v <<<"$g0"; echo "start $g0"
dragTitle() { read -r x y s v < <(window); input stroke $((x+s/2+60)) $((y+20)) "$1" "$2"; sleep 1; }
dragTitle 0 500; g=$(window); over "dragging to the left edge = half" equals "$g" "8 8 948 1004"
dragTitle 900 500; g=$(window); echo "torn off $g"; over "a torn off window has its original size" equals "${g#* * }" "${g0#* * }"
dragTitle 960 0; g=$(window); echo "up $g"; over "dragging up = full screen" equals "$g" "8 8 1904 1004"
dragTitle 900 400; g=$(window); echo "torn off $g"; over "torn off from maximized has its original size" equals "${g#* * }" "${g0#* * }"
read -r x y s v < <(window); input doubleClick $((x+s/2+60)) $((y+20)) 2>/dev/null || { input click $((x+s/2+60)) $((y+20)); input click $((x+s/2+60)) $((y+20)); }; sleep 1; g=$(window); echo "double-click $g"; over "double-clicking the title maximizes" equals "$g" "8 8 1904 1004"
hotkey "Window Quick Tile Left"; open_up leven-calculator; hotkey "Window Quick Tile Right"
input stroke 960 500 1200 500; sleep 1; l=$(window files); p=$(window); echo "boundary: $l | $p"
over "the shared boundary resizes both windows and the gap stays" [ "$(set -- $l; echo $(($1+$3+8)))" = "${p%% *}" ]
screenshot o-boundary
