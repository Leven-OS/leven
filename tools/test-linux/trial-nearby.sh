#!/bin/bash
# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# "Everyone" mode against the official LocalSend client over a virtual network.
# Args: folder with leven-devices, path to localsend-cli (github.com/localsend/localsend releases)
if [ -z "$INSIDE" ]; then
    B=$(cd "$1" && pwd) CLI=$(realpath "$2") D=$(mktemp -d)
    export B CLI D INSIDE=1
    # A private user and network namespace: nothing reaches a real network
    unshare -rn --pid --fork --kill-child --mount-proc bash "$(realpath "$0")"; v=$?
    rm -rf "$D"; exit $v
fi
if [ "$INSIDE" = 1 ]; then
    ip link set lo up
    unshare -n sleep 600 & export OTHER=$!; sleep 0.3
    ip link add here type veth peer name there
    ip link set there netns $OTHER
    ip addr add 10.77.0.1/24 dev here; ip link set here up; ip route add default dev here
    nsenter -t $OTHER -n bash -c 'ip link set lo up; ip addr add 10.77.0.2/24 dev there; ip link set there up; ip route add default dev there'
    export HOME=$D/home XDG_RUNTIME_DIR=$D/run INSIDE=2
    export XDG_DATA_HOME=$HOME/.local/share XDG_CONFIG_HOME=$HOME/.config
    mkdir -p "$HOME/Stažené" "$XDG_CONFIG_HOME" "$XDG_RUNTIME_DIR"; chmod 700 "$XDG_RUNTIME_DIR"
    echo 'XDG_DOWNLOAD_DIR="$HOME/Stažené"' > "$XDG_CONFIG_HOME/user-dirs.dirs"
    dbus-run-session -- bash "$(realpath "$0")"; v=$?
    kill $OTHER; exit $v
fi
ID=${PROJECT_ID:-org.levenos} R=${PROJECT_ID:-org.levenos}.Devices S=$HOME/Stažené errorCount=0
ok() { if [ "$1" = 0 ]; then echo "OK    $2"; else echo "FAIL $2"; errorCount=$((errorCount + 1)); fi; }
invoke() { gdbus call --session --dest "$R" --object-path /Devices --method "$R.$1" "${@:2}" 2>&1; }
json() { busctl --user --json=short call "$R" /Devices "$R" status | python3 -c 'import json,sys; d=json.loads(json.load(sys.stdin)["data"][0]); print(eval(sys.argv[1]))' "$1" 2>/dev/null; }
until_is() { for _ in $(seq 100); do [ "$(json "$1")" = "$2" ] && return; sleep 0.2; done; echo "   $1 is $(json "$1"), expected $2"; return 1; }
there() { nsenter -t $OTHER -n env HOME="$D/other" XDG_CONFIG_HOME="$D/other/config" XDG_DATA_HOME="$D/other/data" LOCALSEND_ALIAS="Phone Petr" "$@"; }
listening() { ss -Hlnt 'sport = :53317' | grep -q .; }
# offered: waits for the question and prints its id
offered() { until_is 'bool(d["offer"])' True >&2 && json 'd["offer"]["id"]'; }
answer() { invoke answer "$1" "$2" >/dev/null; }

mkdir -p "$D/other/in" "$D/f"
head -c 30000000 /dev/urandom > "$D/f/video.mp4"; head -c 200000 /dev/urandom > "$D/f/photo.jpg"
"$B/leven-devices" 2>"$D/service.txt" & P=$!; sleep 1
[ "$(json 'd["everyone"], d["ports"]')" = "(False, [])" ]; ok $? "off by default, no port"
! listening; ok $? "nothing listens"
invoke everyone true >/dev/null
[ "$(json 'd["everyone"], 53317 in d["ports"]')" = "(True, True)" ] && listening; ok $? "Everyone opens the port"
if [ -x "$B/leven-phone-protection" ]; then
    [ "$("$B/leven-phone-protection" "$B/leven-devices" | tr ' ' '\n' | sort | xargs)" = "53317 53317/tcp" ]; ok $? "the firewall helper finds UDP and TCP"
fi

echo "--- receiving from the official client"
there timeout 90 "$CLI" send --to 10.77.0.1 "$D/f/photo.jpg" "$D/f/video.mp4" >"$D/send.txt" 2>&1 & C=$!
id=$(offered); ok $? "a question appears"
[ "$(json 'd["offer"]["name"], len(d["offer"]["files"]), d["offer"]["size"]')" = "('Phone Petr', 2, 30200000)" ]; ok $? "who, how many, how big"
[ -z "$(ls -A "$S")" ]; ok $? "nothing on disk before Yes"
answer "$id" true; wait $C; ok $? "the client reports success"
cmp -s "$D/f/photo.jpg" "$S/photo.jpg" && cmp -s "$D/f/video.mp4" "$S/video.mp4"; ok $? "both files arrive whole"
[ ! -x "$S/photo.jpg" ] && [ -z "$(ls -A "$S" | grep "\.part$")" ]; ok $? "not executable, no parts left"
until_is 'sum(len(v.get("files", [])) for v in d["things"])' 2; ok $? "they show up as received"

there timeout 90 "$CLI" send --to 10.77.0.1 "$D/f/photo.jpg" >"$D/refused.txt" 2>&1 & C=$!
answer "$(offered)" false; ! wait $C; ok $? "a refusal reaches the client"
[ "$(ls "$S" | wc -l)" = 2 ]; ok $? "and saves nothing"

there timeout 90 "$CLI" send --to 10.77.0.1 --text "tajné heslo" >"$D/text.txt" 2>&1 & C=$!
id=$(offered); [ "$(json 'd["offer"]["is_text"], "heslo" in str(d)')" = "(True, False)" ]; ok $? "a message is not shown before Yes"
answer "$id" true; wait $C; ok $? "the message is delivered"
until_is '[v["text"] for v in d["things"] if v["kind"] == "text"]' "['tajné heslo']"; ok $? "and is here"

there timeout 90 "$CLI" send --to 10.77.0.1 "$D/f/video.mp4" >/dev/null 2>&1 & C=$!
offered >/dev/null; pkill -INT -P $C; kill -INT $C; wait $C 2>/dev/null
until_is 'd["offer"]' None && until_is 'any(v["kind"] == "missed" for v in d["things"])' True; ok $? "a sender giving up closes the question and leaves a note"

there timeout 90 "$CLI" send --to "$(json 'd["name"]')" "$D/f/photo.jpg" >"$D/byname.txt" 2>&1 & C=$!
answer "$(offered)" true; wait $C; ok $? "the client finds us by name (multicast)"

echo "--- sending to the official client"
# Its interactive receiving needs a keyboard: a pseudo terminal presses the keys
cat > "$D/keys.py" <<'P'
import os, pty, select, sys, time
pid, fd = pty.fork()
if pid == 0:
    os.environ["LOCALSEND_DESTINATION"] = os.environ["D"] + "/other/in"
    os.execv(os.environ["CLI"], ["localsend-cli"])
seen = b""
answers = os.environ["D"] + "/answer"
while True:
    if select.select([fd], [], [], 0.2)[0]:
        try:
            chunk = os.read(fd, 4096)
        except OSError:
            break
        seen += chunk
        with open(os.environ["D"] + "/receiver.txt", "ab") as f:
            f.write(chunk)
    if os.path.exists(answers):
        os.write(fd, open(answers, "rb").read())
        os.remove(answers)
P
there timeout 200 python3 "$D/keys.py" >/dev/null 2>&1 & K=$!
# Earlier sending runs are still listed, so wait for the receiving one itself
for _ in $(seq 100); do there ss -Hlnt 'sport = :53317' | grep -q . && break; sleep 0.2; done; sleep 2
until_is '[z["name"] for z in d["nearby"]]' "['Phone Petr']"; ok $? "the other device appears as a target"
to=$(json 'd["nearby"][0]["id"]')
# asked: waits for the client to show its question
asked() { local before=$1; for _ in $(seq 100); do [ "$(grep -ac 'Accept?' "$D/receiver.txt" 2>/dev/null)" -gt "$before" ] && return; sleep 0.2; done; return 1; }
invoke send "$to" "['$D/f/photo.jpg', '$D/f/video.mp4']" >/dev/null
asked 0; ok $? "the client asks its person"
[ "$(json 'd["outgoing"][0]["status"]')" = asking ]; ok $? "we wait for their answer"
printf y > "$D/answer"
until_is 'len(d["outgoing"])' 0; ok $? "sending finishes"
cmp -s "$D/f/photo.jpg" "$D/other/in/photo.jpg" && cmp -s "$D/f/video.mp4" "$D/other/in/video.mp4"; ok $? "both files arrive whole at the client"

invoke send "$to" "['$D/f/photo.jpg']" >/dev/null; asked 1; printf n > "$D/answer"
until_is '[o["reason"] for o in d["outgoing"]]' "['declined']"; ok $? "their refusal is reported"
invoke is_handled "uint64 $(json 'd["outgoing"][0]["id"]')" >/dev/null

invoke sendText "$to" "pozdrav z počítače" >/dev/null
until_is 'len(d["outgoing"])' 0 && grep -aq "pozdrav z počítače" "$D/receiver.txt"; ok $? "a message reaches the client"

echo "--- turning off"
invoke everyone false >/dev/null
! listening && [ "$(json 'd["everyone"], d["nearby"], d["ports"]')" = "(False, [], [])" ]; ok $? "off: no port, no devices"
# Its receiver would otherwise keep the port and fail the client for the wrong reason
kill $K; pkill -x localsend-cli; for _ in $(seq 50); do there ss -Hlnt 'sport = :53317' | grep -q . || break; sleep 0.2; done
there timeout 30 "$CLI" send --to 10.77.0.1 "$D/f/photo.jpg" >"$D/off.txt" 2>&1; v=$?
[ $v != 0 ] && ! grep -q "Address already in use" "$D/off.txt"; ok $? "the client cannot send any more"
invoke everyone true >/dev/null; kill -9 $P; wait $P 2>/dev/null; "$B/leven-devices" 2>>"$D/service.txt" & P=$!; sleep 1.5
listening && [ "$(json 'd["everyone"]')" = True ]; ok $? "the choice survives a crash of the service"
! grep -qE "tajné|pozdrav" "$D/service.txt"; ok $? "content is not in logs"
awk '/^Pss:/{exit !($2 < 40000)}' /proc/$P/smaps_rollup; ok $? "memory below 40 MB ($(awk '/^Pss:/{print int($2/1024)}' /proc/$P/smaps_rollup) MB)"
invoke turn_on false >/dev/null; wait $P; ok $? "turned off altogether, the service exits"
kill $K 2>/dev/null
if [ $errorCount != 0 ]; then
    echo "--- service"; tail -20 "$D/service.txt"
    for f in send refused text byname; do echo "--- $f"; tail -5 "$D/$f.txt"; done
    echo "--- receiver"; tail -c 1500 "$D/receiver.txt"
fi
exit $((errorCount > 0))
