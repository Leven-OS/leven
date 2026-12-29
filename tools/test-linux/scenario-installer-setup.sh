# First screen after booting from the flash drive and the full-screen wizard, fake helper only
kill $shell; wait $shell 2>/dev/null
T=$(mktemp -d); P=$T/helper
cat >"$P" <<'X'
#!/bin/bash
[ "$1" = drives ] && echo '{"uefi":true,"drives":[{"id":"/dev/nvme0n1","fingerprint":"abc","label":"Samsung SSD 980","extent":1000204886016,"is_vacant":214748364800,"windows":true,"bitlocker":false,"linux":false,"blank":false,"entire":"","vacant":""}]}'
X
chmod +x "$P"; export LEVEN_INSTALLER_HELPER=$P LEVEN_CHOICE=$T/choice
read -r W H < <(detect '(s=>Math.round(s.width)+" "+Math.round(s.height))(workspace.virtualScreenSize)')
echo "screen $W $H"
LOG=$HOME/record/$NAME-settings.log
setup() { "$BUILD/leven-installer" --setup >>"$LOG" 2>&1 & p=$!; sleep 3; }
S=${SHOT:-setup}
setup; screenshot $S-choice
over "the choice covers the whole screen" equals "$(window)" "0 0 $W $H"
input key_cap enter; sleep 0.8; screenshot $S-language
# Continue is in the panel's bottom right corner
PW=$((W - 48 < 760 ? W - 48 : 760)); R=$((H - 2 * (36 + 2 * (H < 560 ? 12 : 24)))); PH=$((R < 680 ? R : 680))
further() { input click $(((W + PW) / 2 - 100)) $(((H + PH) / 2 - 34)); sleep 0.8; }
further; screenshot $S-destination
input click $((W / 2)) $(((H - PH) / 2 + 170)); sleep 0.5; further; screenshot $S-who
input writeOut jana; input key_cap enter; input writeOut heslo; input key_cap enter; input writeOut heslo; input key_cap enter; sleep 0.8; screenshot $S-summary
kill $p; sleep 0.5
E=$((H < 560 ? 12 : 24))
setup; input click $((E + 70)) $((H - E - 18)); sleep 0.8; screenshot $S-accessibility
input click $((E + 150)) $((H - E - 76)); sleep 0.8; screenshot $S-contrast
input click $((E + 150)) $((H - E - 132)); sleep 3.5; screenshot $S-larger
over "larger text keeps the same program" kill -0 $p
kill $p; sleep 0.5; rm -f "$XDG_CONFIG_HOME/$ID/settings.json"
setup; input click $((W - E - 45)) $((E + 18)); sleep 0.8; screenshot $S-languages
input key_cap down; input key_cap enter; sleep 3.5; screenshot $S-english
over "switching the language keeps the same program" kill -0 $p
kill $p; sleep 0.5
setup; input key_cap tab; input key_cap enter; sleep 1.5
over "trying it ends the setup" bash -c "! kill -0 $p"
over "and says so to the session" grep -q "^try cs_CZ.UTF-8" "$T/choice"
rm -f "$T/choice"
"$BUILD/leven-installer" --setup --install >>"$LOG" 2>&1 & p=$!; sleep 3; screenshot $S-wizard; kill $p
# The session script, with the programs it starts replaced
B=$T/bin; mkdir "$B"
printf '#!/bin/sh\nfor a; do last=$a; done\necho "$last" >%s/ran\necho "try en_US.UTF-8" >"$LEVEN_CHOICE"\n' "$T" >"$B/kwin_wayland"
printf '#!/bin/sh\necho "desktop $LANG $LANGUAGE" >>%s/ran\n' "$T" >"$B/leven-session"
printf '#!/bin/sh\necho "$@" >>%s/keys\n' "$T" >"$B/kwriteconfig6"; chmod +x "$B"/*
sed "s|@BIN@|/nowhere|" "$(dirname "$SCENARIO")/../../apps/installer/session/leven-setup-session.in" >"$T/session"
PATH="$B:$PATH" sh "$T/session"
over "session runs setup and then the desktop in the chosen language" equals "$(cat "$T/ran" | tr '\n' ' ')" "leven-installer --setup desktop en_US.UTF-8 en "
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type' $LOG"
rm -rf "$T"
again
