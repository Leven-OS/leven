# Stand-in fingerprint reader and Thunderbolt service on a private bus; every call is written to argv[1]
import sys, dbus, dbus.service, dbus.mainloop.glib
from gi.repository import GLib

dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
bus = dbus.SystemBus()
log = open(sys.argv[1], "a", buffering=1)
names = [dbus.service.BusName(n, bus) for n in ("net.reactivated.Fprint", "org.freedesktop.bolt")]
DEVICE = "net.reactivated.Fprint.Device"
saved = []

class Manager(dbus.service.Object):
    @dbus.service.method("net.reactivated.Fprint.Manager", out_signature="o")
    def GetDefaultDevice(self):
        return dbus.ObjectPath("/net/reactivated/Fprint/Device/0")

class Reader(dbus.service.Object):
    claimed = False
    @dbus.service.method(DEVICE, in_signature="s", out_signature="as")
    def ListEnrolledFingers(self, user):
        return dbus.Array(saved, signature="s")
    @dbus.service.method(DEVICE, in_signature="s")
    def Claim(self, user):
        Reader.claimed = True
        log.write("claim\n")
    @dbus.service.method(DEVICE)
    def Release(self):
        Reader.claimed = False
        log.write("release\n")
    @dbus.service.method(DEVICE, in_signature="s")
    def EnrollStart(self, finger):
        assert Reader.claimed
        log.write("enroll %s\n" % finger)
        GLib.timeout_add(2500, lambda: self.EnrollStatus("enroll-stage-passed", False))
        def finish():
            saved.append(finger)
            self.EnrollStatus("enroll-completed", True)
        GLib.timeout_add(5000, finish)
    @dbus.service.method(DEVICE)
    def EnrollStop(self):
        log.write("stop\n")
    @dbus.service.method(DEVICE)
    def DeleteEnrolledFingers2(self):
        assert Reader.claimed
        saved.clear()
        log.write("delete\n")
    @dbus.service.signal(DEVICE, signature="sb")
    def EnrollStatus(self, result, done):
        pass

dock = {"Uid": "dock-1", "Name": "Test dock", "Type": "peripheral", "Status": "connected"}

class Bolt(dbus.service.Object):
    @dbus.service.method("org.freedesktop.bolt1.Manager", out_signature="ao")
    def ListDevices(self):
        return dbus.Array([dbus.ObjectPath("/org/freedesktop/bolt/devices/dock")], signature="o")
    @dbus.service.method("org.freedesktop.bolt1.Manager", in_signature="sss", out_signature="o")
    def EnrollDevice(self, uid, policy, flags):
        log.write("allow %s %s\n" % (uid, policy))
        dock["Status"] = "authorized"
        return dbus.ObjectPath("/org/freedesktop/bolt/devices/dock")

class Dock(dbus.service.Object):
    @dbus.service.method("org.freedesktop.DBus.Properties", in_signature="s", out_signature="a{sv}")
    def GetAll(self, interface):
        return dock
    @dbus.service.method("org.freedesktop.DBus.Properties", in_signature="ss", out_signature="v")
    def Get(self, interface, name):
        return dock[name]

Manager(bus, "/net/reactivated/Fprint/Manager")
Reader(bus, "/net/reactivated/Fprint/Device/0")
Bolt(bus, "/org/freedesktop/bolt")
Dock(bus, "/org/freedesktop/bolt/devices/dock")
GLib.MainLoop().run()
