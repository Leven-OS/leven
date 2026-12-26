# PDF app: open, scroll, zoom, jump, sidebar, search, links, 2000 pages, password, damaged
D=$(mktemp -d); L=$D/pdf.log; : > "$L"
export QT_LOGGING_RULES="leven.pdf.debug=true" QT_MESSAGE_PATTERN="%{time process} %{category}: %{message}"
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
    static const struct { const char *j; int k; } j[] = {{"enter", KEY_ENTER}, {"esc", KEY_ESC}, {"f11", KEY_F11}, {"f3", KEY_F3}, {"pgdn", KEY_PAGEDOWN}, {"pgup", KEY_PAGEUP}, {"home", KEY_HOME}, {"end", KEY_END}, {"toLeft", KEY_LEFT}, {"toRight", KEY_RIGHT}, {"mezernik", KEY_SPACE}, {"tab", KEY_TAB}};
    for (int i = 0; i < 12; ++i) if (!strcmp(s, j[i].j)) return j[i].k;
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

# Test documents, written by hand without libraries
cat > "$D/make.py" <<'P'
import sys, hashlib
D = sys.argv[1]
CZ = dict(zip("áčďéěíňóřšťúůýžÁČĎÉĚÍŇÓŘŠŤÚŮÝŽ–„“", "aacute ccaron dcaron eacute ecaron iacute ncaron oacute rcaron scaron tcaron uacute uring yacute zcaron Aacute Ccaron Dcaron Eacute Ecaron Iacute Ncaron Oacute Rcaron Scaron Tcaron Uacute Uring Yacute Zcaron endash quotedblbase quotedblleft".split()))
CODE = {z: 128 + i for i, z in enumerate(CZ)}
def t(s): return "<" + "".join("%02x" % CODE.get(z, ord(z)) for z in s) + ">"
def rc4(k, d):
    s = list(range(256)); j = 0
    for i in range(256): j = (j + s[i] + k[i % len(k)]) % 256; s[i], s[j] = s[j], s[i]
    i = j = 0; v = bytearray()
    for b in d: i = (i + 1) % 256; j = (j + s[i]) % 256; s[i], s[j] = s[j], s[i]; v.append(b ^ s[(s[i] + s[j]) % 256])
    return bytes(v)
def write(path, pages, outline=(), links=(), secret=None):
    """pages: (width, height, commands); outline: (level, title, page); links: (page, rectangle, target)"""
    ob = {1: "", 2: "", 3: "<</Type/Font/Subtype/Type1/BaseFont/Helvetica/Encoding<</Type/Encoding/BaseEncoding/WinAnsiEncoding/Differences[128 %s]>>>>" % "".join("/" + j for j in CZ.values()), 4: "<</Type/Font/Subtype/Type1/BaseFont/Helvetica-Bold/Encoding<</Type/Encoding/BaseEncoding/WinAnsiEncoding/Differences[128 %s]>>>>" % "".join("/" + j for j in CZ.values())}
    n = len(pages); S = lambda i: 5 + 2 * i
    for i, (w, h, p) in enumerate(pages):
        an = "".join("<</Type/Annot/Subtype/Link/Border[0 0 0]/Rect[%d %d %d %d]%s>>" % (*r, "/A<</S/URI/URI(%s)>>" % c if isinstance(c, str) else "/Dest[%d 0 R/XYZ 0 %d 0]" % (S(c), pages[c][1])) for s, r, c in links if s == i)
        ob[S(i)] = "<</Type/Page/Parent 2 0 R/MediaBox[0 0 %d %d]/Resources<</Font<</F1 3 0 R/F2 4 0 R>>>>/Contents %d 0 R/Annots[%s]>>" % (w, h, S(i) + 1, an)
        ob[S(i) + 1] = p.encode("latin1")
    ob[2] = "<</Type/Pages/Count %d/Kids[%s]>>" % (n, " ".join("%d 0 R" % S(i) for i in range(n)))
    rootNumber = 5 + 2 * n; numbers = [rootNumber + 1 + i for i in range(len(outline))]
    for i, (u, j, s) in enumerate(outline):
        owner = next((k for k in range(i - 1, -1, -1) if outline[k][0] < u), None)
        siblings = [k for k in range(len(outline)) if outline[k][0] == u and next((m for m in range(k - 1, -1, -1) if outline[m][0] < u), None) == owner]
        kids = [k for k in range(i + 1, len(outline)) if outline[k][0] == u + 1 and next((m for m in range(k - 1, -1, -1) if outline[m][0] < u + 1), None) == i]
        p = siblings.index(i)
        ob[numbers[i]] = "<</Title<feff%s>/Parent %d 0 R/Dest[%d 0 R/XYZ 0 %d 0]%s%s%s>>" % (j.encode("utf-16-be").hex(), numbers[owner] if owner is not None else rootNumber, S(s), pages[s][1], "/Prev %d 0 R" % numbers[siblings[p - 1]] if p else "", "/Next %d 0 R" % numbers[siblings[p + 1]] if p + 1 < len(siblings) else "", "/First %d 0 R/Last %d 0 R/Count %d" % (numbers[kids[0]], numbers[kids[-1]], len(kids)) if kids else "")
    if outline:
        k = [i for i, x in enumerate(outline) if x[0] == 0]
        ob[rootNumber] = "<</Type/Outlines/First %d 0 R/Last %d 0 R/Count %d>>" % (numbers[k[0]], numbers[k[-1]], len(k))
    ob[1] = "<</Type/Catalog/Pages 2 0 R%s>>" % ("/Outlines %d 0 R" % rootNumber if outline else "")
    tr = "/ID[<00112233445566778899aabbccddeeff><00112233445566778899aabbccddeeff>]"; key = None
    if secret:
        VY = bytes.fromhex("28BF4E5E4E758A4164004E56FFFA01082E2E00B6D0683E802F0CA9FE6453697A"); h = (secret.encode() + VY)[:32]
        O = rc4(hashlib.md5(h).digest()[:5], h); key = hashlib.md5(h + O + b"\xfc\xff\xff\xff" + bytes.fromhex("00112233445566778899aabbccddeeff")).digest()[:5]
        c = max(ob) + 1; ob[c] = "<</Filter/Standard/V 1/R 2/Length 40/P -4/O<%s>/U<%s>>>" % (O.hex(), rc4(key, VY).hex()); tr += "/Encrypt %d 0 R" % c
    ven = bytearray(b"%PDF-1.5\n%\xe2\xe3\xcf\xd3\n"); spots = {}
    for c in sorted(ob):
        spots[c] = len(ven); o = ob[c]
        if isinstance(o, bytes):
            if key: o = rc4(hashlib.md5(key + c.to_bytes(3, "little") + b"\0\0").digest()[:10], o)
            o = b"<</Length %d>>stream\n" % len(o) + o + b"\nendstream"
        else: o = o.encode("latin1")
        ven += b"%d 0 obj\n" % c + o + b"\nendobj\n"
    x = len(ven); m = max(ob)
    ven += b"xref\n0 %d\n0000000000 65535 f \n" % (m + 1) + b"".join(b"%010d 00000 n \n" % spots[c] if c in spots else b"0000000000 65535 f \n" for c in range(1, m + 1))
    ven += ("trailer<</Size %d/Root 1 0 R%s>>\nstartxref\n%d\n%%%%EOF\n" % (m + 1, tr, x)).encode()
    open(path, "wb").write(ven)
def r(x, y, v, s, f="F1", b="0.13 0.15 0.17"): return "BT %s rg /%s %s Tf %d %d Td %s Tj ET\n" % (b, f, v, x, y, t(s))
PARAGRAPHS = ["Pronajímatel přenechává nájemci byt k užívání za podmínek této smlouvy.", "Nájemné se platí předem, vždy do pátého dne kalendářního měsíce, a to na účet", "pronajímatele. Příloha obsahuje seznam vybavení a jeho stav při předání.", "Žluťoučký kůň úpěl ďábelské ódy, zatímco nájemce četl drobné písmo."]
CHAPTERS = ["Úvodní ustanovení", "Předmět nájmu", "Nájemné a služby", "Práva a povinnosti", "Příloha: půdorys", "Skončení nájmu", "Závěrečná ustanovení"]
def side(i, w, h, headline):
    p = r(56, h - 74, 22, headline, "F2") + "0.75 0.78 0.8 RG 0.8 w 56 %d m %d %d l S\n" % (h - 88, w - 56, h - 88); y = h - 120
    while y > 90:
        for o in PARAGRAPHS:
            if y > 90: p += r(56, y, 11 if w > 450 else 8, o)
            y -= 17
        y -= 14
    return p + r(56, 44, 9, "Smlouva o nájmu bytu – strana %d" % (i + 1), b="0.45 0.48 0.5")
A4 = (595, 842); vel = [A4, A4, A4, (842, 595), A4, (420, 595), A4, (842, 1191), A4, A4, A4, A4]
st = []
for i, (w, h) in enumerate(vel):
    p = side(i, w, h, CHAPTERS[min(i // 2, 6)] if i else "Smlouva o nájmu bytu")
    if i == 0:
        p = r(56, h - 74, 22, "Smlouva o nájmu bytu", "F2") + "0.75 0.78 0.8 RG 0.8 w 56 %d m %d %d l S\n" % (h - 88, w - 56, h - 88)
        p += r(56, 700, 12, "Obsah najdete na straně sedm", b="0.1 0.35 0.75") + r(56, 670, 12, "Pattern smlouvy na webu", b="0.1 0.35 0.75")
        for k, o in enumerate(PARAGRAPHS * 5): p += r(56, 630 - 17 * k - 14 * (k // 4), 11, o)
        for k, v in enumerate([90, 60, 120, 75, 100]): p += "0.%d 0.5 0.7 rg %d 70 50 %d re f\n" % (2 + k, 60 + 70 * k, v)
    st.append((w, h, p))
outlineEntries = [(0, CHAPTERS[0], 0), (0, CHAPTERS[1], 2), (1, "Description bytu", 3), (1, "Vybavení", 5), (0, CHAPTERS[2], 6), (1, "Vyúčtování služeb za kalendářní rok", 7), (0, CHAPTERS[6], 11)]
links = [(0, (56, 694, 230, 716), 6), (0, (56, 664, 200, 686), "https://example.org/patterns/smlouva-o-najmu?language=cs&version=2026")]
write(D + "/Smlouva o nájmu.pdf", st, outlineEntries, links)
write(D + "/changed.pdf", st + [(595, 842, side(12, 595, 842, "Dodatek"))], outlineEntries, links)
write(D + "/big.pdf", [(595, 842, side(i, 595, 842, "Kapitola %d" % (i + 1)) + (r(56, 60, 11, "Jedinečný výraz") if i == 1700 else "")) for i in range(2000)])
write(D + "/confidential.pdf", st[:3], secret="tajne")
d = open(D + "/Smlouva o nájmu.pdf", "rb").read()
open(D + "/damaged.pdf", "wb").write(d[:400] + b"\0" * 300)
P
python3 "$D/make.py" "$D" || echo "FAIL test documents were not created"

status() { grep "status=" "$L" | tail -1; }
hod() { status | grep -oP "(?<= $1=)[^ ]*"; }
# je key=value…: waits up to 4 s until it holds
je() { local i v ok; for i in $(seq 1 40); do ok=1; v="$(status) "; for k in "$@"; do [[ $v == *"$k "* ]] || ok=; done; [ $ok ] && return 0; sleep 0.1; done; echo "   wanted: $*; got: $v"; return 1; }
atLeast() { local i; for i in $(seq 1 40); do [ "$(hod "$1")" -ge "$2" ] && return 0; sleep 0.1; done; echo "   $1=$(hod "$1"), má být aspoň $2"; return 1; }
over() { local description=$1 v; shift; if v=$("$@" 2>&1); then echo "OK    $description"; else echo "FAIL  $description"; echo "$v" | tail -2; fi; }
in_log() { local i; for i in $(seq 1 30); do grep -qF -- "$1" "$L" && return 0; sleep 0.1; done; return 1; }
openPdf() { : > "$L"; T0=$(date +%s%N); leven-pdf "$@" >>"$L" 2>&1 & P=$!; }
spot() { read -r NX NY NS NV < <(window); }
closePdf() { o ctrl q; for _ in $(seq 1 30); do kill -0 $P 2>/dev/null || return 0; sleep 0.1; done; echo "FAIL the window did not close"; kill -9 $P; }
# k x y: window coordinates to screen; pt x y: point on the current A4 page in document units
k() { echo $((NX + $1)) $((NY + 42 + $2)); }
pt() { local x y w h; IFS=, read -r x y w h <<< "$(hod kde)"; k $((x + $1 * w / ${3:-595})) $((y + $2 * h / ${4:-842})); }

# --- Opening and navigation
openPdf "$D/Smlouva o nájmu.pdf"
over "opening from the command line, 12 landscape pages" je side=1 z=12 mode=1 sharp=true text=true
echo "   to a sharp page: $((($(date +%s%N) - T0) / 1000000)) ms"
spot; screenshot pdf-opened; echo "   memory with a small document: $(awk '/VmRSS/{print int($2/1024)}' /proc/$P/status) MB"
Y0=$(hod y); o mouse $(k 600 400) wheelTurn 3
over "the wheel scrolls" atLeast y $((Y0 + 200))
o click $(k 600 400) ctrl home; je side=1; o k pgdn; over "Page Down moves by one screen" atLeast y 500
R0=$(hod percent); o mouse $(k 600 300) holdCtrl wheelTurn -4 releaseCtrl
over "Ctrl and wheel zooms in" atLeast percent $((R0 * 14 / 10)); over "after zooming it redraws sharply" je sharp=true
o ctrl 0; over "Ctrl+0 returns to fit width" je mode=1 percent=$R0
S0=$(hod side); o ctrl l writeOut 8 k enter; over "a typed page number jumps" je side=8
o alt toLeft; over "Alt+Left returns to the previous place" je side=$S0; o ctrl home; je side=1
# --- Sidebar: third page thumbnail, then outline
o click $(k 100 $((48 + 40 + 160 * 2 + 80))); over "clicking a thumbnail" je side=3
o click $(k 138 68); sleep 0.5; o click $(k 90 $((48 + 44 + 36 * 4 + 18))); over "clicking in the document contents" je side=7
# --- Search
o ctrl f wait 150 writeOut "priloha obsahuje"; over "search without diacritics finds all occurrences" je isSearching=false query="priloha obsahuje"
N=$(hod found_match); over "there are more than twenty occurrences" [ "${N#*/}" -gt 20 ]
over "the first occurrence is from the page being read" je side=7
o k enter k enter; over "Enter goes to the next occurrence" je "found_match=$((${N%/*} + 2))/${N#*/}"
o shift enter; over "Shift+Enter to the previous one" je "found_match=$((${N%/*} + 1))/${N#*/}"; sleep 0.3; screenshot pdf-searching
o k esc; over "Esc closes search" je found_match=0/0
# --- Select text on page one, copy and paste into search
o ctrl home; je side=1 text=true; o stroke $(pt 57 208) $(pt 300 208); over "dragging selects text" je selection=true
o ctrl c; over "the selected text is in the clipboard" in_log "clipboard false Pronajímatel přenechává nájemci"
o ctrl f wait 100 ctrl a ctrl v; over "text from the clipboard can be pasted" in_log "query=Pronajímatel přenechává nájemci"; o k esc
o doubleClick $(pt 80 208) wait 300 ctrl c; over "double-click selects a word" in_log "clipboard false Pronajímatel
"
# --- Links
o click $(pt 100 137); over "a link inside the document jumps" je side=7
o alt toLeft; je side=1; sleep 0.2; o click $(pt 100 167); over "a web link asks first" in_log "link https://example.org/patterns/smlouva-o-najmu?language=cs&version=2026"
sleep 0.3; screenshot pdf-link; o k esc; over "Cancel does not open the web" bash -c "! grep -q opening '$L'"
# --- File change on disk, presentation, remembered position
o ctrl l writeOut 9 k enter; je side=9; cp "$D/changed.pdf" "$D/n"; mv "$D/n" "$D/Smlouva o nájmu.pdf"; over "a changed file reloads at the same place" je side=9 z=13
o k f11; sleep 1; o k mezernik; over "full screen goes by the sides" je side=10; screenshot pdf-slideshow; o k esc; sleep 0.6; je side=10
closePdf; openPdf "$D/Smlouva o nájmu.pdf"; over "after reopening the last page" je side=10 z=13 sharp=true
closePdf
# --- 2000 pages
openPdf "$D/big.pdf"; over "2000 pages open" je side=1 z=2000 sharp=true
echo "   to a sharp page: $((($(date +%s%N) - T0) / 1000000)) ms"; sleep 0.3; spot
o stroke $(k $((NS - 5)) 70) $(k $((NS - 5)) $((NV - 60))) ; over "dragging the scrollbar goes through the whole document" atLeast side 1900
o ctrl l writeOut 1000 k enter; over "jump to the middle" je side=1000 sharp=true
o mouse $(k 600 400) wheelTurn 60; over "fast wheel scrolling finishes drawing" je sharp=true
o mouse $(k 600 400) holdCtrl wheelTurn -20 releaseCtrl; over "maximum zoom uses tiles" je percent=1600 sharp=true
over "page images stay under 160 MB" [ "$(grep -oP '(?<= memory=)\d+' "$L" | sort -n | tail -1)" -le 160 ]
M=$(awk '/VmHWM/{print int($2/1024)}' /proc/$P/status); echo "   peak total memory: $M MB"; over "whole app within 600 MB" [ "$M" -lt 600 ]
o ctrl 0 ctrl f wait 100 writeOut jedinecny; over "search in 2000 pages" je found_match=1/1 side=1701
closePdf
# --- Password and damaged file
openPdf "$D/confidential.pdf"; over "locked document asks for password" je status=Doc::Secret; sleep 0.4
o writeOut spatne k enter; sleep 0.5; over "wrong password is rejected" je status=Doc::Secret
o ctrl a writeOut tajne k enter; over "correct password opens" je side=1 z=3 sharp=true; closePdf
openPdf "$D/damaged.pdf"; over "a damaged file shows an error" je status=Doc::Failure; sleep 0.4; screenshot pdf-error; closePdf
grep -hE "qml:|qrc:|Warning|warning" "$L" | sort -u | head; cp "$L" "$HOME/record/scenario-pdf-apps.log"; rm -rf "$D"; echo "PDF DONE"
