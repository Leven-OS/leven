# Files: tabs, archive written in its row, side pane with text and pages, recent files, own temporary home
D=$(mktemp -d /tmp/files-tabs-XXXXXX); H="$D/home_place"; mkdir -p "$H"/{Dokumenty/Smlouvy,Stažené,Obrázky} "$D/data"; A="$H/Dokumenty"
printf 'XDG_DOCUMENTS_DIR="%s/Dokumenty"\nXDG_DOWNLOAD_DIR="%s/Stažené"\nXDG_PICTURES_DIR="%s/Obrázky"\n' "$H" "$H" "$H" > "$XDG_CONFIG_HOME/user-dirs.dirs"
printf 'mléko\n' > "$A/nákup.txt"; echo x > "$A/dopis.odt"; cp "$(dirname "$SCENARIO")/../../design/wallpapers/mint.jpg" "$H/Obrázky/fotka.jpg"
gcc -w -I"$BUILD" -x c -o "$D/k" - "$BUILD/fake-input.c" -lwayland-client <<'C'
#include "fake-input.h"
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static struct org_kde_kwin_fake_input *v; static struct wl_display *d;
static void n(void *x, struct wl_registry *r, uint32_t i, const char *j, uint32_t w) { if (!strcmp(j, "org_kde_kwin_fake_input")) v = wl_registry_bind(r, i, &org_kde_kwin_fake_input_interface, 4); }
static void z(void *x, struct wl_registry *r, uint32_t i) {}
static const struct wl_registry_listener p = {n, z};
static void k(int c, int s) { org_kde_kwin_fake_input_keyboard_key(v, c, s); wl_display_roundtrip(d); usleep(25000); }
int main(int c, char **a) { d = wl_display_connect(NULL); wl_registry_add_listener(wl_display_get_registry(d), &p, NULL); wl_display_roundtrip(d); org_kde_kwin_fake_input_authenticate(v, "trial", "trial");
    for (int i = 2; i < c; ++i) k(atoi(a[i]), 1); k(atoi(a[1]), 1); k(atoi(a[1]), 0); for (int i = 2; i < c; ++i) k(atoi(a[i]), 0); return 0; }
C
C=29 SH=42; k() { "$D/k" "$@"; sleep 0.6; }
s() { input "$1" $((X+$2)) $((Y+$3)); sleep "${4:-0.7}"; }
r() { echo $((161+42*$1)); }; title() { detect 'workspace.activeWindow.caption'; }
HOME="$H" XDG_DATA_HOME="$D/data" XDG_CACHE_HOME="$D/cache" "$BUILD/leven-files" "$H" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3; read -r X Y W V < <(window files); echo "window $X $Y $W $V"
screenshot ft-home
s click 300 200; screenshot ft-recent
input handDrag $((X+100)) $((Y+24)) $((X+140)) $((Y+44)); sleep 0.6; read -r X2 Y2 _ < <(window files); over "a single tab moves the window" [ "$X2" -gt "$X" ]; X=$X2; Y=$Y2
k 20 $C; s doubleClick 340 375 1; over "a new tab opens another folder" equals "$(title)" Dokumenty; screenshot ft-two
k 15 $C; over "Ctrl+Tab goes back to the first one" equals "$(title)" Domů
s click 340 24; over "a click on a tab opens it" equals "$(title)" Dokumenty
s click 60 24; s middleClick 60 24 2>/dev/null
s click 340 24
input handDrag $((X+300)) $((Y+24)) $((X+60)) $((Y+24)); sleep 1; screenshot ft-reordered
s click 60 24; over "a tab can be dragged to another place" equals "$(title)" Dokumenty
k 17 $C; over "Ctrl+W closes only the tab" equals "$(title)" Domů
k 20 $C $SH; over "Ctrl+Shift+T brings it back" equals "$(title)" Dokumenty
# Order: Smlouvy, dopis.odt, nákup.txt
s click 300 "$(r 2)" 1; screenshot ft-text
s click $((W-150)) 250; k 107 $C; input writeOut chleba; sleep 1.4; screenshot ft-edited
input writeOut ba; sleep 1.2
over "text is edited right in the pane" equals "$(cat "$A/nákup.txt" | tr '\n' ' ' | sed 's/ $//')" "mléko chlebaba"
s click 300 "$(r 0)"; head -c 500000000 /dev/urandom > "$A/Smlouvy/film.bin"; sleep 0.5
s toRight 300 "$(r 0)"; s click 360 $(($(r 0)+321)) 0.6; screenshot ft-packing
s click 300 "$(r 3)" 0.3; s toRight 300 "$(r 3)" 0.3; screenshot ft-packing-2
over "the archive being written is not finished yet" [ ! -e "$A/Smlouvy.zip" ]
for i in $(seq 90); do [ -e "$A/Smlouvy.zip" ] && break; sleep 0.15; done; sleep 0.15; screenshot ft-finish; sleep 0.25; screenshot ft-finish-2; sleep 1.5; screenshot ft-packed
over "then the ZIP is there" [ -s "$A/Smlouvy.zip" ]
s toRight 300 "$(r 0)"; s click 360 $(($(r 0)+321)) 0.5; s click 850 "$(r 3)" 0.9; screenshot ft-cancelled
over "the cross in the row cancels it" bash -c "[ ! -e '$A/Smlouvy (2).zip' ] && [ -z \"\$(ls -A '$A' | grep part)\" ]"
s click 90 243 1; s click 300 "$(r 0)" 1; screenshot ft-photo
O() { python3 -c 'import sys; b=open(sys.argv[1],"rb").read(); i=b.find(b"\x01\x12\x00\x03"); print(b[i+9] if i>0 else 0)' "$H/Obrázky/fotka.jpg"; }
cp "$H/Obrázky/fotka.jpg" "$D/former.jpg"
s click $((W-70)) 385 1.2; screenshot ft-rotated; over "rotating a photo changes only its orientation mark" equals "$(O)" 6
s click $((W-210)) 385 1.2; over "and back again" equals "$(O)" 1
over "the picture itself stays the same" bash -c "tail -c 100000 '$H/Obrázky/fotka.jpg' | cmp -s - <(tail -c 100000 '$D/former.jpg')"
s click 90 123 1; screenshot ft-home-2
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|is not a function|Cannot assign' $HOME/record/$NAME-settings.log"
grep -E 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a|Cannot' "$HOME/record/$NAME-settings.log" | sort | uniq -c | head
rm -rf "$D"
