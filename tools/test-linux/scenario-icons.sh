# Icon sets: default, choice in Settings, set name for other programs, light theme
pack() { [ "$(kreadconfig6 --file kdeglobals --group Icons --key Theme)" = "$ID$1" ]; }
dolphin >/dev/null 2>&1 & leven-files "$HOME" >/dev/null 2>&1 & sleep 3; screenshot ik-files
over "the default is WhiteSur" pack -whitesur-dark
invoke toggleMenu; sleep 0.8; screenshot ik-menu; invoke toggleMenu; sleep 0.4
leven-settings design/Icons >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; screenshot ik-settings; pkill -f leven-settings -s 0
for s in fluent colloid tela papirus; do apply icons "\"$s\""; sleep 1.6; over "$s" pack "-$s-dark"; invoke toggleMenu; sleep 0.8; screenshot "ik-$s"; invoke toggleMenu; sleep 0.4; done
apply icons '"unknown"'; sleep 1; over "unknown set: our own" pack ""
apply icons '"whitesur"'; apply dark false; sleep 1.6; over "the light theme has a light variant" pack -whitesur-light; screenshot ik-light
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a type' $HOME/record/$NAME-shell.log $HOME/record/$NAME-settings.log"
