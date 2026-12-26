# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zkušební pošta: pošle oznámení s tlačítky a čeká, které kdo zmáčkne. Skutečná aplikace taky běží dál."""
import dbus
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
o = dbus.Interface(bus.get_object("org.freedesktop.Notifications", "/org/freedesktop/Notifications"), "org.freedesktop.Notifications")
o.connect_to_signal("ActionInvoked", lambda number, action: print("tapped", action, flush=True))
o.Notify("Pošta", dbus.UInt32(0), "mail-message", "Petra Malá", "Posílám fotky z víkendu, jsou ve třech složkách. Dorazíte zítra?", ["odp", "Odpovědět", "pre", "Přečteno"], {}, -1)
GLib.MainLoop().run()
