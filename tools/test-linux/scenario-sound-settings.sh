# Sound page with a real PipeWire: a made-up speaker, microphone and playing app
node_() { pw-cli create-node adapter "{ factory.name=support.null-audio-sink node.name=$1 node.description=\"$2\" media.class=$3 object.linger=true audio.position=[FL FR] }" >/dev/null; }
node_ test_speaker "Test speaker" Audio/Sink
node_ test_microphone "Test microphone" Audio/Source/Virtual
node_ other_microphone "Headset microphone" Audio/Source/Virtual
pw-play --raw --target=test_speaker - </dev/zero >/dev/null 2>&1 & PLAY=$!
sleep 1; leven-settings sound >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY W H < <(window); screenshot sn-page
if [ "$H" -ge 800 ]; then
  n click 700 448; sleep 1; screenshot sn-app
  over "the app slider changes that app" bash -c "pw-dump | python3 -c 'import json,sys; v=[p[\"channelVolumes\"][0] for o in json.load(sys.stdin) if o.get(\"info\",{}).get(\"props\",{}).get(\"media.class\")==\"Stream/Output/Audio\" for p in o[\"info\"][\"params\"].get(\"Props\",[]) if \"channelVolumes\" in p]; sys.exit(not (v and v[0] < 0.9))'"
  n click 500 618; sleep 1
  over "the other microphone becomes the used one" bash -c "wpctl inspect @DEFAULT_AUDIO_SOURCE@ | grep -q test_microphone"
fi
input wheelTurn $((NX+W/2)) $((NY+H/2)) 30; sleep 1; screenshot sn-end
kill $PLAY; sleep 1.5; screenshot sn-quiet
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-settings.log"
