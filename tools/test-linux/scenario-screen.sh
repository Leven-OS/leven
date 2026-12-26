# Settings, screen page: scaling at runtime
scaleFactor() { detect "workspace.screens[0].devicePixelRatio"; }
openSettings
n click 90 322; screenshot m-100
over "starts at 100 %" equals "$(scaleFactor)" 1
n click 523 360; sleep 1.5; echo "125 %: $(scaleFactor)"
over "125 % applies immediately" equals "$(scaleFactor)" 1.25
over "the desktop has fewer pixels" equals "$(detect 'workspace.virtualScreenSize.width+"x"+workspace.virtualScreenSize.height')" 1536x864
over "KWin remembers the size" grep -q '"scale": 1.25' "$XDG_CONFIG_HOME/kwinoutputconfig.json"
screenshot m-125
read -r NX NY _ < <(window); echo "window: $(window)"
n click 664 360; sleep 1.5; over "150 %" equals "$(scaleFactor)" 1.5
invoke toggleMenu; sleep 1; screenshot m-150-menu; invoke toggleMenu; sleep 0.6
read -r NX NY _ < <(window); echo "window: $(window)"
read -r _ _ _ V < <(window); over "the Settings window shrinks to the smaller desktop" [ "$V" -le 688 ]
n click 382 360; sleep 1.5; over "back to 100 %" equals "$(scaleFactor)" 1
