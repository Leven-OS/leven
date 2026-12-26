# Downloaded AppImage: install, menu, launch, replace, remove in the Store
D="$XDG_DATA_HOME/downloads"; mkdir -p "$D"; L="$HOME/record/$NAME-settings.log"; A="$XDG_DATA_HOME/$ID/app"
# soubor name version: real structure, only the program is empty
file() { local s="$D/s$RANDOM"; mkdir "$s"; printf '[Desktop Entry]\nType=Application\nName=Household budget\nName[cs]=Domácí rozpočet\nExec=AppRun --no-sandbox %%F\nX-AppImage-Version=%s\nCategories=Office;\n' "$2" > "$s/cz.trial.Rozpocet.desktop"
  cp "$BUILD"/../sourceRef/design/icons/*/apps/*/calculator*.svg "$s/.DirIcon" 2>/dev/null || printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="14" fill="#d9822b"/><path d="M18 34l10 10 18-24" stroke="#fff" stroke-width="7" fill="none"/></svg>' > "$s/.DirIcon"
  mksquashfs "$s" "$s.sq" -quiet -no-progress -processors 1 >/dev/null 2>&1
  python3 - "$s.sq" "$D/$1" <<'P'
import struct,sys
h=bytearray(64); h[0:11]=b'\x7fELF\x02\x01\x01\0AI\x02'; h[18:20]=struct.pack('<H',62); h[40:48]=struct.pack('<Q',64)
open(sys.argv[2],'wb').write(bytes(h)+open(sys.argv[1],'rb').read())
P
  rm -r "$s" "$s.sq"; }
file rozpocet-1.AppImage 1.0; file rozpocet-2.AppImage 2.0
o() { "$BUILD/leven-downloads" "$1" >>"$L" 2>&1 & sleep 2.2; read -r X Y W V < <(window); }
main() { input click $((X+430)) $((Y+V-40)); sleep 1.8; }
o "$D/rozpocet-1.AppImage"; screenshot sa-question
over "nothing installs without consent" bash -c "[ -z \"\$(ls '$A' 2>/dev/null)\" ]"
main; screenshot sa-done
over "Install adds it" test -x "$A/cz.trial.Rozpocet/app.AppImage"
over "and puts it in the menu" grep -q "Domácí rozpočet" "$XDG_DATA_HOME/applications/cz.trial.Rozpocet.desktop"
over "without disabled protection" bash -c "! grep -q no-sandbox '$XDG_DATA_HOME/applications/cz.trial.Rozpocet.desktop'"
input key_cap esc; sleep 0.5
o "$D/rozpocet-1.AppImage"; screenshot sa-installed; input key_cap esc; sleep 0.5
o "$D/rozpocet-2.AppImage"; screenshot sa-replace; main; over "new version replaces the old one" grep -q '"2.0"' "$A/cz.trial.Rozpocet/description.json"; input key_cap esc; sleep 0.5
input click 38 1048; sleep 1; input writeOut rozpocet; sleep 1.2; screenshot sa-menu; input key_cap esc; sleep 0.3; input key_cap esc; sleep 0.5
"$BUILD/leven-store" >>"$L" 2>&1 & sleep 5; read -r X Y W V < <(window); input click $((X+100)) $((Y+438)); sleep 1.2; screenshot sa-store
input click $((X+1064)) $((Y+174)); sleep 1; screenshot sa-removeButton; input key_cap tab; input key_cap enter; sleep 1.5; screenshot sa-removed
over "Remove deletes it from the menu too" bash -c "[ ! -e '$A/cz.trial.Rozpocet' ] && [ ! -e '$XDG_DATA_HOME/applications/cz.trial.Rozpocet.desktop' ]"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|is not a function|Cannot assign' '$L'"
