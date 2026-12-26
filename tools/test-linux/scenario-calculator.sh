# Calculator by clicks and keys: math, percent, errors, history, conversions, scientific
D=$(mktemp -d); L="$D/log"; : > "$L"
export QT_LOGGING_RULES="leven.calculator.debug=true" QT_MESSAGE_PATTERN="%{message}"
STATUS="$XDG_STATE_HOME/$ID.calculator"
# Digits, numpad and shortcuts, the common vstup.c cannot; English layout
cat > "$D/o.c" <<'C'
#include "fake-input.h"
#include <linux/input-event-codes.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#define F(j) org_kde_kwin_fake_input_##j
static struct org_kde_kwin_fake_input *v; static struct wl_display *d;
static void je(void *x, struct wl_registry *r, uint32_t i, const char *j, uint32_t w) { if (!strcmp(j, "org_kde_kwin_fake_input")) v = wl_registry_bind(r, i, &org_kde_kwin_fake_input_interface, 4); }
static void missing(void *x, struct wl_registry *r, uint32_t i) {}
static const struct wl_registry_listener p = {je, missing};
static void h(int ms) { wl_display_roundtrip(d); usleep(ms * 1000); }
static void kl(int k, int m) { if (m) { F(keyboard_key)(v, m, 1); h(10); } F(keyboard_key)(v, k, 1); h(12); F(keyboard_key)(v, k, 0); h(12); if (m) { F(keyboard_key)(v, m, 0); h(10); } }
static void character(char c, int m) {
    static const char *keyRows[] = {"1234567890-=", "qwertyuiop", "asdfghjkl", "zxcvbnm,./"}, *too_large = "!@#$%^&*()_+"; static const int z[] = {KEY_1, KEY_Q, KEY_A, KEY_Z};
    const char *q = strchr(too_large, c); if (q) { kl(KEY_1 + (int)(q - too_large), KEY_LEFTSHIFT); return; }
    if (c == ' ') { kl(KEY_SPACE, m); return; }
    for (int i = 0; i < 4; ++i) if ((q = strchr(keyRows[i], c))) kl(z[i] + (int)(q - keyRows[i]), m);
}
static void num(char c) {
    static const char *j = "0123456789.+-*/="; static const int k[] = {KEY_KP0, KEY_KP1, KEY_KP2, KEY_KP3, KEY_KP4, KEY_KP5, KEY_KP6, KEY_KP7, KEY_KP8, KEY_KP9, KEY_KPDOT, KEY_KPPLUS, KEY_KPMINUS, KEY_KPASTERISK, KEY_KPSLASH, KEY_KPENTER};
    const char *q = strchr(j, c); if (q) kl(k[q - j], 0);
}
/* click x y | toRight x y | writeOut text | num text | ctrl k | shift k | k name | wait ms */
int main(int n, char **a) {
    static const struct { const char *j; int k; } jm[] = {{"enter", KEY_ENTER}, {"esc", KEY_ESC}, {"back", KEY_BACKSPACE}, {"erase", KEY_DELETE}, {"home", KEY_HOME}, {"end", KEY_END}, {"toLeft", KEY_LEFT}, {"toRight", KEY_RIGHT}, {"down", KEY_DOWN}, {"up", KEY_UP}, {"tab", KEY_TAB}, {"numlock", KEY_NUMLOCK}, {"f10", KEY_F10}};
    d = wl_display_connect(NULL); if (!d) return 1;
    wl_registry_add_listener(wl_display_get_registry(d), &p, NULL); wl_display_roundtrip(d); if (!v) return 1;
    F(authenticate)(v, "trial", "trial"); h(5);
    for (int i = 1; i < n; ++i) {
        const char *c = a[i];
        if (!strcmp(c, "click") || !strcmp(c, "toRight")) { int t = *c == 'p' ? BTN_RIGHT : BTN_LEFT; F(pointer_motion_absolute)(v, wl_fixed_from_int(atoi(a[i + 1])), wl_fixed_from_int(atoi(a[i + 2]))); h(20); F(button)(v, t, 1); h(20); F(button)(v, t, 0); h(20); i += 2; }
        else if (!strcmp(c, "wait")) h(atoi(a[++i]));
        else if (!strcmp(c, "writeOut")) for (const char *q = a[++i]; *q; ++q) character(*q, 0);
        else if (!strcmp(c, "num")) for (const char *q = a[++i]; *q; ++q) num(*q);
        else { int m = !strcmp(c, "ctrl") ? KEY_LEFTCTRL : !strcmp(c, "shift") ? KEY_LEFTSHIFT : 0; const char *co = a[++i]; if (!co[1]) character(*co, m); else for (int k = 0; k < 13; ++k) if (!strcmp(co, jm[k].j)) kl(jm[k].k, m); }
    }
    h(5); return 0;
}
C
gcc -w -I"$BUILD" -o "$D/o" "$D/o.c" "$BUILD/fake-input.c" -lwayland-client || echo "FAIL test driver did not compile"
o() { "$D/o" "$@"; }
# Like the common over, on failure also shows the display
over() { local description=$1 v; shift; if v=$("$@" 2>/dev/null); then echo "OK    $description"; else echo "FAIL  $description"; [ -z "$v" ] || echo "$v"; fi; }
open_up() { "$@" >>"$L" 2>&1 & k=$!; sleep 1.8; read -r X Y W H < <(window calculator); Y=$((Y+42)); H=$((H-42)); }
closeUp() { kill $k; wait $k 2>/dev/null; sleep 0.2; }
# ma expression result: last display value, thousands spaces as plain ones
ma() { local i j; for i in $(seq 1 15); do j=$(grep '^display' "$L" | tail -1 | sed 's/^display //; s/\xc2\xa0/ /g'); [ "$j" = "$1 → $2" ] && return 0; sleep 0.1; done; echo "   je: $j"; false; }
clipboard() { local i; for i in 1 2 3 4 5; do [ "$(grep '^clipboard' "$L" | tail -1)" = "clipboard $1" ] && return 0; sleep 0.1; done; grep '^clipboard' "$L" | tail -1; false; }
# t column row…: clicks keys by grid position (from zero) for the current mode
t() { local s=4 r=5 kh; [ "$MODE" = 1 ] && s=5 r=8; kh=$((H-48-$([ "$MODE" = 1 ] && echo 128 || echo 168))); [ $kh -gt $((r*72+(r-1)*4+16)) ] && kh=$((r*72+(r-1)*4+16))
  local a=(); while [ $# -gt 1 ]; do a+=(click $((X+8+(W-16)*(2*$1+1)/(2*s))) $((Y+H-kh+8+(kh-16)*(2*$2+1)/(2*r)))); shift 2; done; o "${a[@]}"; }
bookmark() { o click $((X+$1)) $((Y+24)) wait 200; }

MODE=0; open_up leven-calculator
echo "window: $W $H"; over "the window is 360 × 560" equals "$W $H" "360 560"
t 0 3 1 3 2 3 3 3 0 2; over "clicking 123 + 4, the result already while typing" ma "123+4" "127"
t 3 4; over "equals" grep -q "S	127E0	123+4" "$STATUS/history"
o k esc writeOut "200+10%"; over "200 + 10 % = 220" ma "200+10%" "220"
o k esc writeOut "200*10%"; over "200 × 10 % = 20" ma "200×10%" "20"
o k esc writeOut "0.1+0,2" k enter; over "0,1 + 0,2 is exactly 0,3, comma and dot" ma "0,1+0,2" "0,3"
over "0,3 is exact inside too" grep -q "S	3E-1	0.1+0.2" "$STATUS/history"
o k numlock num "12.5*4="; over "numeric keypad, a new expression starts after a result" ma "12,5×4" "50"
o writeOut "/8"; over "an operator continues with the result" ma "50÷8" "6,25"
o k esc writeOut "1/3" k enter writeOut "*3"; over "a third times three is one again" ma "0,333333333333333×3" "1"
o k esc writeOut "1234567*2+15"; screenshot k-ordinary
o k home k toRight writeOut "9" k erase; over "editing inside the expression with the cursor" ma "1934567×2+15" "3 869 149"
o k end k back writeOut "0"; over "deleting at the end" ma "1934567×2+10" "3 869 144"
o click $((X+W-20)) $((Y+48+168-60-22)) k toLeft k toLeft k back; over "clicking into the expression puts the cursor there" ma "1934567×210" "406 259 070"
o ctrl z; over "Ctrl+Z restores what was deleted" ma "1934567×2+10" "3 869 144"
o k esc writeOut "5+5/0"; o k enter; over "division by zero says why" ma "5+5÷0" "Nulou nejde dělit."
screenshot k-error
o k back writeOut "2"; over "after a fix it calculates again right away" ma "5+5÷2" "7,5"
o k esc writeOut "5+" k enter; over "an unfinished expression says what is missing" ma "5+" "Výraz není dokončený, na konci něco chybí."
o k esc writeOut "9^9^9"; over "a huge result immediately" ma "9^9^9" "≈4,28124773175747 × 10^369693099"
o k enter; screenshot k-huge
o k esc writeOut "1234,5*1000" k enter ctrl c; over "Ctrl+C copies the result without spaces" clipboard "1234500"
o k esc ctrl v; over "paste from the clipboard" ma "1234500" "1 234 500"
o click $((X+W-26)) $((Y+24)) wait 300; screenshot k-history
o click $((X+150)) $((Y+48+168+40+60+30)) wait 200; over "clicking in history brings back an older calculation" ma "9^9^9" "≈4,28124773175747 × 10^369693099"
o writeOut "/9^9^9"; over "and you can keep calculating with it" ma "4,28124773175747E369693099÷9^9^9" "1"
closeUp; open_up leven-calculator
o ctrl h wait 200 click $((X+150)) $((Y+48+168+40+30)) wait 200; over "history survives a restart" ma "1234,5×1000" "1 234 500"
o ctrl h wait 200 click $((X+W-26)) $((Y+48+168+20)) wait 200; over "history can be cleared" equals "$(cat "$STATUS/history")" "calculator 1"
screenshot k-erased
o click $((X+60)) $((Y+48+168+40+16+34+12)) wait 200; over "clearing can be undone" grep -q "1234.5×1000" "$STATUS/history"
o k esc k esc

bookmark 118; MODE=1
t 0 0 2 6 0 7 1 3; over "sin(30) by clicking in degrees" ma "sin(30)" "0,5"
o writeOut "+"; t 2 2 0 5; over "square root" ma "sin(30)+√4" "2,5"
screenshot k-scientific
o k esc writeOut "sin(pi/2)" click $((X+W-80)) $((Y+24)) wait 200; over "switching to radians" ma "sin(pi÷2)" "1"
o k esc writeOut "2+3*(4-1)^2!"; over "precedence, parentheses, powers, factorial" ma "2+3×(4−1)^2!" "29"
o k esc writeOut "ln(e)+log(1000)"; over "logarithms" ma "ln(e)+log(1000)" "4"
o k esc writeOut "tg(" k back; over "backspace deletes the whole function name" ma "" ""

bookmark 196; MODE=2
o writeOut "5"; over "5 km to miles" ma "5" "≈3,106855961"
screenshot k-conversions
o click $((X+W-26)) $((Y+48+26)) wait 200; over "swapping units" ma "5" "8,04672"
o click $((X+80)) $((Y+48+26)) wait 300; screenshot k-quantities
o k down k down k enter wait 200 k esc writeOut "100"; over "temperature by keyboard selection: 100 °C" ma "100" "212"
o click $((X+48)) $((Y+48+168-8-52-22)) wait 300; screenshot k-units
o k esc k esc writeOut "-300" k enter; over "below absolute zero" ma "−300" "Nic nemůže být chladnější než absolutní nula."
o k esc writeOut "10+90"; closeUp; open_up leven-calculator
o writeOut "36,6"; over "mode, quantity and units are remembered" ma "36,6" "97,88"

apply dark false; screenshot k-lightSet-conversions
bookmark 40; MODE=0; o writeOut "1250*1,21" k enter; screenshot k-lightSet
bookmark 118; MODE=1; screenshot k-lightSet-scientific
o ctrl 1; detect "workspace.activeWindow.frameGeometry={x:100,y:100,width:900,height:700}" >/dev/null; sleep 0.8; screenshot k-wide
apply dark true; detect "workspace.activeWindow.frameGeometry={x:100,y:100,width:320,height:522}" >/dev/null; sleep 0.8; X=100 Y=142; bookmark 118; screenshot k-smallest
over "the calculator runs the whole time" kill -0 $k
# tee /dev/stderr would truncate the whole log, hence a custom function
noErrors() { ! grep -vE '^(display|clipboard)|tesser' "$L"; }
over "no QML errors" noErrors
closeUp; rm -rf "$D"
