# Island and notifications: one at a time, paging between them, buttons work
. "$(dirname "$SCENARIO")/island.inc"
over "when nothing is happening there is nothing" equals "$(islandWindows)" 0
send Pošta mail-message "Petra Malá" "Dorazíte zítra?"; screenshot o-notification
over "a notification shows it" equals "$(islandWindows)" 1
send Kalendář office-calendar "Zubař" "Za hodinu, Poliklinika" stash "Odložit" reveal "Otevřít"; screenshot o-twoDigits
input wheelTurn 960 40 1; sleep 0.7; screenshot o-following
input click 900 88; sleep 0.8; over "the button reaches the app" grep -q "tapped stash" "$V"
input motion 300 700
send Pošta mail-message "Petra Malá" "Ještě jedna"; send Pošta mail-message "Petr Novák" "Dobrý den, posílám slíbené fotky z víkendu a k nim ještě pozvánku"; screenshot o-merged
over "still only one" equals "$(islandWindows)" 1
sleep 7.5; over "disappears after the notifications" equals "$(islandWindows)" 0
apply doNotDisturb true; send Pošta mail-message "Quiet" "x"; over "Do not disturb does not show it" equals "$(islandWindows)" 0
islandErrors
