#!/bin/bash
# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Account service test with a real Samba server and GVfs. Arg: folder with leven-accounts
here=$(dirname "$(realpath "$0")")
if [ -z "$INSIDE" ]; then
    B=$(cd "$1" && pwd) D=$(mktemp -d)
    export B D INSIDE=1 LEVEN_TRIAL_ZT_HELPER=$B/leven-zerotier HOME=$D/home XDG_RUNTIME_DIR=$D/run
    export XDG_DATA_HOME=$HOME/.local/share XDG_CONFIG_HOME=$HOME/.config XDG_CACHE_HOME=$HOME/.cache
    mkdir -p "$XDG_DATA_HOME/dbus-1/services" "$XDG_CONFIG_HOME" "$XDG_RUNTIME_DIR"; chmod 700 "$XDG_RUNTIME_DIR"
    ID=${PROJECT_ID:-org.levenos}
    printf '[D-BUS Service]\nName=%s.Accounts\nExec=%s\n' "$ID" "$B/leven-accounts" >"$XDG_DATA_HOME/dbus-1/services/accounts.service"
    dbus-run-session -- bash "$here/trial-accounts.sh"; v=$?
    # Never delete through a mounted share
    fusermount3 -uz "$XDG_RUNTIME_DIR/gvfs" 2>/dev/null; rm -rf --one-file-system "$D"; exit $v
fi

R=${PROJECT_ID:-org.levenos}.Accounts errorCount=0
ok() { if [ "$1" = 0 ]; then echo "OK    $2"; else echo "FAIL $2"; errorCount=$((errorCount + 1)); fi; }
# Calls a method and evaluates a Python expression over the answer "d"
ask() { local expression=$1 method=$2; shift 2
    busctl --user --timeout=120 --json=short call "$R" /Accounts "$R" "$method" "$@" | python3 -c 'import json,sys; d=json.loads(json.load(sys.stdin)["data"][0]); print(eval(sys.argv[1]))' "$expression"; }

. "$here/accounts-server.sh"
start_zima "$D"; ok $? "test server knows the person"
dbus-update-activation-environment LEVEN_TRIAL_SCAN LEVEN_TRIAL_SMB_PORT LEVEN_TRIAL_ZT_ROOT LEVEN_TRIAL_ZT_HELPER
S=$D/smb
/usr/libexec/gvfsd >"$D/gvfsd.log" 2>&1 & G=$!
sleep 1

[ "$(ask '[f["address"] for f in d["ok"]]' Search s zimaos)" = "['$Z']" ]; ok $? "search finds the server"
[ "$(ask 'd["error"]' Add ssss zimaos "$Z" "$USER" wrong)" = wrong_password ]; ok $? "wrong password is refused"
[ "$(ask 'd["ok"]["name"]' Add ssss zimaos "$Z" "$USER" 'right password')" = "Domácí ZimaCube" ]; ok $? "account is added under the server's name"
[ "$(ask 'sorted(a["name"] for a in d["ok"][0]["drives"])' List)" = "['Photos', 'ZimaOS-HD']" ]; ok $? "only the person's drives are listed"
HD=$(ask '[x["path"] for x in d["ok"][0]["drives"] if x["name"]=="ZimaOS-HD"][0]' List)
[ -n "$HD" ] && [ "$(cat "$HD/note.txt" 2>/dev/null)" = "on the server" ]; ok $? "the drive is an ordinary folder: $HD"
grep -q "right password" "$XDG_CONFIG_HOME"/*/accounts.json; [ $? = 1 ]; ok $? "password is not in the settings file"
grep -q "^stored zimaos:$USER@$Z" "$D/wallet.log"; ok $? "password went to the wallet"
ID=zimaos:$USER@$Z
ask 'd["ok"]' SetDrive ssb "$ID" Photos false >/dev/null
[ "$(gio mount -l | grep -ci 'photos')" = 0 ]; ok $? "a drive can be switched off"
# As after signing in to the computer: nothing mounted, password only in the wallet
gio mount -u "smb://$USER@127.0.0.1:$LEVEN_TRIAL_SMB_PORT/ZimaOS-HD"
ask 'd["ok"]' ConnectAll >/dev/null
# The FUSE bridge may fail the first read after a reconnect
for _ in $(seq 20); do cat "$HD/note.txt" >/dev/null 2>&1 && break; sleep 0.2; done
[ "$(cat "$HD/note.txt" 2>/dev/null)" = "on the server" ]; ok $? "drives come back without asking"
[ "$(ask 'd["ok"]' Remove s "$ID")" = None ] && [ "$(ask 'len(d["ok"])' List)" = 0 ]; ok $? "account is removed"
[ ! -e "$HD/note.txt" ]; ok $? "its drive is disconnected"

# By Remote ID, through the helper and a stand-in ZeroTier
C=$LEVEN_TRIAL_ZT_ROOT/calls NW=1234567890abcdef
[ "$(ask 'd["error"]' Add ssss zimaos $NW "$USER" wrong)" = wrong_password ] && [ ! -e "$LEVEN_TRIAL_ZT_ROOT/joined" ]; ok $? "a wrong password leaves the network again"
[ "$(ask 'd["ok"]["network"]' Add ssss zimaos $NW "$USER" 'right password')" = $NW ]; ok $? "account is added by ID"
grep -q "set $NW allowDNS=0" "$C" && grep -q "set $NW allowDefault=0" "$C" && grep -q "zone=drop --change-interface=ztstandin" "$C"; ok $? "the network gets no internet, names or incoming connections"
[ "$(ask 'd["ok"]' Remove s "zimaos:$USER@$NW")" = None ] && grep -q "leave $NW" "$C" && grep -q "systemctl disable --now" "$C"; ok $? "removing the account leaves the network and stops ZeroTier"
[ "$("$LEVEN_TRIAL_ZT_HELPER" join '../etc')" = '{"error":"bad_input"}' ]; ok $? "the helper takes only a network number"

gio mount -u "smb://$USER@127.0.0.1:$LEVEN_TRIAL_SMB_PORT/" 2>/dev/null
[ $errorCount = 0 ] || { tail -n 5 "$S/smbd.log" "$D/gvfsd.log" "$D/wallet.log" "$S/pdbedit.log"; }
kill $SERVERS $G 2>/dev/null
exit $((errorCount > 0))
