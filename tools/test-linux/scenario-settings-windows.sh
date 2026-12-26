# Settings, windows and panel page, custom wallpaper and title bar
openSettings
leven-settings; sleep 0.8
over "a second launch does not open a second window" [ "$(pgrep -xc -s 0 leven-settings)" = 1 ]
n click 90 367; n click 740 727; screenshot o-page
n click 735 220; over "without gaps" saved spaces false
X=$((NX+300)) Y=$((NY+21)); input doubleClick $X $Y; sleep 1; g=$(window); echo "maximized: $g"
over "double-clicking the title bar maximizes the window to the edges" equals "$g" "0 0 1920 1028"
screenshot o-without
input doubleClick 500 21; sleep 1; g=$(window); echo "restored: $g"
over "a second double-click restores the window" equals "$g" "$NX $NY 1200 802"
n click 450 220; over "with gaps" saved spaces true
n stroke 860 390 1080 390; over "the roundest corners" saved corners 16
screenshot o-round
n stroke 1047 390 640 390; over "sharp corners" saved corners 0
n click 1118 450; over "reduce motion" saved reduceMotion true
screenshot o-sharp
n stroke 700 21 820 61; g=$(window); echo "moved: $g"
over "the window can be dragged by the title bar" [ "${g%% *}" -gt $((NX+60)) ]
read -r NX NY _ <<<"$g"
n click 326 64; n click 740 487; n click 950 220; sleep 1.5; screenshot o-selection
input key_cap esc; sleep 0.5
apply wallpaper '"file:///usr/share/wallpapers/notFound.jpg"'; sleep 0.5; screenshot o-isMissing
apply wallpaper "\"file://$FOLDER/custom.png\""; sleep 1; screenshot o-custom
apply spaces false; hotkey "Window Maximize"; input click 1919 0; sleep 0.8
over "clicking the very corner closes a maximized window" [ "$(pgrep -xc -s 0 leven-settings)" = 0 ]
