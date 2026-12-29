# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Stand-in ZimaOS and ZeroTier for tests, sourced. Sets Z (web address) and SERVERS (processes to stop)
# start_zima <folder>; the person is $USER with password "right password"
# Fake system for the ZeroTier helper: any ID joins, commands are written to <folder>/zt/calls
stand_in_zerotier() {
    local Z=$1/zt
    mkdir -p "$Z/usr/sbin" "$Z/usr/bin"
    cat >"$Z/usr/sbin/zerotier-cli" <<'C'
#!/bin/bash
S=$(dirname "$0")/../..
echo "zerotier-cli $*" >>"$S/calls"
case "$*" in
  "-j listnetworks")
    if [ -f "$S/joined" ]; then printf '[{"nwid":"%s","status":"OK","assignedAddresses":["10.147.20.7/24"],"portDeviceName":"ztstandin"}]\n' "$(cat "$S/joined")"
    else echo '[]'; fi ;;
  "join "*) echo "$2" >"$S/joined" ;;
  "leave "*) rm -f "$S/joined" ;;
esac
C
    printf '#!/bin/bash\necho "systemctl $*" >>"$(dirname "$0")/../../calls"\n[ "$1" != is-enabled ]\n' >"$Z/usr/bin/systemctl"
    printf '#!/bin/bash\necho "firewall-cmd $*" >>"$(dirname "$0")/../../calls"\n' >"$Z/usr/bin/firewall-cmd"
    chmod +x "$Z/usr/sbin/zerotier-cli" "$Z/usr/bin/systemctl" "$Z/usr/bin/firewall-cmd"
    export LEVEN_TRIAL_ZT_ROOT=$Z
}

start_zima() {
    local here S=$1/smb
    here=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
    export LEVEN_TRIAL_SMB_PORT=$((20000 + RANDOM % 20000))
    mkdir -p "$S"/{private,state,lock,cache,pid,ncalrpc,hd,photos,other}
    printf 'on the server\n' >"$S/hd/note.txt"
    mkdir -p "$S/hd/Documents" "$S/hd/Movies" "$S/hd/Backups"
    cat >"$S/smb.conf" <<C
[global]
  server role = standalone server
  smb ports = $LEVEN_TRIAL_SMB_PORT
  bind interfaces only = yes
  interfaces = lo
  disable netbios = yes
  map to guest = never
  passdb backend = tdbsam:$S/private/passdb.tdb
  private dir = $S/private
  state directory = $S/state
  lock directory = $S/lock
  cache directory = $S/cache
  pid directory = $S/pid
  ncalrpc dir = $S/ncalrpc
  log file = $S/log
  load printers = no
[ZimaOS-HD]
  path = $S/hd
  valid users = $USER
  read only = no
[Photos]
  path = $S/photos
  valid users = $USER
[Somebody else]
  path = $S/other
  valid users = nobody
C
    printf 'right password\nright password\n' | /usr/bin/pdbedit -s "$S/smb.conf" -a -t -u "$USER" >"$S/pdbedit.log" 2>&1 || return 1
    python3 "$here/trial-accounts.py" zima >"$1/zima.port" 2>"$1/zima.log" & SERVERS=$!
    /usr/sbin/smbd -s "$S/smb.conf" -F --no-process-group >"$S/smbd.log" 2>&1 & SERVERS="$SERVERS $!"
    python3 "$here/trial-accounts.py" wallet >"$1/wallet.log" 2>&1 & SERVERS="$SERVERS $!"
    for _ in $(seq 50); do [ -s "$1/zima.port" ] && grep -q ready "$1/wallet.log" && break; sleep 0.1; done
    Z=127.0.0.1:$(cat "$1/zima.port")
    export LEVEN_TRIAL_SCAN="$Z,127.0.0.1:1"
    stand_in_zerotier "$1"
}
