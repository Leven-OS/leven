# Preinstalled, terminal-installed and our own apps show in the Store and in Settings; a made-up package database
export PATH="$XDG_DATA_HOME/bin:$PATH" DPKG_ADMINDIR="$XDG_DATA_HOME/dpkg"
extra="$XDG_DATA_HOME/pkg/share"; mkdir -p "$extra/applications" "$DPKG_ADMINDIR/info" "$DPKG_ADMINDIR/updates" "$XDG_DATA_HOME/bin"
printf '[Desktop Entry]\nType=Application\nName=Terminal Notes\nName[cs]=Zápisník z terminálu\nExec=touch %s\nIcon=accessories-text-editor\n' "$XDG_DATA_HOME/opened-notes" >"$extra/applications/terminal-notes.desktop"
export XDG_DATA_DIRS="$extra:$XDG_DATA_DIRS"; kbuildsycoca6 2>/dev/null
pkg() { local name=$1 priority=$2 file=$3
  printf 'Package: %s\nStatus: install ok installed\nPriority: %s\nArchitecture: all\nVersion: 1.2\nInstalled-Size: 2048\nDescription: trial\n\n' "$name" "$priority" >>"$DPKG_ADMINDIR/status"
  echo "$file" >"$DPKG_ADMINDIR/info/$name.list"; }
pkg terminal-notes optional "$extra/applications/terminal-notes.desktop"
for a in editor calculator files clock; do pkg "leven-$a" optional "$BUILD/share/applications/$ID.$a.desktop"; done
pkg leven-desktop optional "$BUILD/share/applications/$ID.settings.desktop"
pkg leven-store optional "$BUILD/share/applications/$ID.store.desktop"
# Added by hand: an AppImage with a menu entry, one without, and a Windows program run by Wine
apps="$XDG_DATA_HOME/applications"; mkdir -p "$apps"; byhand=$(mktemp -d -p "$HOME" trial-byhand.XXXX); mkdir -p "$HOME/Applications"
loose="$HOME/Applications/Trial-Loose.AppImage"
printf '#!/bin/sh\n' >"$byhand/Painter.AppImage"; printf '#!/bin/sh\n' >"$loose"; chmod +x "$byhand/Painter.AppImage" "$loose"
printf '[Desktop Entry]\nType=Application\nName=Hand Painter\nExec="%s" %%U\nIcon=application-vnd.appimage\n' "$byhand/Painter.AppImage" >"$apps/hand-painter.desktop"
printf '[Desktop Entry]\nType=Application\nName=Hand Windows Tool\nExec=env WINEPREFIX=/tmp/w wine C:\\\\\\\\tool.exe\nIcon=wine\n' >"$extra/applications/hand-tool.desktop"
kbuildsycoca6 2>/dev/null
# Stands for a program the system cannot do without
pkg plasma-desktop required /usr/share/applications/org.kde.ark.desktop
cat >"$XDG_DATA_HOME/bin/apt-get" <<'P'
#!/bin/sh
for a in "$@"; do [ "$a" = remove ] && r=1; last=$a; done
[ -n "$r" ] && echo "Remv $last [1.2]"
exit 0
P
cat >"$XDG_DATA_HOME/bin/pkexec" <<P
#!/bin/sh
echo "\$@" >>"$XDG_DATA_HOME/asked"
P
chmod +x "$XDG_DATA_HOME/bin/apt-get" "$XDG_DATA_HOME/bin/pkexec"
leven-store >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 5; read -r X Y W V < <(window)
echo "window: $X $Y $W $V"; input click $((X+100)) $((Y+438)); sleep 2; screenshot ia-store
asked="$XDG_DATA_HOME/asked"
over "the Store asked for nothing by itself" [ ! -e "$asked" ]
input click $((X+100)) $((Y+62)); input writeOut zapisnik; sleep 2; screenshot ia-search
input click $((X+W-92)) $((Y+166)); sleep 3
over "search finds an installed app without accents and opens it" [ -e "$XDG_DATA_HOME/opened-notes" ]
# Questions open in the middle of the Store window
answer() { read -r x y w v < <(window); input click $((x+w/2+$1)) $((y+v/2+75)); }
leven-store remove:apt:terminal-notes; sleep 3; screenshot ia-remove
answer 159; sleep 2
over "the confirmed removal goes to the administrator helper" grep -q "leven-deb-administrator remove terminal-notes" "$asked"
: >"$asked"
leven-store remove:apt:leven-desktop; sleep 3; screenshot ia-protected
answer 156; sleep 1
over "a part of the system is never handed to the helper" [ ! -s "$asked" ]
leven-store remove:byhand:hand-painter; sleep 3; screenshot ia-byhand
answer 159; sleep 2
over "the hand-added AppImage goes to the trash" [ ! -e "$byhand/Painter.AppImage" -a -e "$XDG_DATA_HOME/Trash/files/Painter.AppImage" ]
here -x leven-store >/dev/null || echo "   the Store is gone before the second removal"; timeout 20 leven-store "remove:byhand:$loose"; sleep 3; screenshot ia-loose; answer 159; sleep 2
over "and its own menu entry with it" [ ! -e "$apps/hand-painter.desktop" ]
over "a loose AppImage without a menu entry goes too" [ ! -e "$loose" ]
over "nothing by hand asks for the administrator" [ ! -s "$asked" ]
closeHere -x leven-store; sleep 1
rm -rf "$byhand" "$loose"; rmdir "$HOME/Applications" 2>/dev/null
openSettings; back() { read -r _ _ w _ < <(window); n click $((325+(w>1200?(w-1200)/2:0))) 65; }
n click 90 409; sleep 1.5; screenshot ia-apps
n click 736 159; sleep 1.5; screenshot ia-list
n click 408 441; sleep 2; screenshot ia-detail
back; sleep 1; screenshot ia-system-list
n click 408 141; sleep 2; screenshot ia-system-detail
back; sleep 1; n click 408 561; sleep 2; read -r _ _ w _ < <(window); n click $((w-203)) 212; sleep 5; screenshot ia-from-settings
over "Remove in Settings opens the Store question" equals "$(detect 'workspace.activeWindow.caption')" Obchod
