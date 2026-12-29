# Calendar: quick entry, edit, repeat, undo, search, week, dragging, event file and a bad file
K="$XDG_DATA_HOME/$ID/calendar"; F="$XDG_DATA_HOME/files"; mkdir -p "$F"
cal() { "$BUILD/leven-calendar" "$@" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; read -r X Y W V < <(window); echo "window $X $Y $W $V"; }
s() { input "${3:-click}" $((X+$1)) $((Y+$2)); sleep 0.8; }
count() { ls "$K"/*.ics 2>/dev/null | wc -l; }
ma() { cat "$K"/*.ics | tr -d '\r' | grep -q "$1"; }
ics() { printf 'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//X//CZ\r\n%b\r\nBEGIN:VEVENT\r\n%b\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n' "$1" "$2"; }
space() { input key_cap mezernik; }
cal; screenshot ka-blank
# Thursday of the third week; the header buttons are counted from the right edge
DX=436; DY=$((96+(V-108)/2)); FIELD="$((W-164)) $((V-36))"; UNDO="$((W-475)) 30"; FIND="$((W-210)) 30"
s $DX $DY; s $FIELD; input writeOut zubar; space; input writeOut v; space; input writeOut 15; sleep 0.5; screenshot ka-card
input key_cap enter; sleep 0.9; screenshot ka-added
over "quick entry creates one event" equals "$(count)" 1
over "with a time and a reminder an hour ahead" bash -c "cat '$K'/*.ics | tr -d '\r' | grep -q 'DTSTART;TZID=.*T150000' && cat '$K'/*.ics | tr -d '\r' | grep -q 'TRIGGER.*:-PT1H'"
den=$(cat "$K"/*.ics | tr -d '\r' | sed -n 's/^DTSTART;TZID=.*:\(........\)T.*/\1/p')
input handDrag $((X+DX)) $((Y+DY-13)) $((X+DX+120)) $((Y+DY-13)); sleep 1; screenshot ka-moved
over "dragging moves it to the next day, the hour stays" ma "DTSTART;TZID=.*:$(date -d "$den +1 day" +%Y%m%d)T150000"
s $UNDO; over "the back arrow returns the day" ma "DTSTART;TZID=.*:${den}T150000"
s $DX $((DY-13)); screenshot ka-preview; input key_cap enter; sleep 0.5; screenshot ka-adjustment; input key_cap esc; sleep 0.4
s $UNDO; over "and then the event itself" equals "$(count)" 0
s $((W-335)) 30; screenshot ka-week
input handDrag $((X+440)) $((Y+400)) $((X+440)) $((Y+490)); sleep 0.8; input writeOut "krouzek"; sleep 0.3; screenshot ka-freshOne
input key_cap enter; sleep 0.9; screenshot ka-drawn
over "an event drawn in the week is saved" ma "SUMMARY:krouzek"
over "with the drawn hours" ma "DTSTART;TZID="
s $((W-405)) 30
ics "METHOD:REQUEST" "UID:invite\r\nDTSTART;TZID=Europe/Prague:$(date +%Y%m)15T180000\r\nDTEND;TZID=Europe/Prague:$(date +%Y%m)15T193000\r\nRRULE:FREQ=WEEKLY\r\nSUMMARY:Trénink\r\nLOCATION:Hala Sokol" > "$F/invitation.ics"
cal "$F/invitation.ics"; screenshot ka-invitation
over "there is still only one window" equals "$(here -x leven-calendar | wc -l)" 1
over "nothing is added without consent" equals "$(count)" 1
input key_cap enter; sleep 0.8; over "yes after confirmation" equals "$(count)" 2; screenshot ka-recurring
cal "$F/invitation.ics"; screenshot ka-alreadyIs; input key_cap esc; sleep 0.4
s $FIND; input writeOut "sokol"; sleep 0.7; screenshot ka-searching; s 400 80; screenshot ka-adjustment-series
input key_cap esc; sleep 0.4; s $((W-210)) 30; screenshot ka-searching-closed
s $((W-265)) 30; screenshot ka-list
echo junk > "$K/broken.ics"; sleep 1.2; screenshot ka-broken
over "a bad file stays as it is" equals "$(cat "$K/broken.ics")" junk
echo nothing > "$F/nothing.ics"; cal "$F/nothing.ics"; screenshot ka-nothing; input key_cap esc
s $((W-50)) 30; sleep 0.5; screenshot ka-large
over "the header button maximizes the window" bash -c "[ $(window | cut -d' ' -f3) -gt $W ]"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|is not a function|Cannot assign' $HOME/record/$NAME-settings.log"
