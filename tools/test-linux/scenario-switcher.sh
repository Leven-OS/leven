# Alt+Tab window switcher
launch kate; sleep 2; launch konsole; sleep 2; launch dolphin; sleep 2.5
is_active() { detect "workspace.activeWindow.resourceClass"; }
pred=$(is_active)
input key_cap alttab & sleep 1; screenshot p-switcher; wait $!
sleep 0.8; po=$(is_active)
over "Alt+Tab switches to previous window ($pred → $po)" [ -n "$po" -a "$pred" != "$po" ]
# White would mean the switcher did not get our colors
brightness=$(ffmpeg -nostdin -loglevel error -i "$FOLDER/p-switcher.png" -vf "crop=8:8:420:424,scale=1:1:flags=area,format=gray" -f rawvideo - | od -An -tu1)
echo "switcher brightness:$brightness"; over "switcher has system colors" [ "${brightness:-255}" -lt 70 ]
