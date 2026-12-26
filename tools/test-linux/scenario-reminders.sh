# Calendar reminders with app closed: stays, snooze, shell crash, missed, Do not disturb
K="$XDG_DATA_HOME/$ID/calendar"; S="$XDG_STATE_HOME/$ID/reminders.json"; mkdir -p "$K"
status() { python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); sys.exit(not eval(sys.argv[2]))' "$S" "$1"; }
# calendarEvent name start-in-seconds remind-minutes-before [written days ago]
calendarEvent() { local od=$(date -u -d "+$2 seconds" +%Y%m%dT%H%M%SZ) do=$(date -u -d "+$(($2+3600)) seconds" +%Y%m%dT%H%M%SZ) z=$(date -u -d "-${4:-0} days" +%Y%m%dT%H%M%SZ)
  printf 'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//X//CZ\r\nBEGIN:VEVENT\r\nUID:%s\r\nLAST-MODIFIED:%s\r\nDTSTART:%s\r\nDTEND:%s\r\nSUMMARY:%s\r\nLOCATION:Poliklinika\r\nBEGIN:VALARM\r\nACTION:DISPLAY\r\nDESCRIPTION:x\r\nTRIGGER:-PT%sM\r\nEND:VALARM\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n' "$1" "$z" "$od" "$do" "$1" "$3" > "$K/.n"; mv "$K/.n" "$K/$1.ics"; }
calendarEvent Zubař 3600 60; sleep 9; screenshot pr-visi
over "still waits for the user after nine seconds" bash -c "[ ! -e '$S' ]"
again; sleep 3; screenshot pr-po-padu
input click 975 84; sleep 1; screenshot pr-stashed
over "button snoozes for 10 minutes" status 'len(d)==1 and all(v["stashed"] and not v["dismissed"] for v in d.values())'
calendarEvent Úřad -172800 60 9; calendarEvent Stará -172800 60 0; sleep 3; screenshot pr-missedSignal
over "old one added later is not announced" status 'any("Stará" in k and v["dismissed"] for k,v in d.items()) and not any("Úřad" in k for k in d)'
apply doNotDisturb true; calendarEvent Porada 600 15; sleep 2.5; screenshot pr-doNotDisturb
over "waits during Do Not Disturb" status 'not any("Porada" in k for k in d)'
apply doNotDisturb false; sleep 1.5; screenshot pr-po-doNotDisturb
input click 975 84; sleep 1; screenshot pr-twoDigits
input click 1870 1048; sleep 1.2; screenshot pr-panel; input click 1760 260; sleep 0.3; input key_cap esc; sleep 0.6
calendarEvent Kino 1200 20; sleep 3; input click 870 84; sleep 4; screenshot pr-opened
over "Open shows Calendar" here -x leven-calendar
over "and the reminder is handled" status 'any("Kino" in k and v["dismissed"] for k,v in d.items())'
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a type|is not a function|nepodařilo' $HOME/record/$NAME-shell.log"
