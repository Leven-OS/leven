# Downloaded .deb for one user: prompt, install without password, launch, replace, remove
D="$XDG_DATA_HOME/downloads"; mkdir -p "$D"; L="$HOME/record/$NAME-settings.log"; A="$XDG_DATA_HOME/$ID/packages"; N="$XDG_DATA_HOME/applications"; export TRACK="$XDG_DATA_HOME/track"
# deb file version [extra file]: the program reads data from a hardcoded path
deb() { local d="$D/.b"; mkdir -p "$d/DEBIAN" "$d/usr/bin" "$d/usr/share/applications" "$d/usr/share/rozpocet" "$d/usr/share/icons/hicolor/scalable/apps" "$d/opt/rozpocet"
  printf 'Package: domaci-rozpocet\nVersion: %s\nArchitecture: all\nMaintainer: Zkouška <z@example.org>\nDescription: Zkouška\n' "$2" >"$d/DEBIAN/control"
  printf '#!/bin/sh\necho "instalační skript" >>"%s/script"\n' "$XDG_DATA_HOME" >"$d/DEBIAN/postinst"; chmod 755 "$d/DEBIAN/postinst"
  echo "data $2" >"$d/usr/share/rozpocet/data"; printf '#!/bin/sh\ncat /usr/share/rozpocet/data >"$TRACK"\nexec leven-calculator\n' >"$d/opt/rozpocet/rozpocet"; chmod 755 "$d/opt/rozpocet/rozpocet"; ln -s /opt/rozpocet/rozpocet "$d/usr/bin/domaci-rozpocet"
  printf '[Desktop Entry]\nType=Application\nName=Household budget\nName[cs]=Domácí rozpočet\nExec=domaci-rozpocet %%F\nIcon=rozpocet\nCategories=Office;\n' >"$d/usr/share/applications/domaci-rozpocet.desktop"
  printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="14" fill="#2f8f6b"/><path d="M18 34l10 10 18-24" stroke="#fff" stroke-width="7" fill="none"/></svg>' >"$d/usr/share/icons/hicolor/scalable/apps/rozpocet.svg"
  [ -z "${3:-}" ] || { mkdir -p "$d/$(dirname "$3")"; echo x >"$d/$3"; }
  dpkg-deb --root-owner-group -b "$d" "$D/$1" >/dev/null; rm -r "$d"; }
deb rozpocet-1.deb 1.0; deb rozpocet-2.deb 2.0; deb driver.deb 1.0 lib/udev/rules.d/60-x.rules; head -c 3000 "$D/rozpocet-1.deb" | head -c 700 >"$D/is_broken.deb"
o() { "$BUILD/leven-downloads" "$1" >>"$L" 2>&1 & sleep 4; read -r X Y W V < <(window); }
main() { input click $((X+W-70)) $((Y+V-40)); }
waiting() { local n=$1; shift; for _ in $(seq $((n*2))); do "$@" >/dev/null 2>&1 && return; sleep 0.5; done; return 1; }
o "$D/is_broken.deb"; screenshot sd-is_broken; input key_cap esc; sleep 0.5
o "$D/driver.deb"; screenshot sd-driver; input key_cap esc; sleep 0.5
o "$D/rozpocet-1.deb"; screenshot sd-question; over "nothing installs without consent" [ ! -e "$A/domaci-rozpocet" ]
main; over "installs without password" waiting 20 test -s "$A/domaci-rozpocet/description.json"; sleep 1; screenshot sd-done
over "is in the menu in Czech" grep -q "Domácí rozpočet" "$N/domaci-rozpocet.desktop"
over "package install script did not run" [ ! -e "$XDG_DATA_HOME/script" ]
over "nothing was added to the system" [ ! -e /opt/rozpocet ]
read -r X Y W V < <(window); main; over "Open starts it and finds its files" waiting 15 grep -q "data 1.0" "$TRACK"; sleep 2; screenshot sd-is_running
"$BUILD/leven-store" >>"$L" 2>&1 & sleep 5; read -r X Y W V < <(window); input click $((X+100)) $((Y+438)); sleep 1.2; screenshot sd-store
input click $((X+1064)) $((Y+174)); sleep 1; screenshot sd-runningJobs; over "running one is not removed" test -d "$A/domaci-rozpocet"; input key_cap enter; sleep 0.6
closeHere -f leven-calculator; sleep 1
input click $((X+1064)) $((Y+174)); sleep 1; screenshot sd-removeButton; input key_cap tab; input key_cap enter; sleep 1.5
over "Remove deletes program and menu entry" bash -c "[ ! -e '$A/domaci-rozpocet' ] && [ ! -e '$N/domaci-rozpocet.desktop' ]"; closeHere -x leven-store; sleep 0.6
o "$D/rozpocet-1.deb"; main; waiting 20 test -s "$A/domaci-rozpocet/description.json"; sleep 0.8; input key_cap esc; sleep 0.5
o "$D/rozpocet-1.deb"; screenshot sd-installed; input key_cap esc; sleep 0.5
o "$D/rozpocet-2.deb"; screenshot sd-replace; main; over "new version replaces the old one" waiting 20 grep -q '"2.0"' "$A/domaci-rozpocet/description.json"; sleep 0.5; input key_cap esc; sleep 0.5
o "$D/rozpocet-2.deb"; input key_cap esc
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|is not a function|Cannot assign' '$L'"
