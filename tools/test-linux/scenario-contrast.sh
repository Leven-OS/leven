# High contrast across the desktop, dark and light
tint() { ffmpeg -loglevel error -i "$FOLDER/$1.png" -vf "crop=1:1:$2:$3,format=rgb24" -f rawvideo - | od -An -tu1 | xargs; }
apply contrast true; apply spaces false
for m in true false; do
  apply dark $m; sleep 0.8; [ $m = true ] && ma="0 0 0" || ma="255 255 255"
  input click 34 1048; sleep 1.2; screenshot ko-menu-$m; input key_cap esc; sleep 0.6
  over "the panel is covered, dark=$m" equals "$(tint ko-menu-$m 1200 1050)" "$ma"
  input click 1798 1048; sleep 1.2; screenshot ko-quick-$m; input key_cap esc; sleep 0.6
  input click 1868 1048; sleep 1.2; screenshot ko-sidebar-$m; input key_cap esc; sleep 0.6
done
leven-files "$HOME" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; screenshot ko-files
read -r X Y W V < <(window); echo "window $X $Y $W $V"
# The border is just beside the window or on its first pixel
margin() { local x; for x in -2 -1 0 1; do [ "$(tint ko-files $((X+x)) $((Y+V/2)))" = "0 0 0" ] && return 0; done; return 1; }
over "the window has a solid edge" margin
leven-calculator >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 2.5; apply dark true; sleep 1; screenshot ko-calculator
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign' $HOME/record/$NAME-settings.log $HOME/record/$NAME-shell.log"
