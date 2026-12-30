# Keyboard: rare typing options one level down, written where KWin reads them
printf '[Layout]\nLayoutList=cz,us\nVariantList=,\nUse=true\n' > "$XDG_CONFIG_HOME/kxkbrc"
leven-settings language >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY W H < <(window); screenshot km-page
down() { input wheelTurn $((NX+W/2)) $((NY+H/2)) 30; sleep 1; }
down; screenshot km-end
input click $((NX+W/2+100)) $((NY+H-${ROW:-60})); sleep 1; screenshot km-more
n click 1117 ${REPEAT:-173}; sleep 0.8; screenshot km-changed
over "turning repeating off is saved" grep -q "KeyRepeat.*=nothing" "$XDG_CONFIG_HOME/kcminputrc"
down; down; screenshot km-bottom; input click $((NX+90)) $((NY+H-${RESTORE:-50})); sleep 0.8; screenshot km-restored
if [ "$H" -ge 680 ]; then over "restore turns repeating on again" grep -q "KeyRepeat.*=repeat" "$XDG_CONFIG_HOME/kcminputrc"; fi
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-settings.log"
