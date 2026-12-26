launch dolphin; sleep 3
hotkey "Window Maximize"; g=$(window); echo "maximized with gaps: $g"
over "with gaps: a maximized window keeps 8 px from the edges and the panel" equals "$g" "8 8 1904 1004"
screenshot m-whole
input click 1 1079; sleep 0.8
over "a click in the very corner of the screen opens the menu" menu true
screenshot m-menu
input key_cap esc; sleep 0.4
apply spaces false; sleep 0.5; g=$(window); echo "maximized without gaps: $g"
over "without gaps: a maximized window reaches the edges and the panel" equals "$g" "0 0 1920 1028"
input click 20 1060; sleep 0.8
screenshot m-without-menu
input key_cap esc; sleep 0.4
input click 1799 1054; sleep 0.8; screenshot m-without-quick; input key_cap esc; sleep 0.4
input click 1870 1054; sleep 0.8; screenshot m-without-sidebar; input key_cap esc; sleep 0.4
over "the mode is saved" saved spaces false
apply spaces true; sleep 0.5; g=$(window); echo "back: $g"
over "switching back insets the window again" equals "$g" "8 8 1904 1004"
hotkey "Window Maximize"; g=$(window); echo "restored: $g"
over "a second maximize restores the original size" [ "${g##* }" -lt 900 ]
hotkey "Window Maximize"; hotkey "Window Fullscreen"; g=$(window); echo "full screen: $g"
over "full screen mode has no gaps" equals "$g" "0 0 1920 1080"
hotkey "Window Fullscreen"; kill -9 $shell; again
apply spaces false; sleep 0.5; g=$(window); echo "after a shell crash: $g"
over "after a shell crash the modes still work" equals "$g" "0 0 1920 1028"
