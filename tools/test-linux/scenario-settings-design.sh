# Settings, appearance page: every choice saves and applies immediately
input click 34 1048; sleep 0.9; input click 545 984; sleep 3
over "the menu button opens Settings" here -x leven-settings
read -r NX NY _ < <(window); echo "window: $(window)"; screenshot n-overview
n click 90 367; screenshot n-design
n click 735 180; over "light theme" saved dark false
n click 405 364; over "blue color" saved tint '"blue"'
over "third-party apps get the colors too" grep -q "ColorScheme=$ID-blue-light" "$XDG_CONFIG_HOME/kdeglobals"
screenshot n-blue
n click 450 180; over "back to the dark theme" saved dark true
n click 740 547; screenshot n-textFont; n click 735 210; over "different font" bash -c "! grep -q '\"textFont\": \"sora\"' '$XDG_CONFIG_HOME/$ID/settings.json' && grep -q '\"textFont\"' '$XDG_CONFIG_HOME/$ID/settings.json'"
screenshot n-textFont-other
n click 326 64; n click 740 667
n stroke 860 140 1080 140; over "transparency dragged to maximum" saved transparency 100
screenshot n-transparent
n stroke 987 200 640 200; over "blur dragged to zero" saved blurring 0
screenshot n-sharp
n click 1047 200; over "blur at maximum" saved blurring 15
over "the window manager gets the blur strength too" grep -q "BlurStrength=15" "$XDG_CONFIG_HOME/kwinrc"
n stroke 1047 140 640 140; over "transparency at zero" saved transparency 0
screenshot n-opaque
input key_cap toRight; input key_cap toRight; sleep 0.5
over "the slider can be controlled with arrows" saved transparency 10
n click 326 64; screenshot n-back; n click 1080 64; over "reset to default: color" saved tint '"mint"'
over "reset to default: transparency" saved transparency 50
n click 130 130; input writeOut pozadi; sleep 0.6; screenshot n-searching
