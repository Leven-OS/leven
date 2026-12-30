/* Real clicks and typing into the test KWin via fake-input: click, toRight, relocate, writeOut, key name */
#include "fake-input.h"
#include <linux/input-event-codes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static struct org_kde_kwin_fake_input *v;
static struct wl_display *d;
static void found(void *x, struct wl_registry *r, uint32_t id, const char *j, uint32_t ver) {
    if (!strcmp(j, "org_kde_kwin_fake_input")) v = wl_registry_bind(r, id, &org_kde_kwin_fake_input_interface, ver < 4 ? ver : 4);
}
static void disappeared(void *x, struct wl_registry *r, uint32_t id) {}
static const struct wl_registry_listener listener = {found, disappeared};
static void done(void) { wl_display_roundtrip(d); usleep(40000); }
static void key_cap(int k) { org_kde_kwin_fake_input_keyboard_key(v, k, 1); done(); org_kde_kwin_fake_input_keyboard_key(v, k, 0); done(); }
int main(int n, char **a) {
    static const char *keyRows[] = {"qwertyuiop", "asdfghjkl", "zxcvbnm", "1234567890"};
    static const int rowBegins[] = {KEY_Q, KEY_A, KEY_Z, KEY_1};
    d = wl_display_connect(NULL);
    if (!d || n < 3) return fprintf(stderr, "vstup: missing KWin or parameters\n"), 1;
    wl_registry_add_listener(wl_display_get_registry(d), &listener, NULL);
    wl_display_roundtrip(d);
    if (!v) return fprintf(stderr, "vstup: KWin did not allow input\n"), 1;
    org_kde_kwin_fake_input_authenticate(v, "trial", "automated test");
    if (!strcmp(a[1], "hold")) { done(); sleep(atoi(a[2])); return 0; }
    if (n == 8) { // strokeHold x1 y1 overX overY x2 y2: rests over the middle point, then drops
        int c[6]; for (int i = 0; i < 6; ++i) c[i] = atoi(a[2 + i]);
        org_kde_kwin_fake_input_pointer_motion_absolute(v, wl_fixed_from_int(c[0]), wl_fixed_from_int(c[1])); done();
        org_kde_kwin_fake_input_button(v, BTN_LEFT, 1); done();
        for (int part = 0; part < 2; ++part) {
            const int *f = c + 2 * part, *t = f + 2;
            for (int i = 1; i <= 20; ++i) { org_kde_kwin_fake_input_pointer_motion_absolute(v, wl_fixed_from_int(f[0] + (t[0] - f[0]) * i / 20), wl_fixed_from_int(f[1] + (t[1] - f[1]) * i / 20)); done(); }
            for (int i = 0; i < 30; ++i) { org_kde_kwin_fake_input_pointer_motion_absolute(v, wl_fixed_from_int(t[0] + i % 3), wl_fixed_from_int(t[1])); done(); }
        }
        org_kde_kwin_fake_input_button(v, BTN_LEFT, 0); done();
    } else if (n == 6) {
        int x1 = atoi(a[2]), y1 = atoi(a[3]), x2 = atoi(a[4]), y2 = atoi(a[5]);
        org_kde_kwin_fake_input_pointer_motion_absolute(v, wl_fixed_from_int(x1), wl_fixed_from_int(y1)); done();
        org_kde_kwin_fake_input_button(v, BTN_LEFT, 1); done();
        for (int i = 1; i <= 20; ++i) { org_kde_kwin_fake_input_pointer_motion_absolute(v, wl_fixed_from_int(x1 + (x2 - x1) * i / 20), wl_fixed_from_int(y1 + (y2 - y1) * i / 20)); done(); }
        // tahruka: wiggle at the target for 2 s, KWin shows the outline only while the mouse moves
        if (!strcmp(a[1], "handDrag")) for (int i = 0; i < 100; ++i) { org_kde_kwin_fake_input_pointer_motion_absolute(v, wl_fixed_from_int(x2), wl_fixed_from_int(y2 + i % 7)); done(); usleep(20000); }
        if (!strcmp(a[1], "dragHold")) sleep(3); // keep holding, disconnecting would make KWin release the button
        org_kde_kwin_fake_input_button(v, BTN_LEFT, 0); done();
    } else if (n == 5) { // wheelTurn x y clicks, negative is up
        org_kde_kwin_fake_input_pointer_motion_absolute(v, wl_fixed_from_int(atoi(a[2])), wl_fixed_from_int(atoi(a[3]))); done();
        for (int i = abs(atoi(a[4])); i--;) { org_kde_kwin_fake_input_axis(v, 0, wl_fixed_from_int(atoi(a[4]) < 0 ? -15 : 15)); done(); usleep(30000); }
    } else if (n == 4) {
        int t = !strcmp(a[1], "toRight") ? BTN_RIGHT : BTN_LEFT;
        org_kde_kwin_fake_input_pointer_motion_absolute(v, wl_fixed_from_int(atoi(a[2])), wl_fixed_from_int(atoi(a[3]))); done();
        if (strncmp(a[1], "relocate", 6)) { for (int i = strcmp(a[1], "doubleClick") ? 1 : 2; i--;) { org_kde_kwin_fake_input_button(v, t, 1); done(); org_kde_kwin_fake_input_button(v, t, 0); done(); } }
    } else if (!strcmp(a[1], "writeOut")) {
        for (const char *p = a[2]; *p; ++p) {
            const int z = *p == ' ' ? KEY_SPACE : *p == '*' ? KEY_KPASTERISK : *p == '+' ? KEY_KPPLUS : *p == '-' ? KEY_KPMINUS : *p == '/' ? KEY_KPSLASH : 0;
            if (z) key_cap(z);
            for (int i = 0; i < 4; ++i) { const char *k = strchr(keyRows[i], *p); if (k) key_cap(rowBegins[i] + (int)(k - keyRows[i])); }
        }
    } else {
        const char *j = a[2];
        if (!strcmp(j, "superz")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTMETA, 1); done(); key_cap(KEY_Z); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTMETA, 0); done(); return 0; }
        if (!strcmp(j, "supere") || !strcmp(j, "superl")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTMETA, 1); done(); key_cap(j[5] == 'e' ? KEY_E : KEY_L); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTMETA, 0); done(); return 0; }
        if (!strcmp(j, "ctrlq")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTCTRL, 1); done(); key_cap(KEY_Q); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTCTRL, 0); done(); return 0; }
        if (!strcmp(j, "ctrls")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTCTRL, 1); done(); key_cap(KEY_S); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTCTRL, 0); done(); return 0; }
        if (!strcmp(j, "ctrlv")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTCTRL, 1); done(); key_cap(KEY_V); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTCTRL, 0); done(); return 0; }
        if (!strcmp(j, "ctrla")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTCTRL, 1); done(); key_cap(KEY_A); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTCTRL, 0); done(); return 0; }
        if (!strcmp(j, "shift")) { key_cap(KEY_LEFTSHIFT); return 0; }
        if (!strcmp(j, "print")) { key_cap(KEY_SYSRQ); return 0; }
        if (!strcmp(j, "shiftprint")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTSHIFT, 1); done(); key_cap(KEY_SYSRQ); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTSHIFT, 0); done(); return 0; }
        if (!strcmp(j, "super2")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTMETA, 1); done(); key_cap(KEY_2); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTMETA, 0); done(); return 0; }
        // Alt stays held for 1.8 s so the switcher can be screenshotted
        if (!strcmp(j, "supertab")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTMETA, 1); done(); key_cap(KEY_TAB); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTMETA, 0); done(); return 0; }
        if (!strcmp(j, "alttab")) { org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTALT, 1); done(); key_cap(KEY_TAB); usleep(3000000); org_kde_kwin_fake_input_keyboard_key(v, KEY_LEFTALT, 0); done(); return 0; }
        key_cap(!strcmp(j, "esc") ? KEY_ESC : !strcmp(j, "enter") ? KEY_ENTER : !strcmp(j, "down") ? KEY_DOWN : !strcmp(j, "up") ? KEY_UP : !strcmp(j, "toLeft") ? KEY_LEFT : !strcmp(j, "toRight") ? KEY_RIGHT : !strcmp(j, "tab") ? KEY_TAB : !strcmp(j, "mezernik") ? KEY_SPACE : !strcmp(j, "f2") ? KEY_F2 : !strcmp(j, "delete") ? KEY_DELETE : KEY_LEFTMETA);
    }
    return 0;
}
