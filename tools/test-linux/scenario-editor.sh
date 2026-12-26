# Text editor with real input: typing, tabs, find, encodings, save as, outside changes
D=$(mktemp -d /tmp/editor-scenario-XXXXXX); H="$D/texts"; mkdir -p "$H"
printf 'Žluťoučký kůň\r\npil „pivo“\r\n' | iconv -f utf-8 -t cp1250 > "$H/flush.txt"; cp "$H/flush.txt" "$D/flush.original"
printf 'jablko a hruska\njablko secondField\n' > "$H/notes.txt"
printf '{\n  "key": "value",\n  "number": 42\n}\n' > "$H/data.json"
[ "${PART:-}" = pad ] && yes '2026-12-23 INFO sluzba=web cas=12ms zprava=Žluťoučký kůň úpěl ďábelské ódy' | head -c 52000000 | head -n -1 > "$H/big.log" &
# The common tool cannot send Ctrl and Shift combinations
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
CTRL=29 SHIFT=42
k() { "$D/k" "$@"; sleep 0.12; }
# Enter 28, Esc 1, Tab 15, Home 102, End 107, right arrow 106
S_=31 Z=44 H_=35 N=49 QQ=16
ed() { leven-editor "$@" >>"$HOME/record/$NAME-settings.log" 2>&1 & fresh=$!; }
kl() { input click $((X+$1)) $((Y+$2)); sleep "${3:-0.3}"; }
wait_for() { for _ in $(seq 1 30); do "$@" >/dev/null 2>&1 && return; sleep 0.1; done; return 1; }
je() { wait_for cmp -s "$1" <(printf "$2"); }
cp1250() { printf "$1" | iconv -f utf-8 -t cp1250 | wait_for_input "$H/flush.txt"; }
wait_for_input() { local c=$(mktemp -p "$D"); cat > "$c"; wait_for cmp -s "$c" "$1"; }
titleBar() { detect 'workspace.activeWindow.caption'; }
Z_="$XDG_STATE_HOME/$ID/editor"

if [ "${PART:-}" != pad ]; then
ed "$H/flush.txt"; is_running=$fresh; sleep 1.6; read -r X Y W V < <(window editor)
# Windows-1250 encoding and Windows line ends must survive editing
k 107 $CTRL; input writeOut konec
over "typing into a file does not change it on disk" cmp -s "$H/flush.txt" "$D/flush.original"
k $S_ $CTRL; over "saving keeps Windows-1250 and CRLF" cp1250 'Žluťoučký kůň\r\npil „pivo“\r\nkonec'
k $Z $CTRL; k $S_ $CTRL; over "undo" cp1250 'Žluťoučký kůň\r\npil „pivo“\r\n'
k $Z $CTRL $SHIFT; k $S_ $CTRL; over "redo" cp1250 'Žluťoučký kůň\r\npil „pivo“\r\nkonec'

ed "$H/data.json" "$H/notes.txt"; sleep 1.2
over "a second launch opens tabs in the same window" eval '! kill -0 $fresh && kill -0 $is_running'
input doubleClick $((X+40)) $((Y+109)); sleep 0.6; input writeOut banan; k $S_ $CTRL
over "double-click selects a word" je "$H/notes.txt" 'banan a hruska\njablko secondField\n'
k 102 $CTRL; for _ in 1 2 3; do k 106 $SHIFT; done; input writeOut x; k $S_ $CTRL
over "selecting with the keyboard" je "$H/notes.txt" 'xan a hruska\njablko secondField\n'
k $Z $CTRL; k $Z $CTRL; k $S_ $CTRL

k $H_ $CTRL; input writeOut a; sleep 0.5; k 15; input writeOut o; screenshot e-replace; kl 923 159 0.6; k 1; k $S_ $CTRL
over "replace all" je "$H/notes.txt" 'joblko o hrusko\njoblko secondField\n'
k $Z $CTRL; k $S_ $CTRL; over "the replacement is undone in one step" je "$H/notes.txt" 'jablko a hruska\njablko secondField\n'

kl 973 66; kl 840 345; kl 973 66; kl 840 309; k 13 $CTRL; k 13 $CTRL
over "line numbers, wrapping and size are remembered" wait_for eval 'grep -q lineNumbers=true "$Z_/view_display.ini" && grep -q wrapLines=false "$Z_/view_display.ini" && grep -q extent=17 "$Z_/view_display.ini"'
screenshot e-dark
apply dark false; k $H_ $CTRL; sleep 0.4; screenshot e-light-searching; k 1; apply dark true

printf 'zvenku\n' > "$H/notes.txt"; sleep 0.8; k 107 $CTRL; input writeOut a; k $S_ $CTRL
over "a clean file changed outside is reloaded" je "$H/notes.txt" 'zvenku\na'
input writeOut b; printf 'foreign\n' > "$H/notes.txt"; sleep 0.8; k $S_ $CTRL; screenshot e-changed
over "saving does not overwrite someone else's change" je "$H/notes.txt" 'foreign\n'
kl 720 113 0.8; input writeOut c; k $S_ $CTRL
over "reload from disk and keep typing" je "$H/notes.txt" 'foreign\nc'

k $S_ $CTRL $SHIFT; sleep 1.5; input writeOut kopie; input key_cap enter; sleep 0.8
over "save as" wait_for cmp -s "$H/kopie.txt" "$H/notes.txt"
over "the tab took the new name" equals "$(titleBar)" "kopie.txt – Textový editor"

over "the editor is running" kill -0 $is_running
kill $is_running; rm -rf "$D"
else
printf 'jablko a hruska\n' > "$H/kopie.txt"
ed "$H/kopie.txt"; is_running=$fresh; sleep 1.6; read -r X Y W V < <(window editor)
# Crash while typing: the file stays whole, unsaved text returns
cp "$H/kopie.txt" "$D/pred"; k 107 $CTRL
abeceda=abcdefghijklmnopqrstuvwxyzabcdefghij; echo 0 > "$D/sent"
( for i in $(seq 0 35); do input writeOut ${abeceda:$i:1}; echo $((i+1)) > "$D/sent"; done ) & isTyping=$!
for _ in $(seq 1 100); do [ "$(cat "$D/sent")" -ge 12 ] 2>/dev/null && break; sleep 0.1; done
sent=$(cat "$D/sent"); sleep 0.3; kill -9 $is_running; wait $isTyping
over "after a kill the file on disk is untouched" cmp -s "$H/kopie.txt" "$D/pred"
ed; is_running=$fresh; sleep 1.6; read -r X Y W V < <(window editor)
over "after a crash the tab comes back" equals "$(titleBar)" "kopie.txt – Textový editor"
screenshot e-po-padu; k $S_ $CTRL; sleep 0.3
added=$(tail -c +$(($(stat -c %s "$D/pred")+1)) "$H/kopie.txt")
over "after a crash the typed text comes back (sent before the kill: $sent characters, came back: ${#added})" eval '[ ${#added} -ge $sent ] && [[ $abeceda == "$added"* ]] && cmp -s -n $(stat -c %s "$D/pred") "$D/pred" "$H/kopie.txt"'

k $N $CTRL; input writeOut rozepsano; sleep 0.3; k $QQ $CTRL; sleep 1
over "Ctrl+Q quits without asking" eval '! kill -0 $is_running'
ed; is_running=$fresh; sleep 1.6; read -r X Y W V < <(window editor)
over "an unsaved new tab survives closing" equals "$(titleBar)" "rozepsano – Textový editor"

# Shift+Tab unindents next to emoji too and the cursor stays at its letter
printf '\t😀 ahoj\nb\n' > "$H/emoji.txt"; ed "$H/emoji.txt"; sleep 1.2
k 102 $CTRL; k 106; k 106; k 15 $SHIFT; input writeOut x; k $S_ $CTRL
over "Shift+Tab removes indentation and keeps the cursor in place" je "$H/emoji.txt" '😀x ahoj\nb\n'

# 50 MB: the window must respond while opening (calls are served by the render thread)
ping() { gdbus call --session -t 10 -d "$ID.editor" -o "/$(echo "$ID" | tr . /)/editor" -m org.freedesktop.Application.Activate '{}'; }
ed "$H/big.log"; longest=0
for _ in $(seq 1 15); do t=$(date +%s%N); ping >/dev/null 2>&1; t=$((($(date +%s%N)-t)/1000000)); [ $t -gt $longest ] && longest=$t; sleep 0.05; done
over "50 MB: the window responds, at worst in $longest ms" [ $longest -lt 500 ]
sleep 0.5; k 107 $CTRL; sleep 0.5; input writeOut konec; screenshot e-big; k $S_ $CTRL
over "50 MB: typing at the end and saving" wait_for eval '[ "$(tail -c 5 "$H/big.log")" = konec ]'
over "the editor is running" kill -0 $is_running
echo "memory with 50 MB: $(($(ps -o rss= -p $is_running)/1024)) MB"
kill $is_running; rm -rf "$D"
fi
