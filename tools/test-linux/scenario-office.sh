# LibreOffice prepared for the image: opens with no welcome, keeps user settings
F=${IMAGE_APPS:-/var/tmp/leven-image-apps}; LO=org.libreoffice.LibreOffice
[ -d "$F/app/$LO" ] || { echo "SKIPPED: missing $F"; exit 0; }
export FLATPAK_SYSTEM_DIR=$F XDG_DATA_DIRS=$XDG_DATA_DIRS:$F/exports/share
D=$(mktemp -d -p ~/.cache/zkousky); ln -s "$XDG_CONFIG_HOME" "$D/.config"; R=$D/.var/app/$LO/config/libreoffice/4/user/registrymodifications.xcu
again2() { kill $shell; wait $shell 2>/dev/null; HOME=$D "$BUILD/leven-shell" >>"$HOME/record/$NAME-shell.log" 2>&1 & shell=$!; sleep 3; }
kbuildsycoca6 >/dev/null 2>&1; again2
over "the default settings are ready" grep -q ooSetupLastVersion "$R"
echo "Dobrý den, tohle je zkušební dopis." >"$D/flush.txt"
HOME=$D flatpak run "$LO" --writer "$D/flush.txt" >"$HOME/record/$NAME-lo.log" 2>&1 &
sleep 18; screenshot ka-firstTime
wins() { detect 'workspace.windowList().filter(w=>w.normalWindow||w.dialog).map(w=>w.caption).join(" | ")'; }
O=$(wins); echo "windows: $O"
input click 100 62; sleep 1.2; screenshot ka-menu; input key_cap esc; sleep 0.4
over "the document is open" bash -c "[[ '$O' == *flush.txt* ]]"
over "nothing else next to it" bash -c "[[ '$O' != *' | '* ]]"
over "the theme for older apps is done, light and dark" bash -c "cd '$D/.themes/$ID/gtk-3.0' && grep -q contained-dark gtk-dark.css && grep -q 'contained.css' gtk.css && ! grep -q '%[a-z]' gtk.css gtk-dark.css"
# Switch at runtime: window and icons must turn light together
apply dark false; sleep 3; screenshot ka-toggled
brightness() { ffmpeg -loglevel error -i "$FOLDER/$1.png" -vf "crop=400:10:800:57,scale=1:1,format=gray" -f rawvideo - | od -An -tu1 | tr -d ' '; }
echo "bar brightness: $(brightness ka-firstTime) -> $(brightness ka-toggled)"
over "the running window turns light completely" [ "$(brightness ka-toggled)" -gt 200 ]
input key_cap ctrlq; sleep 3
HOME=$D flatpak run "$LO" --calc >"$HOME/record/$NAME-lo.log" 2>&1 & sleep 14; screenshot ka-light; input key_cap ctrlq; sleep 3
echo custom >"$R"; again2; over "the user's own settings stay" grep -qx custom "$R"
rm -rf "$D"
