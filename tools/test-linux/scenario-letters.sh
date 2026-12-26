# Alphabetical menu: most used, letter picker, and new Settings pages
input click 34 1048; sleep 0.8; input writeOut kalk; sleep 0.6; input key_cap enter; sleep 2
over "launch is counted" bash -c "grep -q '=1' $XDG_STATE_HOME/$ID/launches.ini"
input click 34 1048; sleep 1; screenshot p-frequent
input click 200 670; sleep 0.7; screenshot p-letters
input click 429 437; sleep 0.8; screenshot p-jumped
input key_cap esc; sleep 0.6
over "Escape closes the menu" [ "$(invoke isMenuOpened)" = false ]
openSettings
i=0; for y in 189 233 277 321; do i=$((i+1)); n click 90 $y; screenshot p-side$i; done
