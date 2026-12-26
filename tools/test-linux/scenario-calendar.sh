# Calendar: quick entry, edit, repeat, undo, search, event file and a bad file
K="$XDG_DATA_HOME/$ID/calendar"; F="$XDG_DATA_HOME/files"; mkdir -p "$F"
cal() { "$BUILD/leven-calendar" "$@" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; read -r X Y W V < <(window); echo "window $X $Y $W $V"; }
s() { input "$1" $((X+$2)) $((Y+$3)); sleep 0.7; }
count() { ls "$K"/*.ics 2>/dev/null | wc -l; }
ma() { cat "$K"/*.ics | tr -d '\r' | grep -q "$1"; }
ics() { printf 'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//X//CZ\r\n%b\r\nBEGIN:VEVENT\r\n%b\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n' "$1" "$2"; }
cal; screenshot ka-blank
# Wednesday column, third week
DX=576; DY=484
space() { input key_cap mezernik; }
s click $DX $DY; input writeOut zubar; space; input writeOut v; space; input writeOut 15; sleep 0.5; screenshot ka-card
input key_cap enter; sleep 0.8; screenshot ka-added
over "quick entry creates one event" equals "$(count)" 1
over "with a time and a reminder an hour ahead" bash -c "cat '$K'/*.ics | tr -d '\r' | grep -q 'DTSTART;TZID=.*T150000' && cat '$K'/*.ics | tr -d '\r' | grep -q 'TRIGGER.*:-PT1H'"
s click $DX 424; screenshot ka-adjustment
input key_cap esc; sleep 0.4
s click 936 64
over "the back arrow returns it" equals "$(count)" 0
s click 136 72; input writeOut "krouzek"; sleep 0.3; screenshot ka-freshOne
input key_cap enter; sleep 0.8; over "a new one through the form is saved" ma "SUMMARY:krouzek"
over "an all-day one has no time zone" ma "DTSTART;VALUE=DATE:"
ics "METHOD:REQUEST" "UID:invite\r\nDTSTART;TZID=Europe/Prague:$(date +%Y%m)15T180000\r\nDTEND;TZID=Europe/Prague:$(date +%Y%m)15T193000\r\nRRULE:FREQ=WEEKLY\r\nSUMMARY:Trénink\r\nLOCATION:Hala Sokol" > "$F/invitation.ics"
cal "$F/invitation.ics"; screenshot ka-invitation
over "there is still only one window" equals "$(here -x leven-calendar | wc -l)" 1
over "nothing is added without consent" equals "$(count)" 1
input key_cap enter; sleep 0.8; over "yes after confirmation" equals "$(count)" 2; screenshot ka-recurring
cal "$F/invitation.ics"; screenshot ka-alreadyIs; input key_cap esc; sleep 0.4
s click 136 120; input writeOut "sokol"; sleep 0.6; screenshot ka-searching; s click 600 170; screenshot ka-adjustment-series
input key_cap esc; sleep 0.4; s click 136 120; input key_cap esc; sleep 0.4
s click $((W-50)) 64; screenshot ka-list
echo junk > "$K/broken.ics"; sleep 1.2; screenshot ka-broken
over "a bad file stays as it is" equals "$(cat "$K/broken.ics")" junk
echo nothing > "$F/nothing.ics"; cal "$F/nothing.ics"; screenshot ka-nothing
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|is not a function|Cannot assign' $HOME/record/$NAME-settings.log"
