# Login screen choice in Settings, in its own folder, real /etc untouched
export LEVEN_ROOT=$(mktemp -d) LEVEN_HELPER=$BUILD/leven-greeter-apply; E=$LEVEN_ROOT/etc; J=$E/$ID/greeter.json; Z=$HOME/record/$NAME-settings.log
mkdir -p "$E/systemd/system" "$E/greetd"; ln -s /usr/lib/systemd/system/greetd.service "$E/systemd/system/display-manager.service"
ours() { printf '[terminal]\nvt = 7\n\n[default_session]\ncommand = "kwin_wayland --exit-with-session /usr/bin/leven-greeter" # ours\nuser = "_greetd"\n' >"$E/greetd/config.toml"; }
ours; leven-settings design >"$Z" 2>&1 & sleep 3.5; read -r NX NY _ < <(window)
input wheelTurn $((NX+740)) $((NY+500)) 15; sleep 0.8; screenshot v-design
n click 740 "${LINE:-740}"; sleep 0.8; screenshot v-ours
n click 850 250; sleep 1.2; over "click on Family saves it" grep -q '"household"' "$J"; screenshot v-household
over "login screen can read the file too" equals "$(stat -c %a "$J")" 644
echo '{"design":"centered"}' >"$J.newer"; mv "$J.newer" "$J"; sleep 1.2; screenshot v-zvenku
W=$LEVEN_ROOT/var/lib/$ID/vzhledy-greeter; P=$LEVEN_HELPER; O=$(dirname "$SCENARIO")/../../tools/test-linux/data/f1.jpg
over "adding custom appearance" "$P" add "Naše zahrada" household 40 <"$O"
I=$(ls "$W"); over "used right away" grep -q "\"$I\"" "$J"; sleep 1.5; screenshot v-custom
n click 358 699; sleep 1; screenshot v-adjustment; n click 436 699; sleep 0.6; screenshot v-cancelled; over "Cancel changes nothing" grep -q household "$W/$I/design.json"
n click 358 699; sleep 0.6; n click 1012 575; n click 354 699; sleep 1.2; over "Apply saves a different layout" grep -q "\"centered\"" "$W/$I/design.json"
over "login screen can read the image too" equals "$(stat -c %a "$W/$I/background_mode.jpg")" 644
over "editing appearance" "$P" modify "$I" "Zahrada" centered 60; over "edited" grep -q '"darkening": 60' "$W/$I/design.json"
over "non-image is not added" bash -c "! echo '<svg/>' | $P add x household 40 && [ \$(ls $W | wc -l) = 1 ]"
over "bad input writes nothing" bash -c "! $P modify $I x otherwise 40 && ! $P modify $I x household 5 && ! $P remove .. && ! $P remove ../.. && ! $P selection v-missing && ! $P selection ../../x && ! $P"
over "removal" "$P" remove "$I"; over "after removal the middle one applies" grep -q centered "$J"; over "folder is gone" bash -c "[ -d $W ] && [ ! -e $W/$I ]"
service() { rm -f "$E/systemd/system/display-manager.service"; ln -s "/usr/lib/systemd/system/$1.service" "$E/systemd/system/display-manager.service"; }
service sddm; mkdir -p "$E/X11"; echo /usr/bin/sddm >"$E/X11/default-display-manager"
over "nothing switches without our screen" bash -c "! $P turn_on"; over "and SDDM stayed" bash -c "readlink $E/systemd/system/display-manager.service | grep -q sddm"
mkdir -p "$LEVEN_ROOT/usr/lib/systemd/system"; : >"$LEVEN_ROOT/usr/lib/systemd/system/greetd.service"
printf '[terminal]\nvt = 1\n\n[default_session]\ncommand = "tuigreet --cmd bash"\nuser = "x"\n\n[initial_session]\ncommand = "sway"\nuser = "jana"\n' >"$E/greetd/config.toml"; sleep 1.2; screenshot v-sddm
n click ${APPLY:-1090 122}; sleep 1.5; screenshot v-back
over "Use ours switches the service" equals "$(readlink "$E/systemd/system/display-manager.service")" /usr/lib/systemd/system/greetd.service
over "our screen starts" grep -q 'command = ".*/leven-greeter-session"' "$E/greetd/config.toml"
over "other settings stayed" bash -c "grep -q '^vt = 1' $E/greetd/config.toml && grep -q sway $E/greetd/config.toml && ! grep -q tuigreet $E/greetd/config.toml"
over "original is hidden" grep -q tuigreet "$E/greetd/config.toml.original"
over "Debian record matches too" grep -q greetd "$E/X11/default-display-manager"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign|unavailable|Cannot|loop' $Z"; grep -vE "MESA|libEGL|portal" "$Z" | head -5
