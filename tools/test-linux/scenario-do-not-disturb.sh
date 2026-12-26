# Scheduled Do not disturb: start turns it on, end off, manual choice holds between
pred() { python3 -c 'import sys,time; t=time.localtime(); print((t.tm_hour*60+t.tm_min-int(sys.argv[1]))%1440)' "$1"; }
apply doNotDisturbFrom "$(pred 60)"; apply doNotDisturbTo "$(pred -120)"
over "without times nothing turns on" bash -c "! grep -q '\"doNotDisturb\": true' '$XDG_CONFIG_HOME/$ID/settings.json'"
apply doNotDisturbScheduled true; sleep 1.5
over "turns on at the given time" saved doNotDisturb true
apply doNotDisturb false; sleep 1.5
over "a manual turn-off still holds" saved doNotDisturb false
apply doNotDisturb true; apply doNotDisturbTo "$(pred 5)"; sleep 1.5
over "turns off after the end" saved doNotDisturb false
apply doNotDisturbScheduled false; apply doNotDisturbFrom 1320; apply doNotDisturbTo 420
openSettings; leven-settings notification; sleep 1.2; screenshot ne-is_off
n click 1118 200; sleep 1; screenshot ne-is_on
over "the switch enables the times" saved doNotDisturbScheduled true
n click 1097 260; sleep 0.8; screenshot ne-list; n click 402 551; sleep 1; screenshot ne-changed
over "the start can be changed" saved doNotDisturbFrom 1380
# Theme by time of day: dark now even though light is chosen
apply themeFrom "$(pred 60)"; apply themeTo "$(pred -120)"; apply dark false
leven-settings design; sleep 1.2; n click 1010 180; sleep 1; n relocate 800 20; sleep 0.4; screenshot ne-theme
over "switches right away according to time of day" saved dark true
apply themeTo "$(pred 5)"; sleep 1.2; screenshot ne-theme-den
over "switches to light in the morning" saved dark false
n click 450 180; sleep 0.6
over "a manual choice turns alternation off" saved themeScheduled false
over "the manual choice holds" saved dark true
apply nightFrom "$(pred 60)"; apply nightTo "$(pred -120)"; apply nightScheduled true; sleep 1.2
over "night mode turns on" saved nightMode true
apply nightScheduled false; apply nightMode false
leven-settings screen; sleep 1.5; screenshot ne-noc
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign' $HOME/record/$NAME-settings.log $HOME/record/$NAME-shell.log"
