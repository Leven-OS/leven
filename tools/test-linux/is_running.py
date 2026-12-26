# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zkušební program s ikonou na liště a nabídkou."""
import dbus, dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

S, M, P = "org.kde.StatusNotifierItem", "com.canonical.dbusmenu", "org.freedesktop.DBus.Properties"
V = lambda **v: dbus.Dictionary({k.replace("_", "-"): x for k, x in v.items()}, signature="sv")
def node(number, v, kids=()):
    return dbus.Struct((dbus.Int32(number), v, dbus.Array([d for d in kids], signature="v")), signature="ia{sv}av", variant_level=1 if number else 0)

class Icon(dbus.service.Object):
    @dbus.service.method(P, in_signature="s", out_signature="a{sv}")
    def GetAll(self, _):
        # Pixmap: blue 22x22 square, as Discord and others send it
        b = dbus.ByteArray(bytes([255, 88, 101, 242]) * 484)
        return {"Id": "chat", "Title": "Chat", "Status": "Active", "IconName": "", "IconPixmap": dbus.Array([dbus.Struct((22, 22, b), signature="iiay")], signature="(iiay)"), "Menu": dbus.ObjectPath("/menu"), "ItemIsMenu": False}
    @dbus.service.method(S, in_signature="ii")
    def Activate(self, x, y): print("click", flush=True)

class PopupMenu(dbus.service.Object):
    @dbus.service.method(M, in_signature="i", out_signature="b")
    def AboutToShow(self, _): return False
    @dbus.service.method(M, in_signature="iias", out_signature="u(ia{sv}av)")
    def GetLayout(self, owner, depth, names):
        return 1, node(0, V(), [node(1, V(label="_Otevřít chat")), node(2, V(label="MutedLook", toggle_type="checkmark", toggle_state=1)),
                                node(3, V(label="Status"), [node(31, V(label="Jsem tu")), node(32, V(label="Nerušit"))]), node(4, V(type="separator")), node(5, V(label="Ukončit"))])
    @dbus.service.method(M, in_signature="isvu")
    def Event(self, number, kind, data, time): print("chosenCount", number, flush=True)

DBusGMainLoop(set_as_default=True)
b = dbus.SessionBus()
name = dbus.service.BusName("org.kde.StatusNotifierItem-1-1", b)
icon, menu = Icon(b, "/StatusNotifierItem"), PopupMenu(b, "/menu")
b.get_object("org.kde.StatusNotifierWatcher", "/StatusNotifierWatcher").RegisterStatusNotifierItem("org.kde.StatusNotifierItem-1-1", dbus_interface="org.kde.StatusNotifierWatcher")
GLib.MainLoop().run()
