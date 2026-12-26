# Backups: disk choice, first backup, changes, eject, restore; the disk is faked
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"; STAND_INS=$(find "$BUILD" -name standIns -type f -perm -u+x | head -1); RECORD=$HOME/record
export DISKS_FAKE=$XDG_DATA_HOME/attachedOne DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf"); mkdir -p "$DISKS_FAKE"
"$STAND_INS" UDisks2 >/dev/null 2>&1 & sleep 1
disk() { busctl --address="$DBUS_SYSTEM_BUS_ADDRESS" call org.freedesktop.UDisks2 / org.levenos.Drives "$@" >/dev/null; }
export HOME="$XDG_DATA_HOME/home_place"; D=$HOME/Docs; mkdir -p "$D/Byt" "$HOME/Obrázky"
printf 'XDG_DESKTOP_DIR="%s"\nXDG_DOCUMENTS_DIR="%s"\nXDG_PICTURES_DIR="%s"\n' "$AREA" "$D" "$HOME/Obrázky" > "$XDG_CONFIG_HOME/user-dirs.dirs"
K="$XDG_DATA_HOME/$ID/calendar"; mkdir -p "$K"; echo calendarEvent > "$K/a.ics"
echo smlouva > "$D/Byt/Nájem: 2026?.txt"; for i in $(seq 30); do echo "photo $i" > "$HOME/Obrázky/IMG_$i.jpg"; done
A="$DISKS_FAKE/PHOTOS 2026/Zálohy/$(uname -n)/Aktuální"
status() { gdbus call --session --dest "$ID.Shell" --object-path /Backups --method "$ID.Backups.status" | python3 -c 'import ast,json,sys
d=json.loads(ast.literal_eval(sys.stdin.read())[0]); print(eval(sys.argv[1],{},{"d":d}))' "$1"; }
idleTime() { local i; for i in $(seq 20); do sleep 0.4; [ "$(status 'd["work"]')" = "" ] && break; done; }
kill $shell; wait $shell 2>/dev/null; "$BUILD/leven-shell" >>"$RECORD/$NAME-shell.log" 2>&1 & shell=$!; sleep 2.5
leven-settings backup >>"$RECORD/$NAME-settings.log" 2>&1 & sleep 3; read -r NX NY _ < <(window); screenshot za-bezdisku
say() { gdbus call --session --dest "$ID.Shell" --object-path /Backups --method "$ID.Backups.$@"; }
allSame() { diff -r "$HOME/Obrázky" "$A/Obrázky" && [ "$(cat "$A/Docs/Byt/N"*)" = "$(cat "$D/Byt/N"*)" ]; }
verzi() { find "$A/../Starší verze" -type f 2>/dev/null | wc -l; }
disk status s fat; disk plugIn; sleep 1; screenshot za-fat; n click 1071 175; input key_cap enter; sleep 0.5
over "FAT32 disk cannot be chosen for backups" equals "$(status 'd["is_on"]')" False
disk pullOut; disk status s ok; disk plugIn; sleep 1.2; n click 1071 175; sleep 0.5; screenshot za-query
over "no backup without confirmation" [ ! -e "$A" ]
input key_cap enter; sleep 1; idleTime; sleep 0.6; idleTime; sleep 0.4; screenshot za-done
over "first backup has all files" allSame
over "colon and question mark are written as codes" [ -e "$A/Docs/Byt/Nájem%3A 2026%3F.txt" ]
echo "nová smlouva" > "$D/Byt/Nájem: 2026?.txt"; rm "$HOME/Obrázky/IMG_1.jpg"; n click 1069 157; idleTime
over "change is backed up" allSame; over "and old versions stay" equals "$(verzi)" 2
rm "$HOME"/Obrázky/IMG_1*.jpg "$HOME"/Obrázky/IMG_2*.jpg; echo x > "$D/secret"; chmod 0 "$D/secret"; n click 1069 157; idleTime; sleep 0.4; screenshot za-waiting
over "many deleted files are kept in backup and it asks" equals "$(ls "$A/Obrázky" | wc -l) $(verzi)" "29 2"
over "unread file is not OK" equals "$(status 'd["result"]["isFull"], d["result"]["faults"][0]["reason"]')" "(False, 'Access')"
rm -f "$D/secret"; n click 1090 243; idleTime; sleep 0.5
over "after confirmation moves them to older versions" equals "$(ls "$A/Obrázky" | wc -l) $(verzi)" "8 23"
truncate -s 900M "$HOME/Obrázky/film.mkv"; say backUp false >/dev/null; sleep 0.9; screenshot za-progress
P="$DISKS_FAKE/PHOTOS 2026"; r1=$(say release "$P"); idleTime; r2=$(say release "$P")
over "ejecting stops the backup gracefully and says it is incomplete" equals "$r1 $r2" "('is_running',) ('incomplete',)"
over "and leaves no partial file" bash -c "! find '$P' -name '*.%*' | grep -q ."
rm "$HOME/Obrázky/film.mkv"; say backUp false >/dev/null; idleTime; sleep 0.4
over "calendar events are in the backup by themselves" equals "$(cat "$A/Kalendář/a.ics")" calendarEvent
rm -r "$D/Byt"; rm "$K/a.ics"; echo differs > "$HOME/Obrázky/IMG_3.jpg"; input wheelTurn $((NX+700)) $((NY+500)) 40; sleep 0.8; screenshot za-below; n click 1084 550; idleTime; sleep 0.5; input wheelTurn $((NX+700)) $((NY+500)) 40; sleep 0.8; screenshot za-found; n click 1084 550; sleep 0.6; screenshot za-undoButton
input key_cap enter; sleep 0.8; idleTime; sleep 0.5; screenshot za-wasRolledBack
over "restore returns deleted files with correct names" equals "$(cat "$D/Byt/Nájem: 2026?.txt")" "nová smlouva"
over "restore returns the calendar to its place too" equals "$(cat "$K/a.ics")" calendarEvent
over "and does not overwrite what is on the computer" equals "$(cat "$HOME/Obrázky/IMG_3.jpg" "$HOME/Obrázky/IMG_3 (ze zálohy).jpg" | tr '\n' ' ')" "differs photo 3 "
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|FINAL' $RECORD/$NAME-settings.log $RECORD/$NAME-shell.log"
