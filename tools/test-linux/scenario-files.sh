# Files with real input: folder, rename, copy, conflict, trash, undo, grid; temporary home
D=$(mktemp -d /tmp/files-scenario-XXXXXX); H="$D/home_place"; TRASH="$D/data/Trash"
mkdir -p "$H"/{Plocha,Dokumenty/Smlouvy,Dokumenty/Faktury,Stažené,Hudba,Obrázky,Videa} "$D/data"
printf 'XDG_DESKTOP_DIR="%s/Plocha"\nXDG_DOCUMENTS_DIR="%s/Dokumenty"\nXDG_DOWNLOAD_DIR="%s/Stažené"\nXDG_MUSIC_DIR="%s/Hudba"\nXDG_PICTURES_DIR="%s/Obrázky"\nXDG_VIDEOS_DIR="%s/Videa"\n' "$H" "$H" "$H" "$H" "$H" "$H" > "$XDG_CONFIG_HOME/user-dirs.dirs"
( cd "$H/Dokumenty"; echo starý > poznamky.txt; echo nový > Smlouvy/poznamky.txt; head -c 245000 /dev/urandom > "nájemní smlouva 2.pdf"; head -c 1900000 /dev/urandom > "nájemní smlouva 10.pdf"
  head -c 48000 /dev/zero > "Rozpočet domácnosti.ods"; echo x > "článek.odt"; echo x > "Řidičský průkaz.jpg.txt"; echo a > Faktury/a; echo b > Faktury/b; touch -d "2026-11-03 9:15" "článek.odt"; touch -d yesterday "Rozpočet domácnosti.ods"
  for t in mint blue purple raspberry apricot stone; do cp "$(dirname "$SCENARIO")/../../design/wallpapers/$t.jpg" "$H/Obrázky/Wallpaper $t.jpg" 2>/dev/null; done )
# The common tool cannot do Ctrl keys and Ctrl-clicks
cat > "$D/k.c" <<'C'
#include "fake-input.h"
#include <linux/input-event-codes.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static struct org_kde_kwin_fake_input *v; static struct wl_display *d;
static void n(void *x, struct wl_registry *r, uint32_t i, const char *j, uint32_t w) { if (!strcmp(j, "org_kde_kwin_fake_input")) v = wl_registry_bind(r, i, &org_kde_kwin_fake_input_interface, 4); }
static void z(void *x, struct wl_registry *r, uint32_t i) {}
static const struct wl_registry_listener p = {n, z};
static void h(void) { wl_display_roundtrip(d); usleep(25000); }
static void k(int c, int s) { org_kde_kwin_fake_input_keyboard_key(v, c, s); h(); }
int main(int c, char **a) { /* k code [modifier…] | k click x y */
    d = wl_display_connect(NULL); wl_registry_add_listener(wl_display_get_registry(d), &p, NULL); wl_display_roundtrip(d);
    org_kde_kwin_fake_input_authenticate(v, "trial", "trial"); h();
    if (!strcmp(a[1], "click")) { k(KEY_LEFTCTRL, 1); org_kde_kwin_fake_input_pointer_motion_absolute(v, wl_fixed_from_int(atoi(a[2])), wl_fixed_from_int(atoi(a[3]))); h(); org_kde_kwin_fake_input_button(v, BTN_LEFT, 1); h(); org_kde_kwin_fake_input_button(v, BTN_LEFT, 0); h(); k(KEY_LEFTCTRL, 0); return 0; }
    for (int i = 2; i < c; ++i) k(atoi(a[i]), 1);
    k(atoi(a[1]), 1); k(atoi(a[1]), 0);
    for (int i = 2; i < c; ++i) k(atoi(a[i]), 0);
    return 0;
}
C
gcc -w -I"$BUILD" -o "$D/k" "$D/k.c" "$BUILD/fake-input.c" -lwayland-client
C=29 S=42 A=56; k() { "$D/k" "$@"; sleep 0.35; }
s() { local a=$1; shift; input "$a" $((X+$1)) $((Y+42+$2)); sleep "${3:-0.35}"; }
ma() { [ "$(cat "$1")" = "$2" ]; }
blankTab() { [ -z "$(ls -A "$1")" ]; }
# Real program name, to tell it from other windows
launchFiles() { HOME="$H" XDG_DATA_HOME="$D/data" XDG_CACHE_HOME="$D/cache" leven-files "$@" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 2; read -r X Y W V < <(window files); }
launchFiles "$H"
# List rows: first center at 108, then every 40; sidebar 184
r() { echo $((84+4+20+40*$1)); }
s doubleClick 300 "$(r 0)" 0.6
screenshot s-list
k 49 $C $S; input writeOut smlouvy; k 28
over "new folder and naming in place" [ -d "$H/Dokumenty/smlouvy" ]
# Order: Faktury, smlouvy, Smlouvy (same name, lowercase first)
s click 300 "$(r 1)"; k 60; input writeOut archiv; k 28
over "rename with F2" [ -d "$H/Dokumenty/archiv" ]
over "Enter while renaming does not open the folder" [ "$(detect 'workspace.activeWindow.caption')" = Dokumenty ]
k 44 $C; over "undo rename" [ -d "$H/Dokumenty/smlouvy" ]
k 44 $C $S; over "redo" [ -d "$H/Dokumenty/archiv" ]
s doubleClick 300 "$(r 2)" 0.6; s click 300 "$(r 0)"; k 46 $C; k 103 $A; k 47 $C; sleep 0.5
screenshot s-conflict
k 28; sleep 0.4
over "conflict: keep both" ma "$H/Dokumenty/poznamky (2).txt" nový
over "conflict: original stayed" ma "$H/Dokumenty/poznamky.txt" starý
k 47 $C; sleep 0.4; k 15; k 28; sleep 0.4
over "conflict: replace" ma "$H/Dokumenty/poznamky.txt" nový
over "replaced file is in trash" ma "$TRASH/files/poznamky.txt" starý
k 44 $C; sleep 0.3; over "undo replace" ma "$H/Dokumenty/poznamky.txt" starý
s click 300 "$(r 0)"; "$D/k" click $((X+300)) $((Y+42+$(r 1))); sleep 0.3
screenshot s-selection
k 111; over "trash: both folders disappeared" [ ! -e "$H/Dokumenty/archiv" -a ! -e "$H/Dokumenty/Faktury" ]
over "trash: record per freedesktop" grep -q "^Path=$H/Dokumenty/Faktury$" "$TRASH/info/Faktury.trashinfo"
k 44 $C; over "restore from trash" ma "$H/Dokumenty/Faktury/b" b
s click 800 600; s click 300 "$(r 3)"; input stroke $((X+290)) $((Y+42+$(r 3))) $((X+300)) $((Y+42+$(r 0))); sleep 0.6
over "dragging into folder moves" [ "$(ls "$H/Dokumenty/archiv" | wc -l)" = 1 ]
k 44 $C; over "undo drag" blankTab "$H/Dokumenty/archiv"
echo z > "$H/Dokumenty/000 zvenčí.txt"; sleep 0.5; s toRight 300 "$(r 3)"; screenshot s-menu; k 1
k 111 $S; screenshot s-eraseAfter; k 1; over "Esc deletes nothing" [ -e "$H/Dokumenty/000 zvenčí.txt" ]
k 111 $S; k 15; k 28; sleep 0.3; over "permanent delete" [ ! -e "$H/Dokumenty/000 zvenčí.txt" ]
k 33 $C; input writeOut poznamky; sleep 0.7; screenshot s-searching; k 1
s click 90 "$((48+8+2+38*5+16))" 0.5; s click $((W-108)) 24 1.2
input dragHold $((X+W-30)) $((Y+42+400)) $((X+W-300)) $((Y+42+80)) & sleep 1.8; screenshot s-grid; wait $!; sleep 0.3
apply dark false; screenshot s-grid-lightSet
s click 90 "$((48+8+2+38*2+16))" 0.5; screenshot s-light
s click 90 "$((48+8+2+38*7+16))" 0.5; screenshot s-trash
s toRight 300 "$(r 0)"; s click 340 "$(($(r 0)+24))" 0.6; screenshot s-restoring; k 28; sleep 0.4
over "restore from trash next to a taken name" ma "$H/Dokumenty/poznamky (3).txt" nový
over "restore did not overwrite the original" ma "$H/Dokumenty/poznamky.txt" starý
over "trash is empty after restore" blankTab "$TRASH/info"
over "Files is running" here -f "leven-files $H"
closeHere -f "leven-files $H"; rm -rf "$D"
