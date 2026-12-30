# Accessibility: choices must reach KWin; cursor blink off for comparing screenshots
kwriteconfig6 --file kdeglobals --group KDE --key CursorBlinkRate 0
openSettings; leven-settings accessibility; sleep 1.2; echo "window: $NX $NY"; screenshot us-page
cti() { kreadconfig6 --file "$1" --group "$2" --key "$3"; }
isLoaded() { equals "$("$Q" org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded "$1")" "$2"; }
tint() { ffmpeg -loglevel error -i "$FOLDER/$1.png" -vf "crop=1:1:$2:$3,format=rgb24" -f rawvideo - | od -An -tu1 | xargs; }
fingerprint() { ffmpeg -loglevel error -i "$FOLDER/$1.png" -vf "crop=$2" -f rawvideo - | md5sum; }
isGray() { local a b c; read -r a b c < <(tint "$1" 100 100); echo "   $a $b $c"; [ $((a>b?a-b:b-a)) -le 3 ] && [ $((b>c?b-c:c-b)) -le 3 ]; }
different() { [ "$1" != "$2" ]; }
n click 1087 294; sleep 0.5; screenshot us-filters
n click 440 494; sleep 1; screenshot us-gray
over "grayscale is really gray" isGray us-gray
over "filter stays after logout" equals "$(cti kwinrc Plugins colorblindnesscorrectionEnabled) $(cti kwinrc Effect-colorblindnesscorrection Mode)" "true 3"
n click 1087 294; sleep 0.5; n click 440 334; sleep 1; screenshot us-noFilter
over "filter off restores colors" equals "$(tint us-noFilter 100 100)" "$(tint us-page 100 100)"
n click 1118 354; sleep 1; n relocate 800 20; sleep 0.4; screenshot us-contrast
over "high contrast: window is completely black" equals "$(tint us-contrast $((NX+300)) $((NY+500)))" "0 0 0"
apply dark false; sleep 1; screenshot us-contrast-light
over "high contrast light: window is completely white" equals "$(tint us-contrast-light $((NX+300)) $((NY+500)))" "255 255 255"
apply dark true; sleep 0.6; n click 1118 354; sleep 0.6; n relocate 800 20; sleep 0.4; screenshot us-noContrast
# Focus frame: shown with keyboard, not after a mouse click
for i in 1 2 3; do input key_cap tab; done; sleep 0.4; screenshot us-focus-keyboard; n click 900 64; sleep 0.4; screenshot us-focus-mouse
over "focus frame shows with keyboard" different "$(fingerprint us-focus-keyboard 1200:800:$NX:$NY)" "$(fingerprint us-focus-mouse 1200:800:$NX:$NY)"
over "no frame after mouse click" equals "$(fingerprint us-focus-mouse 1200:800:$NX:$NY)" "$(fingerprint us-noContrast 1200:800:$NX:$NY)"
n click 1118 879
over "shake to find pointer can be turned off" isLoaded shakecursor false
n click 1097 819; sleep 0.5; screenshot us-sizes; n click 440 475; sleep 1
over "pointer size is saved" equals "$(cti kcminputrc Mouse cursorSize)" 72
input relocate 200 300; sleep 0.5; timeout 20 spectacle -b -n -f -p -o "$FOLDER/us-indicator.png" 2>/dev/null
n click 964 234; n click 964 234; sleep 0.8; screenshot us-magnifier
over "magnifier zooms the screen" different "$(fingerprint us-magnifier 300:300:0:0)" "$(fingerprint us-noFilter 300:300:0:0)"
hotkey view_actual_size; sleep 0.8; screenshot us-back
over "actual size restores it" equals "$(fingerprint us-back 300:300:0:0)" "$(fingerprint us-noFilter 300:300:0:0)"
pole() { fingerprint "$1" "150:30:$((NX+42)):$((NY+115))"; }
writeOut() { n click 140 130; "$@"; sleep 0.6; n relocate 800 20; screenshot "$goal"; n click 140 130; for i in 1 2; do input key_cap esc; done; sleep 0.3; }
n relocate 700 500; "$BUILD/input" wheelTurn $((NX+700)) $((NY+500)) 20; sleep 0.6; screenshot us-below
goal=us-isTyping; writeOut input writeOut w; goal=us-generic; writeOut true
n click 1118 680; over "short presses are recorded" equals "$(cti kaccessrc Keyboard SlowKeys)" true
goal=us-slowKeys; writeOut input writeOut w
over "short press types nothing" equals "$(pole us-slowKeys)" "$(pole us-generic)"
n click 1118 680
too_large() { input key_cap shift; input writeOut w; }
goal=us-noSticky; writeOut too_large
n click 1118 620; goal=us-stickyKeys; writeOut too_large
over "without the option a lowercase letter follows Shift" equals "$(pole us-noSticky)" "$(pole us-isTyping)"
over "with the option uppercase follows released Shift" different "$(pole us-stickyKeys)" "$(pole us-isTyping)"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign' $HOME/record/$NAME-settings.log"
