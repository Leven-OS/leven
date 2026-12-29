# Shared by the island tests
# Number of islands visible
islandWindows() { detect 'workspace.stackingOrder.filter(w=>!w.minimizable&&w.frameGeometry.width===368&&w.frameGeometry.height===200).length'; }
# send app icon headline text [key button]…  The sender keeps running, or notifications with buttons are withdrawn. The pressed one is in $V.
V=$(mktemp)
send() { python3 - "$@" >>"$V" 2>&1 <<'P' &
import dbus,sys
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib
DBusGMainLoop(set_as_default=True)
o=dbus.Interface(dbus.SessionBus().get_object("org.freedesktop.Notifications","/org/freedesktop/Notifications"),"org.freedesktop.Notifications")
o.connect_to_signal("ActionInvoked",lambda i,a:print("tapped",a,flush=True))
a=sys.argv[1:]; o.Notify(a[0],dbus.UInt32(0),a[1],a[2],a[3],dbus.Array(a[4:],signature="s"),dbus.Dictionary({},signature="sv"),-1)
GLib.timeout_add_seconds(40,lambda:sys.exit(0)); GLib.MainLoop().run()
P
sleep 0.9; }
islandErrors() { over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-shell.log"; }
input motion 300 700
