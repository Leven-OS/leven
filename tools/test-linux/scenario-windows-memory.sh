# Window size memory: a snapped or maximized window must not reopen as a huge floating one
A=${ID}.files; closeUp() { hotkey "Window Close"; sleep 1; }
open_up() { "$@" >/dev/null 2>&1 & sleep 2.6; }
open_up leven-files "$HOME"; g0=$(window); echo "first: $g0"
hotkey "Window Quick Tile Left"; echo "left: $(window)"; closeUp
open_up leven-files "$HOME"; g=$(window); echo "after snapping: $g"
over "after closing a snapped window it opens at its original size" equals "$g" "$g0"
hotkey "Window Maximize"; echo "maximized: $(window)"; closeUp
open_up leven-files "$HOME"; g=$(window); echo "after maximizing: $g"
over "after closing a maximized window it opens at its original size" equals "$g" "$g0"
closeUp
open_up leven-calculator; k0=$(window); hotkey "Window Quick Tile Left"; sleep 0.8; closeUp; open_up leven-calculator; g=$(window); echo "calculator: $k0 -> $g"
over "the calculator opens at its original size after snapping" equals "$g" "$k0"
