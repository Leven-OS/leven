# Double-click a downloaded installer: what the window says and where it leads
D="$XDG_DATA_HOME/downloads"; mkdir -p "$D"
python3 - "$D" <<'P'
import struct,sys
pe=b'MZ'+b'\0'*58+struct.pack('<I',128)+b'\0'*64+b'PE\0\0'+b'\x64\x86'+b'\0'*300
for n in ('ChromeSetup (1).exe','utorrent_installer.exe','7z2606-x64.exe','MSTeamsSetup.exe','RobloxPlayerInstaller.exe','podivnost.exe','invoice.pdf.exe','library.dll'): open(sys.argv[1]+'/'+n,'wb').write(pe)
for n in ('krita-5.3.5-x86_64.AppImage','something-1.2.AppImage'): open(sys.argv[1]+'/'+n,'wb').write(b'\x7fELF\x02\x01\x01\0AI\x02'+b'\0'*500)
P
chmod +x "$D"/*.AppImage
i=0; for f in "ChromeSetup (1).exe" utorrent_installer.exe 7z2606-x64.exe MSTeamsSetup.exe RobloxPlayerInstaller.exe podivnost.exe invoice.pdf.exe library.dll krita-5.3.5-x86_64.AppImage something-1.2.AppImage; do
  i=$((i+1)); "$BUILD/leven-downloads" "$D/$f" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 1.8; screenshot "st-$i"; input key_cap esc; sleep 0.4
done
deb() { local d="$D/.$2"; mkdir -p "$d/DEBIAN"; printf 'Package: %s\nVersion: 1\nArchitecture: all\nMaintainer: Z <z@example.org>\nDescription: Z\n' "$2" >"$d/DEBIAN/control"; dpkg-deb -b "$d" "$D/$1" >/dev/null; rm -r "$d"; }
deb google-chrome-stable_current_amd64.deb google-chrome-stable; deb driver.deb brother-driver; echo x >"$D/hra.apk"
printf '[Flatpak Ref]\nName=org.foreign.App\nUrl=https://foreign.example/repo\n' >"$D/foreign.flatpakref"
for f in google-chrome-stable_current_amd64.deb driver.deb hra.apk foreign.flatpakref; do
  i=$((i+1)); "$BUILD/leven-downloads" "$D/$f" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 1.8; screenshot "st-$i"; input key_cap esc; sleep 0.4
done
"$BUILD/leven-downloads" "$D/podivnost.exe" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 1.8; input key_cap tab; input key_cap tab; input key_cap enter; sleep 0.8; screenshot st-following; input key_cap esc; sleep 0.4
over "Esc closes the window" bash -c "! pgrep -s 0 -x leven-downloads"
"$BUILD/leven-files" "$D" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 2.5; read -r X Y W V < <(window)
input doubleClick $((X+340)) $((Y+150)); sleep 2.5; screenshot st-poklepani
over "double click opens our window" here -x leven-downloads
input key_cap esc; sleep 0.6; input key_cap esc; closeHere -x leven-files; sleep 0.6
gio open "$D/google-chrome-stable_current_amd64.deb" >/dev/null 2>&1; sleep 2.5; over "also a .deb opened from browser" here -x leven-downloads; input key_cap esc; sleep 0.6
"$BUILD/leven-store" "$D/foreign.flatpakref" >>"$HOME/record/$NAME-settings.log" 2>&1; sleep 2; over "foreign app source is explained by the window, not the Store" bash -c "[ -n \"\$(pgrep -x leven-downloads)\" ]"; input key_cap esc; sleep 0.6
over "and closes" bash -c "! pgrep -s 0 -x leven-downloads"
cp "$D/krita-5.3.5-x86_64.AppImage" "$AREA/"; sleep 2; input doubleClick ${PL_X:-60} ${PL_Y:-60}; sleep 2.5; screenshot st-area
over "from desktop too" here -x leven-downloads
read -r X Y W V < <(window); input click $((X+430)) $((Y+V-40)); sleep 5; screenshot st-store
over "Show in Store opens the Store" here -x leven-store
over "and the small window disappears" bash -c "! pgrep -s 0 -x leven-downloads"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type|is not a function|Cannot assign' $HOME/record/$NAME-settings.log"
