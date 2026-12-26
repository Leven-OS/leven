# Shared by windows-* scenarios: real vendor installers and real Wine from Flathub. Not part of the normal set.
# Files: ~/windows-zkouska/soubory, Wine: ~/windows-zkouska/data/flatpak (flatpak install --user org.winehq.Wine). A name with "appimage" enables X11.
Z=~/windows-zkouska; S=$Z/soubory; L="$HOME/record/$NAME-settings.log"; export LEVEN_WINDOWS_RECORD=$HOME/record/$NAME-wine.log; rm -f "$LEVEN_WINDOWS_RECORD"
# Own data, only Wine is shared so it is not downloaded every time
rm -rf "$XDG_DATA_HOME/flatpak"; ln -s $Z/data/flatpak "$XDG_DATA_HOME/flatpak"; DOCK=$XDG_DATA_HOME/Docs; mkdir -p "$DOCK"; printf 'XDG_DOCUMENTS_DIR="%s"\n' "$DOCK" >>"$XDG_CONFIG_HOME/user-dirs.dirs"
W=$XDG_DATA_HOME/$ID/windows; N=$XDG_DATA_HOME/applications
export LEVEN_TRIAL_LIST=~/.local/share/flatpak/appstream/flathub/x86_64/active
dbus-update-activation-environment LEVEN_TRIAL_LIST LEVEN_WINDOWS_RECORD XDG_DATA_HOME XDG_STATE_HOME XDG_RUNTIME_DIR LANG LANGUAGE PATH
cekejNa() { local n=$1; shift; for _ in $(seq $((n*2))); do "$@" >/dev/null 2>&1 && return; sleep 0.5; done; return 1; }
poklepej() { leven-downloads "$1" >>"$L" 2>&1 & sleep 2.5; read -r X Y A V < <(window); }
# Buttons from the right: the main one is last, the second is left of it (offset depends on text)
main() { input click $((X+A-70)) $((Y+V-40)); }
secondField() { input click $((X+A-$1)) $((Y+V-40)); }
maOkno() { [ -n "$(window "$1" 2>/dev/null)" ]; }
menu() { ls "$N"/windows-$1*@0.desktop 2>/dev/null | head -1; }
idFrom() { local x; x=$(basename "$(menu "$1")" .desktop); x=${x#windows-}; echo "${x%@0}"; }
# Like a menu click: the command from the launcher
zNabidky() { eval "$(sed -n 's/^Exec=//p' "$(menu "$1")")" & }
# Processes of this test's programs, another test may run alongside
inSandbox() { local p; for p in $(pgrep -f "$1"); do [ "$(cat /proc/$p/comm 2>/dev/null)" != bwrap ] && grep -qz "^WINEPREFIX=$W" /proc/$p/environ 2>/dev/null && echo $p; done; }
bezServeru() { [ -z "$(inSandbox wineserver)" ]; }
