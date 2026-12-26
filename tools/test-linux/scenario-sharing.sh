# Screen sharing via portal: selection, live PipeWire image, panel icon, stop
R=$(mktemp)
# share [types]: requests and holds the connection until killed, writes replies to R
share() { : > "$R"; python3 -u - "$ID" "${1:-3}" > "$R" 2>&1 <<'P' &
import dbus,sys
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib
DBusGMainLoop(set_as_default=True)
b=dbus.SessionBus(); V=lambda d:dbus.Dictionary(d,signature="sv"); O=dbus.ObjectPath
s=dbus.Interface(b.get_object(sys.argv[1]+".Shell","/org/freedesktop/portal/desktop"),"org.freedesktop.impl.portal.ScreenCast")
r="/zk/session%d"%GLib.random_int_range(1,99999); a=sys.argv[1]+".photos"
print("established",int(s.CreateSession(O("/zk/a"),O(r),a,V({}))[0]))
s.SelectSources(O("/zk/b"),O(r),a,V({"types":dbus.UInt32(int(sys.argv[2])),"multiple":False,"cursor_mode":dbus.UInt32(2)}))
b.add_signal_receiver(lambda:print("terminated"),"Closed","org.freedesktop.impl.portal.Session",path=r)
def yes(k,x):
    print("answer",int(k)," ".join("node=%d typ=%d"%(int(p[0]),int(p[1]["source_type"])) for p in x.get("streams",[])))
s.Start(O("/zk/c"),O(r),a,"",V({}),reply_handler=yes,error_handler=print,timeout=60)
GLib.MainLoop().run()
P
requester=$!; sleep 2.2; }
wait() { for i in $(seq 25); do grep -q "$1" "$R" && return 0; sleep 0.2; done; return 1; }
node() { sed -n 's/.*node=\([0-9]*\).*/\1/p' "$R" | head -1; }
is_running() { [ -n "$(node)" ] && pw-dump "$(node)" 2>/dev/null | grep -q '"Stream/Output/Video\|"Video/Source'; }
leven-calculator >/dev/null 2>&1 & k=$!; leven-files >/dev/null 2>&1 & s=$!; sleep 3
share; screenshot sd-selection
input key_cap enter; sleep 0.5; over "cannot share without selection" bash -c "! grep -q answer '$R'"
input key_cap esc; over "Esc shows nothing" wait "answer 1"; kill $requester
share 1; screenshot sd-screen; input key_cap tab; input key_cap mezernik; sleep 0.3; screenshot sd-picked; input key_cap enter
over "screen is shared" wait "answer 0 node=[0-9]* typ=1"; over "picture is in PipeWire" is_running; sleep 0.8; screenshot sd-panel
send() { timeout 5 gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications --method org.freedesktop.Notifications.Notify Posta 0 mail-message "$1" "Text" '[]' '{}' 5000 >/dev/null; }
send "Tajná zpráva"; sleep 1; screenshot sd-quiet
# The unread count next to the clock shifts the icon left
input click 1681 1046; sleep 0.8; screenshot sd-menu; input key_cap up; input key_cap enter
over "sharing can be stopped from the panel" wait terminated; over "and the picture stops" bash -c "! pw-dump $(node) 2>/dev/null | grep -q Video"; kill $requester; sleep 0.5; screenshot sd-end
share 2; screenshot sd-windows; input key_cap tab; input key_cap enter; input key_cap enter
over "one window is shared" wait "answer 0 node=[0-9]* typ=2"; over "its picture is in PipeWire too" is_running
kill $k $s; over "closing the window ends sharing" wait terminated
kill $requester; over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-shell.log"
