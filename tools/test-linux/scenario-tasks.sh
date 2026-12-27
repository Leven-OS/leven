# Task manager with real input: list, search, end, system protection, performance
D=$(mktemp -d); L="$D/log"; : > "$L"
export DBUS_SYSTEM_BUS_ADDRESS=$(bus "$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet/bus.conf")
"$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)" PowerProfiles > "$D/standIns" 2>&1 &
export QT_LOGGING_RULES="leven.tasks.debug=true" QT_MESSAGE_PATTERN="%{message}"
A=zu-$$ B=zz-$$ C=zs-$$
mkdir -p "$D/bin" "$XDG_DATA_HOME/applications"
# A copy of bash: sleep is a multi-call binary and will not run under another name
cp "$(command -v bash)" "$D/bin/$A"; cp "$(command -v bash)" "$D/bin/$B"; cp "$(command -v bash)" "$D/bin/$C"
printf '[Desktop Entry]\nType=Application\nName=Zkouška úloh\nIcon=accessories-text-editor\nExec=%s\n' "$A" > "$XDG_DATA_HOME/applications/trial-a.desktop"
printf '[Desktop Entry]\nType=Application\nName=Zkouška zámrz\nIcon=accessories-calculator\nExec=%s\n' "$B" > "$XDG_DATA_HOME/applications/trial-b.desktop"
"$D/bin/$A" -c 'while :; do sleep 1; done' & pa=$!
# This one ignores the termination request
"$D/bin/$B" -c 'trap "" TERM; while :; do sleep 1; done' & pb=$!
printf '[Desktop Entry]\nType=Application\nName=Zkouška sama\nIcon=accessories-calculator\nExec=%s\n' "$C" > "$XDG_DATA_HOME/applications/trial-c.desktop"
"$D/bin/$C" -c 'trap "" TERM; while :; do sleep 1; done' & pc=$!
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
    static const struct { const char *j; int k; } jm[] = {{"enter", KEY_ENTER}, {"esc", KEY_ESC}, {"back", KEY_BACKSPACE}, {"erase", KEY_DELETE}, {"home", KEY_HOME}, {"end", KEY_END}, {"toLeft", KEY_LEFT}, {"toRight", KEY_RIGHT}, {"down", KEY_DOWN}, {"up", KEY_UP}, {"tab", KEY_TAB}, {"numlock", KEY_NUMLOCK}, {"f10", KEY_F10}, {"clamp", KEY_SPACE}};
    d = wl_display_connect(NULL); if (!d) return 1;
    wl_registry_add_listener(wl_display_get_registry(d), &p, NULL); wl_display_roundtrip(d); if (!v) return 1;
    F(authenticate)(v, "trial", "trial"); h(5);
    for (int i = 1; i < n; ++i) {
        const char *c = a[i];
        if (!strcmp(c, "click") || !strcmp(c, "toRight")) { int t = *c == 'p' ? BTN_RIGHT : BTN_LEFT; F(pointer_motion_absolute)(v, wl_fixed_from_int(atoi(a[i + 1])), wl_fixed_from_int(atoi(a[i + 2]))); h(20); F(button)(v, t, 1); h(20); F(button)(v, t, 0); h(20); i += 2; }
        else if (!strcmp(c, "wait")) h(atoi(a[++i]));
        else if (!strcmp(c, "writeOut")) for (const char *q = a[++i]; *q; ++q) character(*q, 0);
        else if (!strcmp(c, "num")) for (const char *q = a[++i]; *q; ++q) num(*q);
        else { int m = !strcmp(c, "ctrl") ? KEY_LEFTCTRL : !strcmp(c, "shift") ? KEY_LEFTSHIFT : 0; const char *co = a[++i]; if (!co[1]) character(*co, m); else for (int k = 0; k < 14; ++k) if (!strcmp(co, jm[k].j)) kl(jm[k].k, m); }
    }
    h(5); return 0;
}
C
gcc -w -I"$BUILD" -o "$D/o" "$D/o.c" "$BUILD/fake-input.c" -lwayland-client || echo "FAIL test driver did not compile"
o() { "$D/o" "$@"; }
# waiting pattern [tenths]: waits until the pattern appears in the app log
waiting() { local i; for i in $(seq 1 ${2:-30}); do grep -q "$1" "$L" && return 0; sleep 0.1; done; tail -3 "$L"; false; }
isDead() { local i; for i in $(seq 1 20); do kill -0 $1 2>/dev/null || return 0; sleep 0.1; done; false; }
count() { grep -c "$1" "$L"; }
search() { o ctrl f writeOut "$1" k enter wait 500; }

leven-tasks >>"$L" 2>&1 & u=$!; sleep 2
read -r X Y W H < <(window tasks); Y=$((Y+42)); H=$((H-42))
echo "window: $W $H"; over "test programs are running" kill -0 $pa $pb
over "window opened" test "$W" -ge 640
over "app list was measured" waiting "^measurement 3 line_count" 40
o click $((X+500)) $((Y+48+300)) wait 200; screenshot u-apps

search "zkouska uloh"; over "search without diacritics finds and selects the app" waiting "^selection Zkouška úloh a:trial-a"
o k enter wait 300; over "Enter opens app details" waiting "^details open"; screenshot u-details
o click $((X+W-190)) $((Y+H-62)) wait 600; over "Show processes of this app filters Processes" waiting "^filterApp trial-a"; screenshot u-app-processes
o click $((X+W-64)) $((Y+48+22)) wait 500; over "Show all clears app filter" waiting "^filterApp clear"
o ctrl 1 wait 800; search "zkouska uloh"
o k erase wait 400; over "Delete asks first" waiting "^dialog Ukončit „Zkouška úloh“"
screenshot u-confirm
o k enter wait 300; over "Cancel is first, Enter ends nothing" kill -0 $pa
o k erase wait 300 k tab k enter; over "after confirmation the app quits gracefully" isDead $pa
over "and the window reports it" waiting "^terminated Zkouška úloh"

o k esc; search "zkouska zamrz"; o k erase wait 300 k tab k enter
over "if it does not obey, force quit is offered after 5 s" waiting "^notResponding Zkouška zámrz" 70
over "and keeps running meanwhile" kill -0 $pb
sleep 0.4; screenshot u-vynutit
o k tab k enter; over "force quit closes it" isDead $pb
over "end notice" waiting "^terminated Zkouška zámrz"

o k esc; search "zkouska sama"; o k erase wait 300 k tab k enter; waiting "^notResponding Zkouška sama" 70; sleep 0.3
kill -9 $pc; waiting "^terminated Zkouška sama"; sleep 0.3; n=$(count "^selection Správce úloh"); search "spravce"
over "when the program exits by itself the question disappears" test "$(count "^selection Správce úloh")" -gt "$n"

o k esc ctrl 3 wait 1800; screenshot u-processes
search "kwin_wayland"; over "system component can be selected" waiting "^selection kwin_wayland"
n=$(count "^dialog"); o k erase wait 500; over "but cannot be ended" equals "$(count "^dialog")" "$n"
o k esc; search "leven-tasks"; o k erase wait 500; over "does not end itself" equals "$(count "^dialog")" "$n"
# tree: right segment of List/Tree switch left of the end button
o k esc click $((X+W-117)) $((Y+24)) wait 700; over "tree shows who started whom" grep -q "^tree=true" "$XDG_STATE_HOME/$ID.tasks/options.ini"; screenshot u-tree
o click $((X+W-200)) $((Y+24))

# Mouse selection: the filtered list has one row, ourselves (status card is hidden when calm)
o ctrl 1 wait 1500 ctrl f writeOut "spravce" wait 700; n=$(count "^selection Správce úloh"); o click $((X+500)) $((Y+48+57)) wait 500; over "click selects row" test "$(count "^selection Správce úloh")" -gt "$n"; screenshot u-click
o k enter wait 300; over "Details opens on selected row" waiting "^details open"
o k esc wait 300; over "Escape closes Details" waiting "^details closed"
o k esc wait 300
o ctrl 2 wait 3000; screenshot u-performance
o click $((X+W-110)) $((Y+48+360)) wait 1200; screenshot u-profile
o click $((X+W/2)) $((Y+48+297)) wait 1200; over "power mode can be switched" grep -q "Set ActiveProfile = performance" "$D/standIns"
o click $((X+W-110)) $((Y+48+296)) wait 400; over "Show individual cores expands core bars" waiting "^cores shown"; screenshot u-cores
detect "workspace.activeWindow.minimized=true" >/dev/null; sleep 1.5; n=$(count "^measurement"); sleep 3.2
over "minimized window reads nothing" equals "$(count "^measurement")" "$n"
detect "workspace.stackingOrder.filter(w=>String(w.resourceClass).includes('tasks')).forEach(w=>{w.minimized=false;workspace.activeWindow=w})" >/dev/null; sleep 2
over "reads on after restore" test "$(count "^measurement")" -gt "$n"

apply dark false; o ctrl 1 wait 2000; screenshot u-light-apps
o ctrl 2 wait 2500; screenshot u-light-performance
detect "workspace.activeWindow.frameGeometry={x:100,y:100,width:640,height:462}" >/dev/null; o ctrl 3 wait 1800; screenshot u-smallest
over "manager runs the whole time" kill -0 $u
noErrors() { grep -vE '^(measurement|selection|dialog|terminate|terminated|notResponding|by_force|spi|details|filterApp|cores)|tesser' "$L" >"$FOLDER/tasks-errors.txt"; [ ! -s "$FOLDER/tasks-errors.txt" ]; }
over "no QML errors" noErrors
kill $u; wait $u 2>/dev/null
kill -9 $pa $pb $pc 2>/dev/null; rm -rf "$D"
