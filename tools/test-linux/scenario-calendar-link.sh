# Calendar from a link: add, refresh, outage, bad link, remove; local server
K="$XDG_DATA_HOME/$ID/calendar/links"; S="$XDG_DATA_HOME/server"; mkdir -p "$S"; M=$(date +%Y%m)
ud() { printf 'BEGIN:VEVENT\r\nUID:%s\r\nDTSTART:%s\r\nDTEND:%s\r\nSUMMARY:%s\r\nLOCATION:Hala Sokol\r\nDESCRIPTION:<b>Vezměte si</b> <a href="https://x.cz">boty</a><br>a pití\r\nEND:VEVENT\r\n' "$1" "$2" "$3" "$4"; }
calendar() { { printf 'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//Google Inc//CZ\r\nX-WR-CALNAME:%s\r\n' "$1"; shift; printf '%s\r\n' "$@"; printf 'END:VCALENDAR\r\n'; } | sed '/^\r*$/d' > "$S/.n"; mv "$S/.n" "$S/${F:-household.ics}"; }
calendar Rodina "$(ud a ${M}15T170000Z ${M}15T183000Z Trénink)" "$(ud b ${M}16T080000Z ${M}16T090000Z Zubař)"
F=school.ics calendar "Škola 4.B" "$(printf 'BEGIN:VEVENT\r\nUID:c\r\nDTSTART;VALUE=DATE:%s\r\nSUMMARY:Ředitelské volno\r\nEND:VEVENT' ${M}17)"
echo '<!doctype html><html>stránka</html>' > "$S/page.html"
python3 -m http.server 8765 --bind 127.0.0.1 --directory "$S" >"$S/record" 2>&1 & SERVER=$!
cal() { "$BUILD/leven-calendar" "$@" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; read -r X Y W V < <(window); }
s() { input "$1" $((X+$2)) $((Y+$3)); sleep 0.7; }
# Settings of the first subscribed calendar; the header buttons are counted from the right edge
settings() { s click $((W-171)) 30; s click $((W-179)) 80; }
count() { ls "$K"/*.json 2>/dev/null | wc -l; }
cal; s click $((W-171)) 30; screenshot ko-generic
input key_cap esc; sleep 0.4
cal "webcal://127.0.0.1:8765/page.html"; screenshot ko-menu
over "nothing is added without consent" equals "$(count)" 0
input key_cap esc; sleep 0.5

A=webcal://127.0.0.1:8765
cal "$A/page.html"; input key_cap enter; sleep 1.2; screenshot ko-page
over "a web page is not added" equals "$(count)" 0
input key_cap esc; sleep 0.4; cal "$A/missing.ics"; input key_cap enter; sleep 1.2; screenshot ko-missing; input key_cap esc; sleep 0.4
cal "$A/household.ics"; input key_cap enter; sleep 1.5
over "a calendar from a link is added" equals "$(count)" 1
over "it has the name from the server" grep -q '"label": "Rodina"' "$K"/*.json
over "only the owner of the files sees the link" equals "$(stat -c %a "$K"/*.json)" 600
cal "$A/school.ics"; input key_cap enter; sleep 1.5; screenshot ko-two
cal "$A/school.ics"; input key_cap enter; sleep 1; screenshot ko-alreadyInstalled; over "not added a second time" equals "$(count)" 2
input key_cap esc; sleep 0.4
s click $((W-210)) 30; input writeOut "trenink"; sleep 0.8; s click 400 80; screenshot ko-preview; input key_cap esc; sleep 0.4; s click $((W-210)) 30; sleep 0.5
settings; screenshot ko-adjustment
R=$(grep -l Rodina "$K"/*.json)
# Server change: the background program takes it and the open window shows it
s click 773 372; s click 757 544
over "Save turns on reminders" grep -q '"remindFrom": "2' "$R"
settings; s click 464 487; screenshot ko-removed; over "Remove removes it" equals "$(count)" 1
s click 650 712; sleep 0.8; screenshot ko-wasRolledBack; over "Undo brings it back with its events" bash -c "[ -s '${R%.json}.ics' ]"
calendar Rodina "$(ud a ${M}18T170000Z ${M}18T183000Z "Trénink přesunutý")"
sed -i 's/"downloaded": "[^"]*"/"downloaded": "2026-01-01T00:00:00Z"/' "$R"; "$BUILD/leven-calendar-download"; sleep 1.2; screenshot ko-change
over "a change on the server shows up" grep -q "přesunutý" "${R%.json}.ics"
kill $SERVER; sleep 0.3
sed -i 's/"downloaded": "[^"]*"/"downloaded": "2026-01-01T00:00:00Z"/' "$R"; "$BUILD/leven-calendar-download"; sleep 1.2; screenshot ko-outage
over "during an outage what was there stays" grep -q "přesunutý" "${R%.json}.ics"
over "and the outage is logged" grep -q '"error": "connection"' "$R"
settings; screenshot ko-adjustment-error
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|is not a function|Cannot assign' $HOME/record/$NAME-settings.log"
