# Privacy: real recording from a fake mic and real permission store, on a private bus
permissionStore() { gdbus call --session --dest org.freedesktop.impl.portal.PermissionStore --object-path /org/freedesktop/impl/portal/PermissionStore --method "org.freedesktop.impl.portal.PermissionStore.$@"; }
permissionStore SetPermission devices true camera org.kde.dolphin "['yes']" >/dev/null; permissionStore SetPermission location true location org.kde.dolphin "['NONE','0']" >/dev/null
grant() { permissionStore GetPermission "$1" "$2" org.kde.dolphin 2>&1 | grep -oE "'[^']*'" | head -1; }
# Directly on the fake microphone, the default source may differ
muted() { equals "$(pw-dump | python3 -c 'import json,sys
for o in json.load(sys.stdin):
    i=o.get("info") or {}
    if (i.get("props") or {}).get("node.name")=="Mikro": print([p["mute"] for p in i["params"].get("Props",[]) if "mute" in p][0])')" "$1"; }
# Clearing removes the file; entries appear by themselves, Spectacle records screenshots
recentCount() { cat "$XDG_DATA_HOME/recently-used.xbel" 2>/dev/null | grep -c "<bookmark "; }
# Panel spot where the microphone appears
icon() { ffmpeg -loglevel error -i "$FOLDER/$1.png" -vf "crop=30:30:1693:1033" -f rawvideo - | md5sum; }
screenshot so-panel0
pw-cli create-node adapter "{ factory.name=support.null-audio-sink node.name=Mikro node.description=Microphone media.class=Audio/Source/Virtual object.linger=true audio.position=[MONO] }" >/dev/null; sleep 0.8
pw-cat -r --target Mikro -P "{ application.name=PhoneCall }" --format s16 --raw /dev/null >/dev/null 2>&1 & nahrava=$!; sleep 1.5
screenshot so-panel
over "who is listening shows in the panel" [ "$(icon so-panel0)" != "$(icon so-panel)" ]
openSettings; leven-settings privacy; sleep 1.5; screenshot so-page
n click 1117 173; sleep 0.5; screenshot so-isMuted
over "switch mutes the microphone" muted True
input click 1708 1048; sleep 0.8; screenshot so-menu; input key_cap esc; sleep 0.4
n click 1117 173; sleep 0.5; over "and turns it on again" muted False
over "allowed camera shows as allowed" equals "$(grant devices camera)" "'yes'"
n click 1117 352; sleep 0.5; over "camera ban is saved" equals "$(grant devices camera)" "'no'"
n click 1117 470; sleep 0.5; over "location permission is saved" equals "$(grant location location)" "'EXACT'"
n click 1017 470; sleep 0.8; screenshot so-forgotten; over "Ask again deletes the answer" equals "$(grant location location)" ""
# Without location the page moves up by 118 pixels
over "list of opened files has something" [ "$(recentCount)" -gt 0 ]
n click 1097 646; sleep 0.8; screenshot so-query
input key_cap enter; sleep 0.8; over "clearing empties the list" equals "$(recentCount)" 0
screenshot so-cleared; sleep 0.5; over "and it keeps recording" equals "$(recentCount)" 1
n click 1117 586; sleep 0.5; over "choice is saved for all programs" equals "$(kreadconfig6 --file kdeglobals --group RecentDocuments --key UseRecent)" false
screenshot so-without; sleep 0.5; over "with history off nothing is added" equals "$(recentCount)" 0
kill $nahrava; sleep 1; screenshot so-quiet
over "icon disappears after recording" equals "$(icon so-quiet)" "$(icon so-panel0)"
# The camera is a fake file, the test Linux has no real one
closeHere -x leven-settings; export TEST_CAMERA=$(mktemp -d); touch "$TEST_CAMERA/others"; again; sleep 0.5; screenshot so-kam0
: > "$TEST_CAMERA/video0"; sleep 1; exec 8<"$TEST_CAMERA/others"; sleep 0.8; screenshot so-kam1
over "plugged camera does not show in panel until someone watches" equals "$(icon so-kam1)" "$(icon so-kam0)"
sleep 60 8<"$TEST_CAMERA/video0" & viewer=$!; sleep 1.2; screenshot so-kam2
over "who is watching shows in the panel" [ "$(icon so-kam2)" != "$(icon so-kam0)" ]
input click 1708 1048; sleep 0.8; screenshot so-destination-menu; input key_cap esc; sleep 0.3
kill $viewer; sleep 1.2; screenshot so-kam3; over "and when they stop the icon disappears" equals "$(icon so-kam3)" "$(icon so-kam0)"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign' $HOME/record/$NAME-settings.log $HOME/record/$NAME-shell.log"
/usr/lib/x86_64-linux-gnu/libexec/kf6/baloo_file >/dev/null 2>&1 & sleep 2.5
over "document reading is running" test -f "$XDG_DATA_HOME/baloo/index"
openSettings; leven-settings "privacy/Hledat i uvnitř dokumentů"; sleep 2; screenshot so-searching
n click 1118 763; sleep 2.5; screenshot so-searching-ne
over "turning off deletes what was read" [ ! -e "$XDG_DATA_HOME/baloo/index" ]
over "and the choice is saved" equals "$(kreadconfig6 --file baloofilerc --group 'Basic Settings' --key Indexing-Enabled)" false
reader() { for _ in $(seq 24); do [ -f "$XDG_DATA_HOME/baloo/index" ] && pgrep -f kf6/baloo_file >/dev/null && return; sleep 0.5; done; false; }
n click 1118 763; over "turning on starts reading again" reader
n click 1118 763; n click 1118 763; sleep 2; over "even after quick off and on" reader
balooctl6 disable >/dev/null 2>&1
