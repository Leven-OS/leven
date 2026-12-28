# Automatic screen lock time in Power settings
leven-settings power >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY _ < <(window); screenshot lt-page
input click 1447 378; sleep 0.8; screenshot lt-list
input key_cap down; input key_cap down; input key_cap enter; sleep 1; screenshot lt-chosen
over "choosing a time saves it for the screen locker" grep -q "^Timeout=\|^Autolock=" "$XDG_CONFIG_HOME/kscreenlockerrc"
cat "$XDG_CONFIG_HOME/kscreenlockerrc"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-settings.log"
