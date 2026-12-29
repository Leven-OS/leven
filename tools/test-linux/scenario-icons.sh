# Icon sets: default, choice in Settings, set name for other programs, light theme
pack() { [ "$(kreadconfig6 --file kdeglobals --group Icons --key Theme)" = "$ID$1" ]; }
sleep 1.5; screenshot ik-desktop
over "the default is Leven" pack ""
invoke toggleMenu; sleep 2.2; screenshot ik-menu; invoke toggleMenu; sleep 0.8
leven-files "$HOME" >/dev/null 2>&1 & waitWindow "Dom"; sleep 2.0; screenshot ik-files
dolphin >/dev/null 2>&1 & sleep 2.5
leven-settings design/icons >>"$HOME/record/$NAME-settings.log" 2>&1 & waitWindow "Nastav"; sleep 2.5; screenshot ik-settings; closeHere leven-settings; sleep 0.8
for s in whitesur fluent colloid tela papirus; do apply icons "\"$s\""; sleep 2.2; over "$s" pack "-$s-dark"; invoke toggleMenu; sleep 1.4; screenshot "ik-$s"; invoke toggleMenu; sleep 0.6; done
apply icons '"unknown"'; sleep 1.2; over "unknown set: our own" pack ""
apply icons '"ours"'; apply dark false; sleep 2.2; over "our light theme has a light variant" pack -light; screenshot ik-light
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a type' $HOME/record/$NAME-shell.log $HOME/record/$NAME-settings.log"
