# Login screen against a fake greetd, real accounts and login untouched
T=$(mktemp -d); V=$T/listing; export GREETD_SOCK=$T/s LEVEN_TRIAL=1 LEVEN_ACCOUNTS=$T/accounts LEVEN_PICTURES=$T/o LEVEN_GREETER=$T/p.json
printf '%s\n' 'root:x:0:0:root:/root:/bin/bash' 'jana:x:1000:1000:Jana,,,:/home/jana:/bin/bash' 'matej:x:1003:1003:Matěj:/home/matej:/bin/bash' 'petr:x:1001:1001:Petr:/home/petr:/bin/bash' 'tereza:x:1002:1002:Tereza:/home/tereza:/bin/bash' 'sluzba:x:1500:1500:Služba:/:/usr/sbin/nologin' > "$T/accounts"
root=$(dirname "$SCENARIO")/../..; N=$root/tools/test-linux/data; mkdir "$T/o"; cp "$N/f3.jpg" "$T/o/jana"; cp "$N/f1.jpg" "$T/o/petr"; cp "$N/f2.jpg" "$T/o/tereza"; cp "$N/f4.jpg" "$T/o/matej"
mkdir -p "$T/d/wayland-sessions"; printf '[Desktop Entry]\nType=Application\nName=Prostředí\nExec=/bin/true --session %%u\nDesktopNames=KDE\n' > "$T/d/wayland-sessions/$ID.desktop"
python3 "$root/greeter/tests/greetd_fake.py" "$T/s" >> "$V" 2>&1 & replacement=$!; sleep 0.5
screen() { printf '{"design":"%s"}' "$1" > "$T/p.json"; XDG_DATA_DIRS=$T/d:$XDG_DATA_DIRS "$BUILD/leven-greeter" >>"$T/errors" 2>&1 & p=$!; sleep 2.5; }
screen centered; screenshot p-center
input writeOut spatne; input key_cap enter; sleep 0.45; screenshot p-verifying; sleep 1.2; screenshot p-is_bad
over "wrong password is rejected and screen keeps running" bash -c "grep -q ^is_bad $V && kill -0 $p"
input writeOut spravne; sleep 0.2; input key_cap enter; sleep 1.05; screenshot p-success; sleep 1.2
over "correct password starts the desktop" grep -q "^start /bin/true --session | XDG_SESSION_TYPE=wayland" "$V"
over "screen ends after start" bash -c "! kill -0 $p"
over "two attempts never run at once" bash -c "! grep -q ERROR $V"
over "neither service nor root is offered" bash -c "! grep -qE 'account (service|root)' $V"
: > "$V"; screen household; screenshot p-household
[ "${ONLY_IMAGE:-0}" = 1 ] || {
over "last logged in is first" equals "$(head -1 "$V")" "account jana"
input click 1180 500; sleep 1; screenshot p-withoutPassword
over "account without password waits for a click" bash -c "grep -q 'account petr' $V && ! grep -q ^start $V"
input key_cap enter; sleep 1.6; over "and then logs in" grep -q ^start "$V"; }
kill $p 2>/dev/null; kill $replacement
grep -vE "libEGL|MESA|portal" "$T/errors" | head -12
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign|Cannot|loop' $T/errors"
