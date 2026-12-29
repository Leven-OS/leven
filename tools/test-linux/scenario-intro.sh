# First login welcome: applies immediately, takes Mint wallpaper and pins, shown once
# System updates over a fake folder; the first try ends as a closed password dialog
K=$(mktemp -d -p ~/.cache/zkousky); mkdir -p "$K/var/lib/leven-updates" "$K/usr/lib/leven-updates" "$K/etc/$ID"; export LEVEN_UPDATES_ROOT=$K
printf '#!/bin/sh\nsleep 0.4; [ -e %s/refused ] || { touch %s/refused; exit 126; }\n[ "$1" = automatically ] && touch %s/etc/%s/forUpdate-automatically\ndate >%s/var/lib/leven-updates/checksum\n' "$K" "$K" "$K" "$ID" "$K" >"$K/usr/lib/leven-updates/leven-updates-approve"; chmod +x "$K"/usr/lib/leven-updates/*
SERVICES="$(dirname "$SCENARIO")/../../platform/tests/standIns-serviceSet"; N="$XDG_CONFIG_HOME/$ID/settings.json"
export DBUS_SYSTEM_BUS_ADDRESS=$(bus "$SERVICES/bus.conf")
"$(find "$BUILD" -name standIns -type f -perm -u+x | head -1)" NetworkManager >/dev/null 2>&1 &
# Fake Mint: dconf output and panel settings
mkdir -p "$XDG_DATA_HOME/bin" "$XDG_CONFIG_HOME/cinnamon/spices/grouped-window-list@cinnamon.org"
cp "$(dirname "$SCENARIO")/../../design/wallpapers/raspberry.jpg" "$XDG_DATA_HOME/mine photo.jpg"
printf '#!/bin/sh\nprintf "[/]\\nfavorite-apps=[%s]\\n\\n[desktop/background]\\npicture-uri=%s\\n"\n' "'org.x.editor.desktop', 'missing-tu.desktop', 'org.kde.konsole.desktop'" "'file://$XDG_DATA_HOME/mine%%20photo.jpg'" > "$XDG_DATA_HOME/bin/dconf"
chmod +x "$XDG_DATA_HOME/bin/dconf"; export PATH="$XDG_DATA_HOME/bin:$PATH"
echo '{"pinned-apps":{"type":"generic","default":[],"value":["nemo.desktop","org.kde.konsole.desktop","mintinstall.desktop"]},"__md5__":"x"}' > "$XDG_CONFIG_HOME/cinnamon/spices/grouped-window-list@cinnamon.org/2.json"
dconf dump /org/cinnamon/
rm "$N"; again; sleep 3; read -r NX NY NS NV < <(window); echo "window: $NX $NY $NS $NV"
over "welcome shows by itself" here -f "leven-settings --intro"
screenshot u-extent
input key_cap enter; sleep 1; screenshot u-design
input key_cap enter; sleep 2; screenshot u-wifi
input key_cap enter; sleep 1; screenshot u-updates
input key_cap enter; sleep 1.5; over "without the password nothing is switched on" [ ! -e "$K/etc/$ID/forUpdate-automatically" ]
input key_cap enter; sleep 1.8; over "automatic updates are switched on" [ -e "$K/etc/$ID/forUpdate-automatically" ]
screenshot u-mint
input key_cap enter; sleep 1.5; screenshot u-files
input key_cap enter; sleep 1; screenshot u-done
over "apps from Mint panel, ours replaces its file manager" saved pinnedPanel "[\"$ID.files\",\"org.kde.konsole\"]"
over "wallpaper from Mint" grep -q "mine photo.jpg" "$N"
over "colors match it" saved tint '"wallpaper"'
input key_cap enter; sleep 1.5
over "window closes at the end" bash -c "! pgrep -f 'leven-settings [-]-intro'"
over "and remembers it" saved introDone true
again; sleep 2; screenshot u-area
over "does not come a second time" bash -c "! pgrep -f 'leven-settings [-]-intro'"
rm -rf "$K"
