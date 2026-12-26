# Clipboard: survives app close, history is enabled in Stash, no passwords in it
sh() { "$Q" "$ID.Shell" /Shell "$ID.Shell.$1" "${@:2}"; }
export WAYLAND_DISPLAY
hold() { wl-copy --foreground "$@" & k=$!; sleep 0.7; }
hold "text ze zavřené aplikace"; kill $k; sleep 0.7
over "text can be pasted after the app is closed" [ "$(timeout 3 wl-paste -n)" = "text ze zavřené aplikace" ]
sh toggleClipboard; sleep 0.9; screenshot sc-turnedOff
input key_cap enter; sleep 0.6
over "history turns on" grep -q '"clipboardHistory": true' "$XDG_CONFIG_HOME/$ID/settings.json"
input key_cap esc; sleep 0.4
for t in "Zimní 12, Brno" "https://example.org/letenky" "Mléko, chleba, máslo a deset vajec"; do hold "$t"; kill $k; sleep 0.3; done
D=$(mktemp -d); ffmpeg -y -nostdin -loglevel error -f lavfi -i gradients=s=1200x700:d=1 -frames:v 1 "$D/o.png"
wl-copy --foreground -t image/png < "$D/o.png" & k=$!; sleep 0.9; kill $k; sleep 0.4
over "history image is readable only by its owner" bash -c "[ \"\$(stat -c %a \"$XDG_RUNTIME_DIR/$ID\"/clipboard-*.png)\" = 600 ]"
sh toggleClipboard; sleep 1; screenshot sc-history
over "second Super+V closes" bash -c "'$Q' '$ID.Shell' /Shell '$ID.Shell.toggleClipboard'; sleep 0.4; [ -z \"\$('$Q' '$ID.Shell' /Shell '$ID.Shell.opened')\" ]"
sh toggleClipboard; sleep 0.8; input key_cap down; input key_cap down; sleep 0.3; screenshot sc-sipky; input key_cap enter; sleep 0.7
over "Enter restores older text" [ "$(timeout 3 wl-paste -n)" = "https://example.org/letenky" ]
over "panel closes after selection" [ -z "$(sh opened)" ]
sed -i 's/"dark": true/"dark": false/' "$XDG_CONFIG_HOME/$ID/settings.json"; sleep 0.6; sh toggleClipboard; sleep 1; screenshot sc-lightSet
sh toggleSidebar 2; sleep 0.6; screenshot sc-stash; sh closeUp
sed -i 's/"clipboardHistory": true/"clipboardHistory": false/' "$XDG_CONFIG_HOME/$ID/settings.json"; sleep 0.6
over "turning off deletes history including images" bash -c "! ls '$XDG_RUNTIME_DIR/$ID'/clipboard-*.png 2>/dev/null"
