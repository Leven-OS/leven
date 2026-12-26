# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zkušební přehrávač: na sběrnici se tváří jako hudba, žádný zvuk nevydává."""
import sys
import dbus, dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

P = "org.mpris.MediaPlayer2.Player"
PROPS = "org.freedesktop.DBus.Properties"

class IsPlaying(dbus.service.Object):
    status = "Playing"
    def everything(self, iface):
        if iface != P:
            return {"Identity": "Music", "DesktopEntry": "org.kde.elisa", "CanRaise": True, "CanQuit": False, "HasTrackList": False}
        return {"PlaybackStatus": self.status, "Volume": 0.8, "Position": dbus.Int64(84_000_000), "Rate": 1.0, "MinimumRate": 1.0, "MaximumRate": 1.0,
                "CanPlay": True, "CanPause": True, "CanSeek": True, "CanControl": True, "CanGoNext": True, "CanGoPrevious": True,
                "Metadata": dbus.Dictionary({"mpris:trackid": dbus.ObjectPath("/a"), "mpris:length": dbus.Int64(221_000_000), "xesam:title": "Zimní ráno",
                                             "xesam:artist": dbus.Array(["Klavírní večer"], signature="s"), "mpris:artUrl": sys.argv[1]}, signature="sv")}
    @dbus.service.method(PROPS, in_signature="ss", out_signature="v")
    def Get(self, iface, name): return self.everything(iface)[name]
    @dbus.service.method(PROPS, in_signature="s", out_signature="a{sv}")
    def GetAll(self, iface): return self.everything(iface)
    @dbus.service.signal(PROPS, signature="sa{sv}as")
    def PropertiesChanged(self, iface, changes, invalidated): pass
    @dbus.service.method(P)
    def PlayPause(self): self.toggle("Paused" if self.status == "Playing" else "Playing")
    @dbus.service.method(P)
    def Pause(self): self.toggle("Paused")
    @dbus.service.method(P)
    def Play(self): self.toggle("Playing")
    @dbus.service.method(P)
    def Next(self): print("další", flush=True)
    def toggle(self, status):
        self.status = status
        print(status, flush=True)
        self.PropertiesChanged(P, {"PlaybackStatus": status}, [])

DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
name = dbus.service.BusName("org.mpris.MediaPlayer2.trial", bus)
isPlaying = IsPlaying(bus, "/org/mpris/MediaPlayer2")
GLib.MainLoop().run()
