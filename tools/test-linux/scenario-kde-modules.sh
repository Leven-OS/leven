# Vetted KDE module launcher (kcmshell6) under More options
leven-settings windows >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY W H < <(window); screenshot kcm-win
n click 600 675; sleep 1; screenshot kcm-more
input wheelTurn $((NX+W/2)) $((NY+H/2)) 40; sleep 0.8; screenshot kcm-more-bottom
# Open the first KDE module link (kcm_kwinoptions)
n click 600 500; sleep 2.5; screenshot kcm-open
over "kcmshell6 opened the vetted module" pgrep -f "kcmshell6 kcm_"
pkill -f "kcmshell6 kcm_" || true
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-settings.log"
