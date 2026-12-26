# Media controls in the panel and side panel, played by a test program
sh() { "$Q" "$ID.Shell" /Shell "$ID.Shell.$1" "${@:2}"; }
ffmpeg -y -nostdin -loglevel error -f lavfi -i gradients=s=600x600:d=1:c0=orange:c1=purple -frames:v 1 /tmp/wrapper-$NAME.png
python3 "$(dirname "$SCENARIO")/isPlaying.py" "file:///tmp/wrapper-$NAME.png" > /tmp/isPlaying-$NAME 2>&1 & sleep 1.5
screenshot h-panel
sh toggleSidebar 1; sleep 1; screenshot h-player
input click 1698 637; sleep 0.8
over "the button pauses the player" grep -q Paused /tmp/isPlaying-$NAME; screenshot h-paused
