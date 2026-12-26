# Screenshot tool by real clicks, parts chosen by CAST
PART=${PART:-1}
# Images and trash only in the test's temporary folder (same disk as trash)
O="$XDG_DATA_HOME/Pictures"; mkdir -p "$O"; echo "XDG_PICTURES_DIR=\"$O\"" >> "$XDG_CONFIG_HOME/user-dirs.dirs"
S="$O/Snímky screens"
D=$(mktemp -d); L=$D/screenshot.log; : > "$L"
export QT_LOGGING_RULES="kwin_scripting*=true;js*=true;qt.qpa.wayland*=false"
for j in flush smlouva recept photos; do echo "$j" > "$AREA/$j.txt"; done
cat > "$D/clipboard.cpp" <<'C'
#include <KSystemClipboard>
#include <QGuiApplication>
#include <QMimeData>
#include <QTimer>
#include <cstdio>
#include <unistd.h>
int main(int n, char **a) {
    QGuiApplication app(n, a);
    auto *s = KSystemClipboard::instance();
    QTimer::singleShot(700, &app, [&] { const auto *d = s->mimeData(QClipboard::Clipboard); if (d) { const QByteArray b = d->data("image/png"); fwrite(b.constData(), 1, size_t(b.size()), stdout); fflush(stdout); } _exit(0); });
    return app.exec();
}
C
g++ -fPIC -o "$D/clipboard" "$D/clipboard.cpp" $(pkg-config --cflags --libs Qt6Gui) -I/usr/include/KF6/KGuiAddons -lKF6GuiAddons || echo "CHYBA čtečka schránky se nepřeložila"

over() { local description=$1 v; shift; if v=$("$@" 2>&1); then echo "OK    $description"; else echo "ERROR $description"; echo "$v" | tail -3; fi; }
fresh() { ls -t "$S"/*.png 2>/dev/null | head -1; }
count() { ls "$S"/*.png 2>/dev/null | wc -l; }
size() { python3 -c 'import struct,sys; print("%dx%d" % struct.unpack(">II", open(sys.argv[1],"rb").read(24)[16:]))' "$1"; }
# bod file x y: color of one pixel
pt() { ffmpeg -nostdin -loglevel error -i "$1" -vf "format=rgb24,crop=1:1:$2:$3" -f rawvideo - | od -An -tu1 | xargs; }
# piece file x y w h: hash of a crop
piece() { ffmpeg -nostdin -loglevel error -i "$1" -vf "format=rgb24,crop=$4:$5:$2:$3" -f rawvideo - | md5sum | cut -c1-32; }
body() { piece "$1" 0 0 $(size "$1" | cut -dx -f1) $(size "$1" | cut -dx -f2); }
other() { [ "$1" != "$2" ]; }
waiting() { local i; for i in $(seq 1 50); do "$@" >/dev/null 2>&1 && return 0; sleep 0.1; done; "$@"; }
hasFile() { waiting [ "$(count)" -ge "$1" ] || waiting test -s "$(fresh)"; }
clipboardIs() { local i; for i in 1 2 3; do timeout 4 "$D/clipboard" > "$D/sch.png" 2>"$D/sch.err"; [ -s "$D/sch.png" ] && [ "$(body "$D/sch.png")" = "$(body "$1")" ] && return 0; sleep 0.3; done; echo "schránka: $(stat -c %s "$D/sch.png") B $(head -3 "$D/sch.err") pomocníci: $(pgrep -fc -- --clipboard)"; head -5 "$L"; return 1; }
open_up() { leven-screenshot "$@" >>"$L" 2>&1 & P=$!; }
is_running() { kill -0 $P 2>/dev/null; }
finished() { local i; for i in $(seq 1 50); do is_running || return 0; sleep 0.1; done; return 1; }
spot() { sleep 0.3; read -r NX NY NS NV < <(window); }
# k x y: point in window under the frame, negative x from the right edge
k() { local x=$1; [ "$x" -lt 0 ] && x=$((NS + x)); echo $((NX + x)) $((NY + 42 + $2)); }
click() { input click "$@"; sleep 0.5; }
TOOLS_Y=24; PEN=62; ARROW=134; BLURRING=206; TINT=254; BACK=302; AGAIN=338

if [ $PART = 1 ]; then
open_up; sleep 2.5
screenshot screenshot-overlayLayer
# Drag held to screenshot the size label
"$BUILD/input" dragHold 30 30 630 430 & T=$!; sleep 2.2; screenshot screenshot-dragging; wait $T
over "po výběru je soubor v Obrázky/Snímky obrazovky" waiting test -s "$(fresh)"; sleep 0.5; F=$(fresh); echo "   $F"
over "rozměr souboru odpovídá výřezu" equals "$(size "$F")" 600x400
over "snímek je ve schránce" clipboardIs "$F"
spot; sleep 0.5; screenshot screenshot-edits
cp "$F" "$D/original.png"
# A 600 × 400 image centered in a 1000 × 660 window: top left 200, 138
X=200; Y=138
input stroke $(k $((X+100)) $((Y+300))) $(k $((X+400)) $((Y+300))); sleep 1.5
over "šipka je červená v souboru" equals "$(pt "$F" 200 300)" "201 63 51"
over "šipka je i ve schránce" clipboardIs "$F"
over "schránku drží jen jeden pomocný proces" equals "$(pgrep -fc -- --clipboard)" 1
screenshot screenshot-arrow
click $(k $BACK $TOOLS_Y); sleep 1.2
over "Zpět šipku odstraní" equals "$(body "$F")" "$(body "$D/original.png")"
click $(k $AGAIN $TOOLS_Y); sleep 1.2
over "Znovu ji vrátí" equals "$(pt "$F" 200 300)" "201 63 51"
click $(k $BACK $TOOLS_Y); sleep 1
click $(k $BLURRING $TOOLS_Y)
input stroke $(k $((X+5)) $((Y+5))) $(k $((X+305)) $((Y+205))); sleep 1.5
over "rozmazání změnilo vybranou část" other "$(piece "$F" 5 5 300 200)" "$(piece "$D/original.png" 5 5 300 200)"
over "mimo rozmazání se nezměnilo nic" equals "$(piece "$F" 320 0 280 400)" "$(piece "$D/original.png" 320 0 280 400)"
over "schránka má rozmazanou podobu" clipboardIs "$F"
click $(k $TINT $TOOLS_Y); click $(k $PEN $TOOLS_Y); click $(k $TINT $TOOLS_Y); screenshot screenshot-colors
click $(k $TINT $TOOLS_Y)
input stroke $(k $((X+340)) $((Y+60))) $(k $((X+560)) $((Y+100))); sleep 0.8
click $(k 98 $TOOLS_Y); input stroke $(k $((X+340)) $((Y+160))) $(k $((X+560)) $((Y+160))); sleep 0.8
click $(k 170 $TOOLS_Y); input stroke $(k $((X+340)) $((Y+200))) $(k $((X+520)) $((Y+280))); sleep 1.2
screenshot screenshot-drawings
click $(k 26 $TOOLS_Y); input stroke $(k $X $Y) $(k $((X+400)) $((Y+300))); sleep 1.2
over "ořez zmenší uložený snímek" equals "$(size "$F")" 400x300
click $(k $BACK $TOOLS_Y); sleep 1.2
over "Zpět ořez vrátí" equals "$(size "$F")" 600x400
click $(k -26 $TOOLS_Y); sleep 0.8
over "Smazat přesune soubor do koše" test ! -e "$F" -a -s "$XDG_DATA_HOME/Trash/files/$(basename "$F")"
screenshot screenshot-trash
click $(k ${UNDO_X:-556} 594); sleep 0.8
over "Vrátit vrátí soubor z koše" test -s "$F"
click $(k ${SAVE_X:--110} $TOOLS_Y); sleep 2.5; screenshot screenshot-saveOption-jako
input writeOut kopie; input key_cap enter; sleep 1.5
over "Uložit jako vytvořilo druhý soubor" waiting test -s "$S/duplicate.png"
spot
detect "(workspace.activeWindow.closeWindow(), 'ok')" >/dev/null
over "zavřením okna program skončí" finished
over "schránka přežije zavření" clipboardIs "$F"
fi

if [ $PART = 2 ]; then
open_up; sleep 2.5; input key_cap esc
over "Esc zruší a nic neuloží" finished
over "po zrušení není soubor" equals "$(count)" 0
open_up; sleep 2.5; click ${WHOLE_X:-1001} 50; sleep 1
over "Celá obrazovka uloží 1920 × 1080" equals "$(size "$(fresh)")" 1920x1080
spot; screenshot screenshot-whole_word
detect "(workspace.activeWindow.closeWindow(), 'ok')" >/dev/null; finished
kcalc >/dev/null 2>&1 & KC=$!; sleep 2.5; read -r KX KY KS KV < <(window kcalc); echo "   kcalc $KX $KY $KS $KV"
N=$(count); open_up; sleep 2.5; click ${WIN_X:-904} 50; sleep 1.2
click $((KX + KS / 2)) $((KY + KV / 2)); sleep 1.5
over "Okno: kliknutím vybrané okno" equals "$(count) $(size "$(fresh)")" "$((N+1)) ${KS}x$KV"
spot; screenshot screenshot-window
detect "(workspace.activeWindow.closeWindow(), 'ok')" >/dev/null; finished
kill $KC
fi

if [ $PART = 3 ]; then
kcalc >/dev/null 2>&1 & KC=$!; sleep 2.5; read -r KX KY KS KV < <(window kcalc)
N=$(count); V=$(timeout 10 leven-screenshot --background_mode --whole_word 2>>"$L"); R=$?
over "--pozadi --whole_word skončí a vypíše cestu" test $R = 0 -a -s "$V" -a "$(count)" = $((N+1))
over "--pozadi dal snímek do schránky" clipboardIs "$V"
V=$(timeout 10 leven-screenshot --background_mode --window 2>>"$L")
over "--pozadi --window vyfotí aktivní okno" equals "$(size "$V")" "${KS}x$KV"
kill $KC
apply dark false
open_up; sleep 2.5; screenshot screenshot-light-overlayLayer
input stroke 30 30 930 630; sleep 1.5; spot; sleep 0.5
input stroke $(k 200 450) $(k 700 250); sleep 1.2; screenshot screenshot-light-edits
click $(k $TINT $TOOLS_Y); screenshot screenshot-light-colors
detect "(workspace.activeWindow.closeWindow(), 'ok')" >/dev/null; finished
fi
echo "--- snimek.log"; head -15 "$L"
