# Import a folder from an old Windows computer; own folder and home, overview via bus
RECORD=$HOME/record; export HOME="$XDG_DATA_HOME/home_place"; W="$XDG_DATA_HOME/disk/Users/mama"
mkdir -p "$HOME/Dokumenty" "$HOME/Obrázky" "$W/Documents/Byt" "$W/OneDrive/Pictures" "$W/Fotky z dovolené" "$W/AppData/Local"
printf 'XDG_DESKTOP_DIR="%s"\nXDG_DOCUMENTS_DIR="%s"\nXDG_PICTURES_DIR="%s"\n' "$AREA" "$HOME/Dokumenty" "$HOME/Obrázky" > "$XDG_CONFIG_HOME/user-dirs.dirs"
echo smlouva > "$W/Documents/Byt/smlouva.docx"; echo x > "$W/Documents/desktop.ini"; echo photo > "$W/OneDrive/Pictures/léto.jpg"; head -c 90000 /dev/zero > "$W/OneDrive/Pictures/onlyKind v cloudu.jpg"; echo more > "$W/Fotky z dovolené/moře.jpg"; echo x > "$W/AppData/Local/y"
kill $shell; wait $shell 2>/dev/null; "$BUILD/leven-shell" >>"$RECORD/$NAME-shell.log" 2>&1 & shell=$!; sleep 2.5
leven-settings backup/"Převzít soubory z Windows" >>"$RECORD/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY _ < <(window); screenshot pr-page
say() { gdbus call --session --dest "$ID.Shell" --object-path /Backups --method "$ID.Backups.$@" >/dev/null; }
say browse "$W"; sleep 1.5; screenshot pr-overview
over "nothing is copied without confirmation" [ ! -e "$HOME/Dokumenty/Byt" ]
input key_cap enter; sleep 3; screenshot pr-done
prior() { cat "$HOME/$1" 2>/dev/null; }
over "documents and photos from OneDrive are in place" equals "$(prior Dokumenty/Byt/smlouva.docx) $(prior Obrázky/léto.jpg)" "smlouva photo"
over "the rest is in the old computer folder" equals "$(prior 'Ze starého počítače/Fotky z dovolené/moře.jpg')" more
over "empty cloud photo is not imported and is listed" bash -c "[ ! -e '$HOME/Obrázky/onlyKind v cloudu.jpg' ] && grep -q 'onlyKind v cloudu.jpg.*OneDrive' '$HOME/Ze starého počítače/Co se nepřevzalo.txt'"
over "no program internals or junk" bash -c "! find '$HOME' -name y -o -name desktop.ini | grep -q ."
echo upraveno > "$HOME/Dokumenty/Byt/smlouva.docx"; rm "$W/OneDrive/Pictures/onlyKind v cloudu.jpg"
say browse "$W"; sleep 1.5; input key_cap enter; sleep 2.5; screenshot pr-podruhe
over "second run does not revert user edits" bash -c "[ '$(prior Dokumenty/Byt/smlouva.docx)' = upraveno ] && [ $(ls "$HOME/Dokumenty/Byt" | wc -l) = 1 ]"
over "and when nothing is missing the list disappears" [ ! -e "$HOME/Ze starého počítače/Co se nepřevzalo.txt" ]
over "source stayed unchanged" [ "$(cat "$W/Documents/Byt/smlouva.docx")" = smlouva ]
n click 950 695; sleep 0.8; screenshot pr-usageHelp
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|FINAL' $RECORD/$NAME-settings.log $RECORD/$NAME-shell.log"
