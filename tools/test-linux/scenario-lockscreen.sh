# Power menu and lock screen; never press shutdown or logout, it would kill the test system
sh() { "$Q" "$ID.Shell" /Shell "$ID.Shell.$1" "${@:2}"; }
sh showShutdown; sleep 0.8; screenshot z-shutdown
input key_cap esc; sleep 0.5; screenshot z-closed
Z=/usr/lib/x86_64-linux-gnu/libexec/kscreenlocker_greet
ffmpeg -y -nostdin -loglevel error -f lavfi -i gradients=s=600x600:d=1:c0=orange:c1=purple -frames:v 1 /tmp/wrapper-$NAME.png
python3 "$(dirname "$SCENARIO")/isPlaying.py" "file:///tmp/wrapper-$NAME.png" > /tmp/isPlaying-$NAME 2>&1 & sleep 1
export LEVEN_TRIAL=1 # shutdown and user switching are only logged
"$Z" --testing --shell "$ID" >/tmp/lockscreen-$NAME 2>&1 & lockscreen=$!; sleep 3; screenshot z-lockscreen
over "lock uses our screen" bash -c "! grep -qiE 'falling back|failed to load' /tmp/lockscreen-$NAME"
input key_cap mezernik; sleep 0.8; screenshot z-card; input key_cap esc; sleep 0.5
input click ${PLAY_LOCKSCREEN:-1098} 1010; sleep 0.8; over "music can be paused from lock screen" grep -q Paused /tmp/isPlaying-$NAME
input click 1800 1020; sleep 0.5; screenshot z-turnOff; input click 1740 955; sleep 0.5
over "shut down from lock screen is called" grep -q "TRIAL PowerOff" /tmp/lockscreen-$NAME
input click 120 1020; sleep 0.4; screenshot z-accessibility; input key_cap esc; sleep 0.4
input writeOut spatneheslo; sleep 0.6; screenshot z-isTyping; input key_cap enter; sleep 3; screenshot z-is_bad
# Right after an error while the system waits: the password must not be lost
input writeOut znovuspatne; sleep 0.3; input key_cap enter; sleep 0.6; screenshot z-waiting; sleep 5; screenshot z-podruhe
grep -vE "libEGL|MESA|portal" /tmp/lockscreen-$NAME | head -12; over "lock keeps running after wrong password" kill -0 $lockscreen; kill $lockscreen 2>/dev/null; sleep 0.5
gdbus call --session --dest org.freedesktop.ScreenSaver --object-path /ScreenSaver --method org.freedesktop.ScreenSaver.Lock >/dev/null; sleep 2
over "system really locks" bash -c "gdbus call --session --dest org.freedesktop.ScreenSaver --object-path /ScreenSaver --method org.freedesktop.ScreenSaver.GetActive | grep -q true"
