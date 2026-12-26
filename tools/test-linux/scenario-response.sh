# Volume and brightness popup, reported by KDE services to the Plasma desktop address
announce() { timeout 5 gdbus call --session --dest org.kde.plasmashell --object-path /org/kde/osdService --method "org.kde.osdService.$@" >/dev/null; }
over "the desktop address is ours" announce volumeChanged 40; sleep 0.7; screenshot uk-loudness
for i in 45 50 55 60; do announce volumeChanged $i; sleep 0.15; done; sleep 0.4; screenshot uk-loudness2
announce volumeChanged 0; sleep 0.4; screenshot uk-quiet; sleep 2.2; screenshot uk-gone
over "disappears after a while" bash -c "! cmp -s '$FOLDER/uk-quiet.png' '$FOLDER/uk-gone.png'"
announce screenBrightnessChanged 70 a Monitor 1 "(0,0,1920,1080)"; sleep 0.5; screenshot uk-brightness; announce kbdLayoutChanged "Čeština"; sleep 0.5; screenshot uk-keyboard
sleep 2.6; announce microphoneVolumeChanged 0; sleep 0.5; screenshot uk-microphone
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-shell.log"
