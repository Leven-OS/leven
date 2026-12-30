#!/bin/bash
# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Phone service test. Arg: folder with service and phone; examples/phone.rs plays the phone
if [ -z "$INSIDE" ]; then
    B=$(cd "$1" && pwd) D=$(mktemp -d)
    export LEVEN_TRIAL_IDLE_TIME=2000 B D INSIDE=1 HOME=$D/home_place XDG_RUNTIME_DIR=$D/run
    export XDG_DATA_HOME=$HOME/.local/share XDG_CONFIG_HOME=$HOME/.config
    mkdir -p "$HOME/Stažené" "$XDG_CONFIG_HOME" "$XDG_RUNTIME_DIR"; chmod 700 "$XDG_RUNTIME_DIR"
    echo 'XDG_DOWNLOAD_DIR="$HOME/Stažené"' > "$XDG_CONFIG_HOME/user-dirs.dirs"
    mkdir -p "$XDG_DATA_HOME/dbus-1/services"
    printf '[D-BUS Service]\nName=%s.Devices\nExec=%s\n' "${PROJECT_ID:-org.levenos}" "$B/leven-devices" > "$XDG_DATA_HOME/dbus-1/services/devices.service"
    dbus-run-session -- bash "$(realpath "$0")"; v=$?
    rm -rf "$D"; exit $v
fi
ID=${PROJECT_ID:-org.levenos} R=${PROJECT_ID:-org.levenos}.Devices S=$HOME/Stažené errorCount=0
ok() { if [ "$1" = 0 ]; then echo "OK    $2"; else echo "FAIL $2"; errorCount=$((errorCount + 1)); fi; }
invoke() { gdbus call --session --dest "$R" --object-path /Devices --method "$R.$1" "${@:2}" 2>&1; }
# gdbus wraps the content and escapes non-ASCII, busctl returns clean JSON
json() { busctl --user --json=short call "$R" /Devices "$R" "$1" | python3 -c 'import json,sys; d=json.loads(json.load(sys.stdin)["data"][0]); print(eval(sys.argv[1]))' "$2" 2>/dev/null; }
release() { is_vacant; "$B/leven-devices" 2>>"$D/service.txt" & P=$!; for _ in $(seq 50); do gdbus call --session --dest org.freedesktop.DBus --object-path / --method org.freedesktop.DBus.NameHasOwner "$R" | grep -q true && return; sleep 0.1; done; }
phone() { timeout 40 "$B/phone" "$D/phone" "$@"; }

# A bus-started service also exits after 2 s, the name is freed only then
is_vacant() { for _ in $(seq 60); do gdbus call --session --dest org.freedesktop.DBus --object-path / --method org.freedesktop.DBus.NameHasOwner "$R" | grep -q false && return; sleep 0.1; done; }
release
[ "$(json status 'd["is_on"], d["is_running"], len(d["devices"])')" = "(True, False, 0)" ]; ok $? "network does not run without a phone"
wait $P; ok $? "exits by itself without work"
release
gdbus monitor --session --dest "$R" > "$D/signalList.txt" & M=$!
CODE=$(json code 'd["text"]')
[ "${CODE:0:4}" = "zc1-" ]; ok $? "pairing code exists"
phone pair "$CODE" >/dev/null; ok $? "phone connects"
sleep 0.5
[ "$(json status 'd["devices"][0]["name"]')" = "Phone Jana" ]; ok $? "phone je v seznamu"
grep -q 'is_attached.*Phone Jana' "$D/signalList.txt"; ok $? "desktop learns about it"
[ "$("$B/leven-phone-protection" "$B/leven-devices" | tr ' ' '\n' | sed 's,/tcp,,' | sort -nu | xargs)" = "$(json status '" ".join(map(str,d["ports"]))')" ]; ok $? "protection helper finds exactly its ports"
[ -z "$("$B/leven-phone-protection" /usr/bin/python3)" ]; ok $? "and opens nothing for another program"
"$B/leven-devices" 2>&1 | grep -q "already running"; ok $? "second copy does not start"
kill -0 $P; ok $? "service stays with a connected phone"
phone zvon >/dev/null 2>&1; [ $? != 0 ]; ok $? "phone cannot do what we did not allow"

mkdir -p "$D/f"; for n in 1 2 3; do head -c 200000 /dev/urandom > "$D/f/photo$n.jpg"; done
printf '#!/bin/sh\n' > "$D/f/picture.png"; chmod 755 "$D/f/picture.png"
phone file "$D"/f/photo?.jpg >/dev/null; sleep 2.5
cmp -s "$D/f/photo2.jpg" "$S/photo2.jpg"; ok $? "photo lies whole in Downloads"
[ "$(json status 'len(d["things"]), len(d["things"][0]["files"])')" = "(1, 3)" ]; ok $? "three photos are one item"
[ "$(grep -c '\.arrived' "$D/signalList.txt")" = 1 ]; ok $? "and one notification"
sleep 3; phone file "$D/f/picture.png" "$D/f/photo1.jpg" >/dev/null; sleep 2.5
[ "$(json status 'd["things"][1]["files"][0]["program"], d["things"][1]["files"][1]["program"]')" = "(True, False)" ]; ok $? "program disguised as image is detected"
[ ! -x "$S/picture.png" ]; ok $? "and cannot be run"
[ "$(ls "$S" | grep -c photo1)" = 2 ] && cmp -s "$D/f/photo1.jpg" "$S/photo1.jpg"; ok $? "same name overwrites nothing"
phone text "tajné heslo" >/dev/null; phone text "https://example.com/a" >/dev/null; sleep 0.5
[ "$(json status '[v["kind"] for v in d["things"]][2:]')" = "['text', 'link']" ]; ok $? "text and link are told apart"
[ "$(stat -c %a "$XDG_DATA_HOME/$ID/devices/status.json" "$XDG_DATA_HOME/$ID/devices" | tr '\n' ' ')" = "600 700 " ]; ok $? "a stranger cannot read it"
! grep -q "tajné" "$D/service.txt"; ok $? "content is not in logs"

kill -9 $P; wait $P 2>/dev/null; : > "$D/signalList.txt"; release
sleep 1.5; [ -n "$("$B/leven-phone-protection" "$B/leven-devices")" ] && grep -q '\.changed' "$D/signalList.txt"; ok $? "after crash starts and reports by itself even if nobody asks"
[ "$(json status 'd["is_running"], len(d["devices"]), len(d["things"])')" = "(True, 1, 4)" ]; ok $? "nothing lost after crash"
phone text "po pádu" >/dev/null; ok $? "and the phone gets through again"
sleep 0.3; invoke is_handled "uint64 $(json status 'd["things"][0]["id"]')" >/dev/null
[ "$(json status 'len(d["things"])')" = 4 ]; ok $? "handled ones disappear"
awk '/^Pss:/{exit !($2 < 40000)}' /proc/$P/smaps_rollup; ok $? "paměť pod 40 MB ($(awk '/^Pss:/{print int($2/1024)}' /proc/$P/smaps_rollup) MB)"
# The other direction; the listen command keeps the phone on
T=$(json status 'd["devices"][0]["id"]'); mkdir -p "$D/f/Dovolená"; echo more > "$D/f/Dovolená/a.txt"
phone listen 6 >/dev/null & sleep 1.5
busctl --user call "$R" /Devices "$R" send sas "$T" 2 "$D/f/photo1.jpg" "$D/f/Dovolená" >/dev/null; wait $!
cmp -s "$D/f/photo1.jpg" "$D/phone/received/photo1.jpg"; ok $? "file arrives at the phone"
python3 -c 'import sys,zipfile; sys.exit(zipfile.ZipFile(sys.argv[1]).read("Dovolená/a.txt")!=b"more\n")' "$D/phone/received/Dovolená.zip"; ok $? "folder arrives as ZIP"
[ -z "$(ls "$XDG_DATA_HOME/$ID/devices/baleni" 2>/dev/null)" ]; ok $? "nothing left after packing"
[ "$(json status 'len(d["outgoing"])')" = 0 ]; ok $? "sent ones leave the queue"
busctl --user call "$R" /Devices "$R" send sas "$T" 1 "$D/f/photo2.jpg" >/dev/null; cp "$D/f/photo3.jpg" "$D/f/willVanish.jpg"
busctl --user call "$R" /Devices "$R" send sas "$T" 1 "$D/f/willVanish.jpg" >/dev/null; rm "$D/f/willVanish.jpg"
for _ in $(seq 40); do [ "$(json status 'd["outgoing"][0]["status"], d["outgoing"][1]["status"]')" = "('waiting', 'error')" ] && break; sleep 0.5; done
[ "$(json status 'd["outgoing"][0]["status"], d["outgoing"][1]["reason"]')" = "('waiting', 'disappeared')" ]; ok $? "powered off phone waits, missing file is reported"
kill -9 $P; wait $P 2>/dev/null; release; json status 1 >/dev/null
phone listen 9 >/dev/null; cmp -s "$D/f/photo2.jpg" "$D/phone/received/photo2.jpg"; ok $? "arrives after phone is on, even after service crash"
busctl --user call "$R" /Devices "$R" sendText ss "$T" "cekajici" >/dev/null; sleep 0.3
invoke is_handled "uint64 $(json status '[o["id"] for o in d["outgoing"] if o["text"]][0]')" >/dev/null; [ "$(json status '[o for o in d["outgoing"] if o["text"]]')" = "[]" ]; ok $? "waiting one can be cancelled"
invoke sendText "$T" "" | grep -q parametr; ok $? "empty text is rejected"
invoke turn_on false >/dev/null; [ "$(json status 'd["is_on"], d["is_running"]')" = "(False, False)" ]; ok $? "can be turned off and it shows right away"
wait $P; ok $? "turned off one exits, so no open port"
phone text "is_off" >/dev/null 2>&1; [ $? != 0 ]; ok $? "turned off computer accepts nothing"
release; invoke code | grep -q "is_off"; ok $? "turned off one gives no code"
wait $P
release; invoke turn_on true >/dev/null; [ "$(json status 'd["is_running"]')" = True ]; ok $? "zapne se zase"
invoke remove "$(json status 'd["devices"][0]["id"]')" >/dev/null
wait $P; [ ! -e "$XDG_DATA_HOME/$ID/devices/paired" ]; ok $? "service ends after removing the last phone"
release; [ "$(json status 'len(d["devices"])')" = 0 ]; ok $? "phone can be removed"
phone text "cizí" >/dev/null 2>&1; [ $? != 0 ]; ok $? "removed one sends nothing anymore"
wait $P 2>/dev/null

# Family on a home server; examples/phone.rs plays the server and the second device
"$B/phone" "$D/server" server 60 > "$D/codes.txt" 2>/dev/null & W=$!
for _ in $(seq 40); do [ "$(wc -l < "$D/codes.txt")" = 3 ] && break; sleep 0.2; done; mapfile -t K < "$D/codes.txt"
release
invoke attachCode "něco jiného" | grep -q 'Failure: code'; ok $? "non-code is rejected"
invoke attachCode "$(echo "${K[0]}" | fold -w 40)" | grep -q "Novákovi"; ok $? "server code connects the computer, even wrapped"
[ "$(json status 'd["household"]["label"], bool(d["household"]["person"])')" = "('Novákovi', True)" ]; ok $? "family is visible"
[ -e "$XDG_DATA_HOME/$ID/devices/paired" ]; ok $? "and the service starts after login even without a paired phone"
invoke attachCode "${K[0]}" | grep -q "is_not_valid"; ok $? "used code does not work twice"
PHONE_LABEL="Tablet Jany" timeout 40 "$B/phone" "$D/jana" input "${K[1]}" >/dev/null; sleep 1.5
[ "$(json status '[(z["name"], z["household"], z["mine"], z["person"]) for z in d["devices"]]')" = "[('Tablet Jany', True, False, 'Jana')]" ]; ok $? "new family device shows by itself"
echo "od Jany" > "$D/f/jana.txt"; timeout 40 "$B/phone" "$D/jana" file "$D/f/jana.txt" >/dev/null 2>&1; sleep 2
cmp -s "$D/f/jana.txt" "$S/jana.txt"; ok $? "and can send a file"
kill $W; wait $W 2>/dev/null
invoke leave_now >/dev/null; wait $P; [ ! -e "$XDG_DATA_HOME/$ID/devices/paired" ]; ok $? "can disconnect even with server off"
release; [ "$(json status 'd["household"], len(d["devices"])')" = "(None, 0)" ]; ok $? "nobody left after disconnect"
invoke attachCode "${K[2]}" | grep -q "unavailable"; ok $? "server being off is detected"
PHONE_LABEL="Notebook" "$B/phone" "$D/pc" code 25 > "$D/code2.txt" 2>/dev/null & W=$!; sleep 1.5
invoke attachCode "$(cat "$D/code2.txt")" | grep -q "Notebook"; ok $? "code of another computer links two computers"
kill $W; kill $P $M 2>/dev/null; wait $P 2>/dev/null
[ $errorCount = 0 ] || { echo "--- service log"; tail -20 "$D/service.txt"; }
exit $((errorCount > 0))
