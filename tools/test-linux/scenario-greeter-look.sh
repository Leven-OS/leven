# User's wallpaper and colors on the login screen, custom style and crash handling
T=$(mktemp -d); export GREETD_SOCK=$T/s LEVEN_ACCOUNTS=$T/accounts LEVEN_ROOT=$T/k LEVEN_GREETER=$T/k/etc/$ID/greeter.json
root=$(dirname "$SCENARIO")/../..; N=$root/tools/test-linux/data; L=$T/k/var/lib/$ID/people; ja=$(id -u); mkdir -p "$L" "$T/d/wayland-sessions"
printf '%s\n' "jana:x:$ja:$ja:Jana,,,:/home/jana:/bin/bash" 'petr:x:1801:1801:Petr:/home/petr:/bin/bash' >"$T/accounts"
printf '[Desktop Entry]\nType=Application\nName=Prostředí\nExec=/bin/true\nDesktopNames=KDE\n' >"$T/d/wayland-sessions/$ID.desktop"
S=$HOME/.config/$ID; mkdir -p "$T/c/$ID"; python3 - "$T/c/$ID/settings.json" "$(readlink -f "$N/f2.jpg")" <<'P'
import json,sys; json.dump({"version":4,"introDone":True,"tint":"raspberry","wallpaper":"file://"+sys.argv[2]},open(sys.argv[1],"w"))
P
XDG_CONFIG_HOME=$T/c dbus-run-session -- "$BUILD/leven-shell" >"$T/shell" 2>&1 & s=$!; for _ in $(seq 40); do [ -s "$L/$ja.json" ] && break; sleep 0.25; done; kill $s
over "shell uloží tapetu a barvy" bash -c "grep -q raspberry $L/$ja.json && [ \$(stat -c %a $L/$ja.jpg) = 644 ]"
over "cestu k obrázku neprozradí" bash -c "! grep -q f2.jpg $L/$ja.json"
# A file the user does not own must not be accepted
cp "$L/$ja.json" "$L/1801.json"; cp "$L/$ja.jpg" "$L/1801.jpg"
python3 "$root/greeter/tests/greetd_fake.py" "$T/s" >>"$T/v" 2>&1 & replacement=$!; sleep 0.5
launch() { XDG_CONFIG_HOME=$T/p XDG_CACHE_HOME=$T/m XDG_DATA_DIRS=$T/d:$XDG_DATA_DIRS "$BUILD/leven-greeter" >>"$T/errors" 2>&1 & p=$!; sleep 2.5; }
launch; screenshot po-jana; over "vezme si jen její tapetu" bash -c "ls $T/m/*/*/$ja.jpg $T/m/*/$ja.jpg 2>/dev/null | grep -q ."
input click ${PETR:-960 870}; sleep 1.5; screenshot po-petr
over "vybraný je Petr" bash -c "tail -1 $T/v | grep -q 'account petr'"
over "cizí soubor za Petra neplatí" bash -c "! find $T/m -name 1801.jpg | grep -q ."
kill $p; wait $p 2>/dev/null
"$BUILD/leven-greeter-apply" add "Zahrada" centered 40 <"$N/f1.jpg"; launch; screenshot po-custom; kill $p; wait $p 2>/dev/null
echo rozbite >"$(ls -d "$T/k/var/lib/$ID/vzhledy-greeter/"*)/design.json"; launch; screenshot po-rozbita; over "rozbitá podoba nevadí" kill -0 $p; kill $p $replacement
# Session: exits after success, after three crashes falls back to text login
R=$(ls "$BUILD"/greeter/leven-greeter-session "$BUILD"/leven-greeter-session 2>/dev/null | head -1); mkdir "$T/b"
printf '#!/bin/sh\necho "kwin ${KWIN_COMPOSE:-gpu}" >>%s/r\n[ ! -e %s/success ] || : >"$LEVEN_DONE"\nexit 1\n' "$T" "$T" >"$T/b/kwin_wayland"; printf '#!/bin/sh\necho "text $*" >>%s/r\n' "$T" >"$T/b/agreety"; chmod +x "$T/b/"*
PATH=$T/b:$PATH sh "$R"; over "po třech pádech textové přihlášení, napotřetí bez grafiky" bash -c "[ \$(grep -c ^kwin $T/r) = 3 ] && sed -n 3p $T/r | grep -q Q && tail -1 $T/r | grep -q '^text --cmd .*leven-session'"
: >"$T/success"; : >"$T/r"; PATH=$T/b:$PATH sh "$R"; over "po přihlášení skončí hned" equals "$(cat "$T/r")" "kwin gpu"
grep -vE "libEGL|MESA|portal" "$T/errors" | head -8
over "bez chyb v záznamu" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign|Cannot|loop' $T/errors"
