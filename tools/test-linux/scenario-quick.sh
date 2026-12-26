# Quick settings: audio output selection and volume
input click 1790 1048; sleep 1; screenshot d-quick
over "click on status opens quick settings" [ "$(invoke isQuickSettingsOpen)" = true ]
input click 1570 974; sleep 0.7; screenshot d-outputs
input click 1700 922; sleep 0.8; screenshot d-toggled
wpctl status | sed -n '/Sinks/,/Sources/p'
over "click switches audio output" bash -c "wpctl inspect @DEFAULT_AUDIO_SINK@ | grep -q Headphones"
input click 1700 982; sleep 3; screenshot d-sound
over "More sound settings opens the Sound page" [ "$(detect "workspace.activeWindow.resourceClass==\"$ID.settings\"")" = true ]
pkill -s 0 leven-settings; sleep 0.5; invoke toggleQuickSettings; sleep 0.8; input stroke 1640 930 1700 930; sleep 0.6; wpctl get-volume @DEFAULT_AUDIO_SINK@
over "posuvník mění hlasitost" bash -c '! wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q "1.00"'
input key_cap esc; sleep 0.5
over "Escape kartu zavře" [ "$(invoke isQuickSettingsOpen)" = false ]
