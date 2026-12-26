# Tray icons of real Flathub apps; needs them and network, not in the regular set
N="$XDG_CONFIG_HOME/$ID/settings.json"
unset XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME
A="org.telegram.desktop com.discordapp.Discord com.nextcloud.desktopclient.nextcloud"
W=org.kde.StatusNotifierWatcher; entry_count() { timeout 5 "$Q" $W /StatusNotifierWatcher $W.RegisteredStatusNotifierItems 2>/dev/null | wc -l; }
"$BUILD/leven-calculator" >/dev/null 2>&1 & k=$!
onTop() { detect 'String(workspace.activeWindow&&workspace.activeWindow.resourceClass)'; }
for a in $A; do
  env -u XDG_CONFIG_HOME flatpak run "$a" >/dev/null 2>&1 </dev/null &
  for _ in $(seq 1 30); do [ "$(entry_count)" = 1 ] && break; sleep 0.5; done; sleep 5
  detect 'workspace.activeWindow=workspace.stackingOrder.find(w=>String(w.resourceClass).includes("calculator"))' >/dev/null; sleep 0.4
  input click 1714 1048; sleep 1.6
  over "clicking the icon brings up the window: $a" equals "$(onTop)" "$a"
  input relocate 1714 1040; sleep 0.8; screenshot is-$a
  flatpak kill "$a"; for _ in $(seq 1 10); do [ "$(entry_count)" = 0 ] && break; sleep 0.3; done
done
kill $k
