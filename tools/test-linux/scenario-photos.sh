# Photos app, four parts due to the time limit, chosen by CAST
PART=${PART:-1}
D=$(mktemp -d); L=$D/photos.log; : > "$L"; T="$(cd "$(dirname "$SCENARIO")/../.." && pwd)/design/wallpapers"
export QT_LOGGING_RULES="leven.photos.debug=true" QT_MESSAGE_PATTERN="%{time process} %{category}: %{message}"
# Trash, thumbnails and the Obrázky folder only in a temporary directory
O="$D/Obrázky"; mkdir -p "$O/Dovolená" "$D/giant" "$D/data" "$D/cache"; export XDG_DATA_HOME=$D/data XDG_CACHE_HOME=$D/cache
echo "XDG_PICTURES_DIR=\"$O\"" > "$XDG_CONFIG_HOME/user-dirs.dirs"
# Real shortcut keys and wheel, the common vstup.c cannot do that
cat > "$D/driver.c" <<'C'
#include "fake-input.h"
#include <linux/input-event-codes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#define F(j) org_kde_kwin_fake_input_##j
static struct F() *v; static struct wl_display *d;
static void je(void *x, struct wl_registry *r, uint32_t id, const char *j, uint32_t ver) { if (!strcmp(j, "org_kde_kwin_fake_input")) v = wl_registry_bind(r, id, &org_kde_kwin_fake_input_interface, 4); }
static void missing(void *x, struct wl_registry *r, uint32_t id) {}
static const struct wl_registry_listener p = {je, missing};
static void h(int ms) { wl_display_roundtrip(d); usleep(ms * 1000); }
static void kl(int k, int s) { F(keyboard_key)(v, k, s); h(12); }
static void na(int x, int y) { F(pointer_motion_absolute)(v, wl_fixed_from_int(x), wl_fixed_from_int(y)); h(25); }
static void tl(int t, int s) { F(button)(v, t, s); h(25); }
static int code(const char *s) {
    static const char *keyRows[] = {"1234567890-=", "qwertyuiop", "asdfghjkl", "zxcvbnm"}; static const int z[] = {KEY_1, KEY_Q, KEY_A, KEY_Z};
    static const struct { const char *j; int k; } j[] = {{"enter", KEY_ENTER}, {"esc", KEY_ESC}, {"f11", KEY_F11}, {"f3", KEY_F3}, {"pgdn", KEY_PAGEDOWN}, {"pgup", KEY_PAGEUP}, {"home", KEY_HOME}, {"end", KEY_END}, {"toLeft", KEY_LEFT}, {"toRight", KEY_RIGHT}, {"mezernik", KEY_SPACE}, {"tab", KEY_TAB}, {"delete", KEY_DELETE}, {"f5", KEY_F5}, {"f9", KEY_F9}};
    for (int i = 0; i < 15; ++i) if (!strcmp(s, j[i].j)) return j[i].k;
    for (int i = 0; i < 4; ++i) { const char *q = strchr(keyRows[i], *s); if (q) return z[i] + (int)(q - keyRows[i]); }
    return KEY_RESERVED;
}
/* click x y | doubleClick x y | toRight x y | mouse x y | stroke x1 y1 x2 y2 | wheelTurn how_many | ctrl k | alt k | shift k | k k | writeOut text | wait ms */
int main(int n, char **a) {
    d = wl_display_connect(NULL); if (!d) return 1;
    wl_registry_add_listener(wl_display_get_registry(d), &p, NULL); wl_display_roundtrip(d); if (!v) return 1;
    F(authenticate)(v, "trial", "automated test"); h(5);
#define C(i) atoi(a[i])
    for (int i = 1; i < n; ++i) {
        const char *c = a[i];
        if (!strcmp(c, "click") || !strcmp(c, "doubleClick") || !strcmp(c, "toRight")) { int t = *c == 'p' ? BTN_RIGHT : BTN_LEFT; na(C(i + 1), C(i + 2)); for (int k = *c == 'd' ? 2 : 1; k--;) { tl(t, 1); tl(t, 0); } i += 2; }
        else if (!strcmp(c, "mouse")) { na(C(i + 1), C(i + 2)); i += 2; }
        else if (!strcmp(c, "stroke")) { int x = C(i + 1), y = C(i + 2), X = C(i + 3), Y = C(i + 4); na(x, y); tl(BTN_LEFT, 1); for (int k = 1; k <= 12; ++k) na(x + (X - x) * k / 12, y + (Y - y) * k / 12); tl(BTN_LEFT, 0); i += 4; }
        else if (!strcmp(c, "wheelTurn")) { int k = C(++i); for (int m = abs(k); m--;) { F(axis)(v, 0, wl_fixed_from_int(k > 0 ? 15 : -15)); h(12); } }
        else if (!strcmp(c, "holdCtrl")) kl(KEY_LEFTCTRL, 1); else if (!strcmp(c, "releaseCtrl")) kl(KEY_LEFTCTRL, 0);
        else if (!strcmp(c, "wait")) h(C(++i));
        else if (!strcmp(c, "writeOut")) for (const char *q = a[++i]; *q; ++q) { char s[2] = {*q, 0}; int k = *q == ' ' ? KEY_SPACE : code(s); kl(k, 1); kl(k, 0); }
        else { int m = !strcmp(c, "ctrl") ? KEY_LEFTCTRL : !strcmp(c, "alt") ? KEY_LEFTALT : !strcmp(c, "shift") ? KEY_LEFTSHIFT : 0, k = code(a[++i]); if (m) kl(m, 1); kl(k, 1); kl(k, 0); if (m) kl(m, 0); }
    }
    h(5); return 0;
}
C
sed -i 's/F() \*v/org_kde_kwin_fake_input *v/' "$D/driver.c"
gcc -w -I"$BUILD" -o "$D/driver" "$D/driver.c" "$BUILD/fake-input.c" -lwayland-client || echo "FAIL test driver did not compile"
o() { "$D/driver" "$@"; }

# --- Test images: wallpapers as photos, EXIF added by hand
F="ffmpeg -nostdin -loglevel error -y"; V=()
v() { "$@" & V+=($!); }
v $F -i "$T/blue.jpg" -vf scale=3000:2000 -q:v 3 "$O/IMG_1.jpg"; v $F -i "$T/apricot.jpg" -vf scale=3000:2000 -q:v 3 "$O/IMG_2.jpg"
v $F -i "$T/raspberry.jpg" -vf scale=1600:1200 -q:v 3 "$O/IMG_3.jpg"; v $F -i "$T/purple.jpg" -vf scale=2400:1600 -q:v 3 "$O/IMG_10.jpg"
v $F -f lavfi -i "color=0x3f9c74:s=500x500,format=rgba,geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='if(lt(hypot(X-250,Y-250),220),255,0)'" -frames:v 1 "$O/logo.png"
v $F -f lavfi -i testsrc2=s=400x300:r=10:d=1 "$O/motion.gif"; v $F -f lavfi -i testsrc2=s=400x300:r=10:d=1 -c:v libwebp_anim -loop 0 "$O/motion.webp"
[ $PART = 4 ] && v $F -f lavfi -i testsrc2=s=12000x9000 -frames:v 1 -q:v 4 "$D/giant/giant.jpg"
wait "${V[@]}"
head -c 60000 /dev/urandom > "$O/IMG_4.jpg"; cp "$T/stone.jpg" "$O/Dovolená/more.jpg"
cat > "$D/exif.py" <<'P'
import struct, sys, os, glob
if sys.argv[1] == "cti":
    d = open(sys.argv[2], "rb").read(); e = d.find(b"Exif\0\0", 0, 400); t = d[e + 6:] if e > 0 else b""; v = {}
    for i in range(struct.unpack_from("<H", t, 8)[0] if t else 0):
        k, typ, n, h = struct.unpack_from("<HHII", t, 10 + 12 * i); v[k] = t[h:h + n - 1].decode() if typ == 2 else h & 0xffff
    print("turn_angle=%s model=%s" % (v.get(0x112), v.get(0x110))); sys.exit()
D = sys.argv[2]
def exif(j, time, turn_angle):
    d = open(j, "rb").read(); model = b"Test X100\0"; time = time.encode() + b"\0"
    z = lambda *a: struct.pack("<HHII", *a); ifd = lambda r: struct.pack("<H", len(r)) + b"".join(r) + b"\0" * 4
    k = 8 + 2 + 36 + 4; e = k + len(model); x = e + 2 + 60 + 4
    t = b"II*\0" + struct.pack("<I", 8) + ifd([z(0x110, 2, len(model), k), z(0x112, 3, 1, turn_angle), z(0x8769, 4, 1, e)]) + model
    t += ifd([z(0x829A, 5, 1, x), z(0x829D, 5, 1, x + 8), z(0x8827, 3, 1, 200), z(0x9003, 2, 20, x + 24), z(0x920A, 5, 1, x + 16)])
    t += struct.pack("<6I", 1, 250, 28, 10, 35, 1) + time; s = b"Exif\0\0" + t
    open(j, "wb").write(d[:2] + b"\xff\xe1" + struct.pack(">H", len(s) + 2) + s + d[2:])
exif(D + "/IMG_1.jpg", "2026:12:20 10:15:00", 1); exif(D + "/IMG_2.jpg", "2026:12:19 09:00:00", 1)
exif(D + "/IMG_3.jpg", "2026:11:05 17:30:00", 6); exif(D + "/IMG_10.jpg", "2026:11:01 08:00:00", 1)
for j in glob.glob(D + "/*"): os.utime(j, (1756000000, 1756000000))
P
python3 "$D/exif.py" writeOut "$O" || echo "FAIL test images were not created"

status() { grep "status=" "$L" | tail -1; }
hod() { status | grep -oP "(?<= $1=)[^ ]*"; }
# je key=value…: waits up to 4 s until it holds
je() { local i v ok k; for i in $(seq 1 40); do ok=1; v="$(status) "; for k in "$@"; do [[ $v == *" $k "* ]] || ok=; done; [ $ok ] && return 0; sleep 0.1; done; echo "   wanted: $*; got: $v"; return 1; }
atLeast() { local i; for i in $(seq 1 40); do [ "$(hod "$1")" -ge "$2" ] && return 0; sleep 0.1; done; echo "   $1=$(hod "$1"), má být aspoň $2"; return 1; }
over() { local description=$1 v; shift; if v=$("$@" 2>&1); then echo "OK    $description"; else echo "FAIL  $description"; echo "$v" | tail -2; fi; }
file() { local i; for i in $(seq 1 40); do [ -s "$1" ] && return 0; sleep 0.1; done; echo "   not $1"; return 1; }
willVanish() { local i; for i in $(seq 1 40); do [ ! -e "$1" ] && return 0; sleep 0.1; done; echo "   still $1"; return 1; }
fileDimensions() { equals "$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0:s=x "$1")" "$2"; }
# Same screen point, may differ by three pixels
near() { [ $(($1 - $3)) -ge -3 ] && [ $(($1 - $3)) -le 3 ] && [ $(($2 - $4)) -ge -3 ] && [ $(($2 - $4)) -le 3 ] || { echo "   is $1 $2, should be $3 $4"; false; }; }
openPhotos() { : > "$L"; T0=$(date +%s%N); leven-photos "$@" >>"$L" 2>&1 & P=$!; }
ms() { echo "   $1: $((($(date +%s%N) - T0) / 1000000)) ms"; }
# On a busy machine the window appears after the image, so wait for it
spot() { local _; for _ in $(seq 1 20); do sleep 0.3; read -r NX NY NS NV < <(window); [[ "${NV:-}" =~ ^[0-9]+$ ]] && return 0; done; echo "FAIL the window did not appear"; }
closePhotos() { o ctrl q; for _ in $(seq 1 30); do kill -0 $P 2>/dev/null || return 0; sleep 0.1; done; echo "FAIL the window did not close"; kill -9 $P; }
# k x y: window coordinates to screen, negative from the right or bottom edge
k() { local x=$1 y=$2; [ "$x" -lt 0 ] && x=$((NS + x)); [ "$y" -lt 0 ] && y=$((NV - 42 + y)); echo $((NX + x)) $((NY + 42 + y)); }
# bod p q: photo point in percent of its size
pt() { local x y w h; IFS=, read -r x y w h <<< "$(hod spot)"; k $((x + $1 * w / 100)) $((y + $2 * h / 100)); }

if [ $PART = 1 ]; then
# --- Opening and browsing
openPhotos "$O/IMG_1.jpg"
over "opening a file and the others in the folder" je i=1 z=8 image=true size=3000x2000 fitWindow=true "label=IMG_1.jpg"; ms "do photos"
spot; sleep 0.5; screenshot photos-opened
o click $(k 98 24); over "the Next button" je i=2 "label=IMG_2.jpg" image=true
o k toRight; over "arrow, a portrait shot according to EXIF" je i=3 size=1200x1600
o k toRight; over "a damaged file shows an error" je i=4 error=true image=false; sleep 0.3; screenshot photos-damaged
o k toRight; over "a damaged one is skipped over, 10 comes after 4" je i=5 "label=IMG_10.jpg" image=true error=false
o k toRight; over "transparent image" je i=6 size=500x500 percent=100; sleep 0.3; screenshot photos-transparent
o k toRight; over "GIF moves and loops" atLeast screenshot 12
o k toRight; je i=8 animates=true "label=motion.webp"; over "WebP moves" atLeast screenshot 5
o click $(k 34 -66); over "click in the thumbnail strip" je i=1 image=true
# --- Zoom; a photo narrower than the window stays centered, so measure from a larger one
P0=$(hod percent); o mouse $(pt 50 50) holdCtrl wheelTurn -3 releaseCtrl; sleep 0.3
over "Ctrl and wheel zooms in" atLeast percent $((P0 * 16 / 10))
screenshot photos-zoomedIn
B=$(pt 40 40); o mouse $B holdCtrl wheelTurn -1 releaseCtrl; sleep 0.3
over "the point under the pointer stays put" near $(pt 40 40) $B
M0=$(hod spot); o stroke $(k 400 300) $(k 300 250); sleep 0.2; over "dragging pans the photo" [ "$M0" != "$(hod spot)" ]
o ctrl 0; over "Ctrl+0 whole photo" je fitWindow=true percent=$P0
o doubleClick $(k 500 300); over "double-click to 100 %" je percent=100 fitWindow=false; sleep 0.5; o doubleClick $(k 500 300); over "double-click back to window size" je fitWindow=true
# --- Rotate, undo and save as
SUM=$(md5sum < "$O/IMG_1.jpg"); TURN="-175 144"
o click $(k -124 24); sleep 0.4; o click $(k $TURN); over "rotate right" je size=2000x3000 changed=true
o ctrl z; over "Ctrl+Z undoes" je size=3000x2000 changed=false; o click $(k $TURN); je size=2000x3000
o click $(k -180 -58); sleep 1.8; screenshot photos-saveOption-jako; o k enter
over "Save as creates a new file" file "$O/IMG_1 upravený.jpg"; over "the saved file is rotated" fileDimensions "$O/IMG_1 upravený.jpg" 2000x3000
over "EXIF stayed and the rotation is not applied twice" equals "$(python3 "$D/exif.py" cti "$O/IMG_1 upravený.jpg")" "turn_angle=1 model=Test X100"
over "the original is unchanged" equals "$(md5sum < "$O/IMG_1.jpg")" "$SUM"
over "after saving the new file is shown" je "label=IMG_1 upravený.jpg" z=9 changed=false
closePhotos
fi
if [ $PART = 2 ]; then
# --- Crop and light
SUM=$(md5sum < "$O/IMG_2.jpg")
openPhotos "$O/IMG_2.jpg"; je i=2 z=8 image=true; spot
o click $(k -124 24); sleep 0.6; screenshot photos-edits
o click $(k -50 211); sleep 0.4; screenshot photos-crop
o k enter; over "crop 1 : 1" je size=2000x2000 changed=true
o click $(k 1000 318); over "brightness slider" atLeast brightness 10
o ctrl z; over "Ctrl+Z restores brightness" je brightness=0 size=2000x2000
o click $(k 1000 318); atLeast brightness 10; sleep 0.3
o k esc; sleep 0.5; screenshot photos-unsavedPrompt; o k esc
over "Esc in the prompt discards nothing" je changed=true
o ctrl s; sleep 0.5; screenshot photos-overwritePrompt; o k enter; sleep 0.3
over "the default choice in the overwrite prompt is Cancel" equals "$(md5sum < "$O/IMG_2.jpg")" "$SUM"
o k esc; sleep 0.4; o shift tab k enter
over "Discard changes restores the original" je changed=false size=3000x2000
over "the file stayed as it was" equals "$(md5sum < "$O/IMG_2.jpg")" "$SUM"
o click $(k -124 24); sleep 0.4; o click $(k -175 144); je changed=true
o ctrl s; sleep 0.5; o k tab k tab k enter
over "a confirmed overwrite saves the rotated photo" je changed=false size=2000x3000
over "the file is rotated" fileDimensions "$O/IMG_2.jpg" 2000x3000
closePhotos
# --- Full disk and interruption; noise cannot be compressed, so the file exceeds the limit
mkdir "$D/filled"; python3 - "$D/filled/sum.png" <<'P'
import os, struct, sys, zlib
w, h = 3000, 2000
c = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
r = b"".join(b"\0" + os.urandom(3 * w) for _ in range(h))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + c(b"IDAT", zlib.compress(r, 0)) + c(b"IEND", b""))
P
S="$D/filled/sum.png"; SUM=$(md5sum < "$S")
# 12 MB file limit, image is 18 MB; signal off = write fails like a full disk
launchLimited() { : > "$L"; bash -c "$1 ulimit -f 12000; exec leven-photos \"\$0\"" "$S" > >(cat >>"$L") 2>&1 & P=$!; }
overwrite() { je image=true label=sum.png; spot; o click $(k -124 24); sleep 0.4; o click $(k -175 144); je changed=true; o ctrl s; sleep 0.5; o k tab k tab k enter; }
launchLimited "trap '' XFSZ;"; overwrite; sleep 2.5
over "full disk: the edits stayed unsaved" je changed=true saving=false
over "full disk: the original is unchanged" equals "$(md5sum < "$S")" "$SUM"
over "full disk: no partial file left" equals "$(ls -A "$D/filled")" sum.png
screenshot photos-filled-disk
kill $P; wait $P 2>/dev/null
launchLimited ""; overwrite
crashed() { local i; for i in $(seq 1 60); do kill -0 $P 2>/dev/null || return 0; sleep 0.1; done; return 1; }
over "an interruption mid-write ended the program" crashed
over "interruption: the original is unchanged" equals "$(md5sum < "$S")" "$SUM"
over "interruption: no partial file left" equals "$(ls -A "$D/filled")" sum.png
kill $P 2>/dev/null
fi

if [ $PART = 3 ]; then
# --- Trash: home in a temporary folder, else trash uses the real home's disk
export HOME=$D
SUM=$(md5sum < "$O/IMG_2.jpg")
openPhotos "$O/IMG_2.jpg"; je i=2 z=8 image=true; spot
o k delete; over "Delete přesune do koše a ukáže další" je z=7 label=IMG_3.jpg
over "soubor je v koši, ne smazaný" file "$D/data/Trash/files/IMG_2.jpg"
sleep 0.4; screenshot photos-trash
o ctrl z; over "Ctrl+Z vrátí z koše" je z=8 label=IMG_2.jpg
over "vrácený soubor je stejný" equals "$(md5sum < "$O/IMG_2.jpg")" "$SUM"
# --- Clipboard and wallpaper
o ctrl c; sleep 0.8; screenshot photos-copied
o click $(k -27 24); sleep 0.6; o click $(k 889 304)
wallpaper() { local i; for i in $(seq 1 40); do grep -q "IMG_2.jpg" "$XDG_CONFIG_HOME/$ID/settings.json" 2>/dev/null && return 0; sleep 0.1; done; return 1; }
over "Nastavit jako tapetu zapíše nastavení" wallpaper
sleep 0.5; screenshot photos-wallpaper
# --- Info, fullscreen, slideshow
o k f9; sleep 0.8; screenshot photos-details; o k f9
o click $(k -27 24); sleep 0.6; screenshot photos-menu; o k esc; sleep 0.4
o k f11; sleep 0.8; o mouse 900 500 mouse 960 540; sleep 0.6; screenshot photos-whole_word
sleep 2.2; screenshot photos-whole_word-idleTime
o k esc; sleep 0.8; spot
o k f5; over "prezentace sama přejde na další" je i=3; sleep 3.2; over "a zase na další" je i=4
o k esc; sleep 0.8; spot
# --- Grid
o k esc; over "Esc vrátí na přehled" je overview=true; sleep 1.5; screenshot photos-grid
o k home; o k toRight; o k enter; over "klávesnicí otevře druhou fotku přehledu" je overview=false i=2 image=true
o k esc; je overview=true; sleep 0.5
o k home; o shift toRight; sleep 0.3; screenshot photos-selection
o k delete; over "dvě vybrané do koše" je z=6
o ctrl z; over "obě se vrátí" je z=8
o k home; o k enter; je overview=false i=1; FIRST=$(status | grep -oP "label=\K.*?(?= $)"); o k esc; je overview=true; sleep 0.4
o k home; o k toRight; o k toRight; o k enter; je overview=false i=3; THIRD=$(status | grep -oP "label=\K.*?(?= $)")
o k esc; je overview=true; sleep 0.4; o k home; o k enter; je i=1; o k esc; je overview=true; sleep 0.4; o k home; o k toRight; o k toRight; sleep 0.3
cp "$O/IMG_1.jpg" "$O/freshOne z telefonu.jpg"; over "nová fotka se objeví" je z=9; sleep 0.8; screenshot photos-pribyla
o k delete; over "do koše isPossible ta vybraná ($THIRD)" willVanish "$O/$THIRD"
over "a ne jiná ($FIRST)" [ -s "$O/$FIRST" ]
sleep 1; o k delete; sleep 1; over "další Delete bez výběru nic nesmaže" je z=8
python3 - "$O/scan.tif" <<'P'
import struct,sys
def ifd(kde, following):
    r=[(256,3,1,64),(257,3,1,64),(258,3,1,8),(259,3,1,1),(262,3,1,1),(273,4,1,8),(277,3,1,1),(278,3,1,64),(279,4,1,4096)]
    return struct.pack("<H",len(r))+b"".join(struct.pack("<HHII",*x) for x in r)+struct.pack("<I",following)
a=8+4096; n=len(ifd(0,0))
open(sys.argv[1],"wb").write(struct.pack("<2sHI",b"II",42,a)+bytes([90])*4096+ifd(a,a+n)+ifd(a+n,0))
P
SUM=$(md5sum < "$O/scan.tif"); closePhotos
openPhotos "$O/scan.tif"; je image=true size=64x64; spot; o k r; je changed=true; sleep 0.4
o ctrl s; sleep 0.5; o k tab k tab k enter; sleep 1; screenshot photos-scan
over "vícestránkový sken zůstal celý a úpravy čekají" eval '[ "$(md5sum < "$O/scan.tif")" = "$SUM" ] && je changed=true saving=false'
kill $P; wait $P 2>/dev/null; openPhotos "$O"; je overview=true; sleep 1.5; spot
closePhotos
fi

if [ $PART = 4 ]; then
export HOME=$D
# --- Huge image
openPhotos "$D/giant/giant.jpg"
over "a huge 108 Mpx image opens" je image=true size=12000x9000; ms "huge image"
spot; o ctrl 1; over "at 100 % it loads completely" je percent=100 filled=true; echo "   image memory $(hod memory) MB, process $(grep VmRSS /proc/$P/status | tr -dc 0-9) kB"
closePhotos
# --- Light theme
apply dark false
openPhotos "$O/IMG_1.jpg"; je image=true; spot; sleep 0.8; screenshot photos-lightSet
o click $(k -124 24); sleep 0.5; o click $(k -50 211); sleep 0.5; screenshot photos-lightSet-edits
o k esc; sleep 0.3; o k esc; sleep 0.3; o k f9; sleep 0.6; screenshot photos-lightSet-details; o k f9
o k esc; je overview=true; sleep 1.2; screenshot photos-lightSet-grid
o k delete; sleep 0.8; screenshot photos-lightSet-trash
closePhotos
fi
