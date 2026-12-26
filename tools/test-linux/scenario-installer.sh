# Installer over a fake helper, no disks touched: beside Windows, whole disk, error
P=/tmp/helper-$NAME; D=/tmp/drives-$NAME.json; Z=/tmp/assignment-$NAME.json
cat >"$P" <<X
#!/bin/bash
[ "\$1" = drives ] && { cat "$D"; exit; }
cat >"$Z"; echo '{"ratio":0.3,"step":"duplicate"}'; sleep 3
[ -e "$P.error" ] && { echo '{"error":"disk-differs-linux"}'; exit 1; }
echo '{"ratio":1,"step":"done"}'
X
chmod +x "$P"
W='{"id":"/dev/nvme0n1","fingerprint":"abc","label":"Samsung SSD 980","extent":1000204886016,"is_vacant":214748364800,"windows":true,"bitlocker":true,"linux":false,"blank":false,"entire":"","vacant":""}'
E='{"id":"/dev/sda","label":"WDC WD10EZEX","extent":500107862016,"is_vacant":500105249280,"windows":false,"bitlocker":false,"linux":false,"blank":true,"entire":"","vacant":"blank"}'
echo "{\"uefi\":true,\"drives\":[$W,$E]}" >"$D"
installer() { LEVEN_INSTALLER_HELPER="$P" "$BUILD/leven-installer" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 2.5; read -r X Y W V < <(window); echo "window $X $Y $W $V"; }
s() { input click $((X+$1)) $((Y+$2)); sleep 0.6; }
further() { s $((W-100)) $((V-34)); }
ma() { python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); sys.exit(not eval(sys.argv[2]))' "$Z" "$1"; }
installer; screenshot in-language
selection() { s $((W-150)) $1; sleep 0.4; screenshot in-list-$1; input writeOut "$2"; sleep 0.4; input key_cap enter; sleep 0.8; }
selection 271 ceske; s $((W-150)) 331; input writeOut 2345; screenshot in-keyboard
further; screenshot in-destination
further; screenshot in-bezvolby
s $((W/2)) 170; screenshot in-beside; further; screenshot in-who
input writeOut jana; input key_cap enter; input writeOut heslo; input key_cap enter; input writeOut heslo; screenshot in-vyplneno; input key_cap enter; sleep 0.6; screenshot in-summary
further; sleep 0.5; over "without the BitLocker key nothing starts" [ ! -e "$Z" ]
s 638 338; further; sleep 0.8; screenshot in-is_running
over "the disk with Windows and free space got selected" ma 'd["disk"]=="/dev/nvme0n1" and d["method"]=="vacant" and d["fingerprint"]=="abc"'
over "account, computer and password arrived" ma 'd["account"]=="jana" and d["computer"]=="jana-pc" and d["secret"]=="heslo" and d["timezone"] and d["keyboard"]==["cz"]'
s 696 20; over "the window cannot be closed while writing" here -x leven-installer
sleep 3; screenshot in-done; closeHere -x leven-installer; sleep 0.5
# Whole disk with Windows: needs backup confirmation, an error offers a retry
rm "$Z"; touch "$P.error"; installer; further
s $((W/2)) 230; further; input writeOut mail; input key_cap enter; input writeOut heslo; input key_cap enter; input writeOut heslo; input key_cap enter; sleep 0.6; screenshot in-eraseAfter
further; sleep 0.5; over "without confirming a backup nothing is erased" [ ! -e "$Z" ]
s 638 338; further; sleep 0.8; over "with confirmation yes, and the taken name was adjusted" ma 'd["method"]=="entire" and d["account"]=="mail1"'
sleep 3; screenshot in-error; s $((W/2)) $((V/2+101)); sleep 0.6; screenshot in-again
closeHere -x leven-installer; sleep 0.4
echo '{"uefi":true,"drives":[{"id":"/dev/sda","label":"Kingston","extent":32000000000,"is_vacant":0,"windows":false,"bitlocker":false,"linux":false,"blank":false,"entire":"small_calendar","vacant":"low-spots"},{"id":"/dev/sdb","label":"WDC","extent":500107862016,"is_vacant":0,"windows":true,"bitlocker":false,"linux":false,"blank":false,"entire":"","vacant":"low-spots"}]}' >"$D"
installer; further; screenshot in-unavailable; closeHere -x leven-installer
echo '{"uefi":true,"drives":[]}' >"$D"; installer; further; screenshot in-none; closeHere -x leven-installer
# Laptop on battery: needs confirmation; language switched at runtime
echo "{\"uefi\":true,\"drives\":[$E]}" >"$D"; rm -f "$Z" "$P.error"; SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"; STAND_INS=$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)
export DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf"); "$STAND_INS" UPower >/dev/null 2>&1 & replacement=$!; sleep 0.8
installer; further; s $((W/2)) 170; further; input writeOut eva; input key_cap enter; input writeOut heslo; input key_cap enter; input writeOut heslo; input key_cap enter; sleep 0.6; screenshot in-battery
further; sleep 0.5; over "does not start on battery without confirmation" [ ! -e "$Z" ]
s 638 338; further; sleep 0.8; over "with confirmation yes" ma 'd["account"]=="eva"'; sleep 3; closeHere -x leven-installer; kill $replacement; sleep 0.4
installer; s $((W-120)) 139; sleep 0.5; input key_cap down; input key_cap enter; sleep 3; screenshot in-anglicky
over "switching the language reopened the window" here -x leven-installer; closeHere -x leven-installer
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type' $HOME/record/$NAME-settings.log"
rm -f "$P" "$P.error" "$D" "$Z"
