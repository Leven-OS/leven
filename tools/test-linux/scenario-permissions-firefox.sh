# App permissions in Settings on real Flathub Firefox: what is off is really off
DOWNLOADS_DIR=$XDG_DATA_HOME/Downloads; mkdir -p "$DOWNLOADS_DIR"; echo secret >"$DOWNLOADS_DIR/file.txt"; printf 'XDG_DOWNLOAD_DIR="%s"\n' "$DOWNLOADS_DIR" >>"$XDG_CONFIG_HOME/user-dirs.dirs"
FF=org.mozilla.firefox; ZM=$XDG_DATA_HOME/flatpak/overrides/$FF
inSandbox() { timeout 20 flatpak run --command=sh $FF -c "$1" 2>/dev/null; }
network() { inSandbox 'cat /proc/net/dev' | grep -q eth0; }
sees() { inSandbox "cat '$DOWNLOADS_DIR/file.txt'" | grep -q secret; }
permissionStore() { gdbus call --session --dest org.freedesktop.impl.portal.PermissionStore --object-path /org/freedesktop/impl/portal/PermissionStore --method "org.freedesktop.impl.portal.PermissionStore.$@"; }
over "has network at start" network; over "and sees Downloads" sees
openSettings; leven-settings app; sleep 1.5; screenshot pr-apps
leven-settings "app/Co aplikace smějí"; sleep 1.5; screenshot pr-list
leven-settings app/$FF; sleep 1.5; screenshot pr-firefox
offlineCount() { ! network; }; cannotSee() { ! sees; }; runs() { [ "$(inSandbox 'echo yes')" = yes ]; }
n click 1117 373; sleep 1.5; screenshot pr-without-site; over "after turning internet off it really has none" offlineCount
n click 1117 196; sleep 1.5; over "after turning Downloads off it does not see them" cannotSee; over "and still starts" runs
n click 1117 373; sleep 1.5; over "after turning on the network is back" network; n click 1117 373; sleep 1
n click 800 256; sleep 1; screenshot pr-folders
n stroke 1194 200 1194 740; sleep 1; screenshot pr-below
n click 1100 330; sleep 1.5; screenshot pr-wasRolledBack; over "Revert gives everything back" bash -c "[ ! -s '$ZM' ]"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|is not a function|Cannot assign' $HOME/record/$NAME-settings.log"
