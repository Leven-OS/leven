# PrintScreen key: whole screen, with Shift a selection
O="$XDG_DATA_HOME/Obrazky"; mkdir -p "$O"; echo "XDG_PICTURES_DIR=\"$O\"" >> "$XDG_CONFIG_HOME/user-dirs.dirs"
sleep 1
generic() { ! sed -n "/^\[$ID\]/,/^\[/p" "$XDG_CONFIG_HOME/kglobalshortcutsrc" | grep -E "^[a-zA-Z0-9]+=(none)?,[^,n]"; }
over "no other program holds our shortcuts" generic
input key_cap print; sleep 4; screenshot t-print
over "PrintScreen saves a screenshot" [ "$(ls "$O"/*/*.png 2>/dev/null | wc -l)" = 1 ]
closeHere -x leven-screensho; sleep 0.8
input key_cap shiftprint; sleep 3; screenshot t-selection
over "Shift+PrintScreen starts selection" here -x leven-screensho
input key_cap esc; sleep 0.8
sleep 0.5; input key_cap supere; sleep 2.5
over "Super+E opens our Files" here -x leven-files
input key_cap superl; sleep 2.5; screenshot t-lockscreen
over "Super+L locks" [ "$("$Q" org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.GetActive)" = true ]
