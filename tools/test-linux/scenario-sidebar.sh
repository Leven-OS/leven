# Side panel, notifications and Stash
sh() { "$Q" "$ID.Shell" /Shell "$ID.Shell.$1" "${@:2}"; }
notify() { gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications --method org.freedesktop.Notifications.Notify "$1" 0 "$2" "$3" "$4" "$5" "$6" -- -1; }
over "we receive the notifications" bash -c 'gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus --method org.freedesktop.DBus.NameHasOwner org.freedesktop.Notifications | grep -q true'
python3 "$(dirname "$SCENARIO")/writer.py" > /tmp/writer-$NAME 2>&1 & sleep 1
notify "Aktualizace" system-software-update "Aktualizace připraveny" "Nainstalují se při vypnutí" "[]" "{}"
sleep 1.2; screenshot b-newer
input click 880 84; sleep 0.6
over "the button in the notification reaches the app" grep -q "tapped odp" /tmp/writer-$NAME
apply doNotDisturb true; notify "Kalendář" office-calendar "Tohle nevyskočí" "" "[]" "{}"; sleep 6.5; notify "Baterie" battery-caution "Baterie dochází" "Zbývá 5 %" "[]" "{'urgency': <byte 2>}"; sleep 1; screenshot b-quiet; apply doNotDisturb false; sh toggleQuickSettings; sleep 0.8; screenshot b-quick; sh toggleQuickSettings; sleep 0.3
input click 1870 1048; sleep 1; screenshot b-calendar
over "clicking the clock opens the calendar" [ "$(sh opened)" = sidebar ]
input click 1880 118; sleep 0.3
input key_cap esc; sleep 0.6
over "Escape closes the panel" [ -z "$(sh opened)" ]
