# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""Stand-ins for trial-accounts.sh: "zima" is the ZimaOS web API, "wallet" the Secret Service."""
import hashlib, hmac, json, os, secrets, sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


class Zima(BaseHTTPRequestHandler):
    def reply(self, code, data):
        body = json.dumps(data).encode()
        self.send_response(code)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/v1/users/status":
            self.reply(200, {"success": 200, "data": {"initialized": True}})
        elif self.path == "/v2/zimaos/device/info" and self.headers["Authorization"] == "tok":
            self.reply(200, {"device_name": "Domácí ZimaCube"})
        else:
            self.reply(401, {})

    def do_POST(self):
        sent = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        if self.path == "/v1/users/login" and sent == {"username": os.environ["USER"], "password": "right password"}:
            self.reply(200, {"success": 200, "data": {"token": {"access_token": "tok"}}})
        else:
            self.reply(400, {"success": 10013})


def wallet():
    import dbus, dbus.service
    from dbus.mainloop.glib import DBusGMainLoop
    from gi.repository import GLib
    from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

    S, root, default = "org.freedesktop.Secret", "/org/freedesktop/secrets", "/org/freedesktop/secrets/collection/login"
    # RFC 2409 second Oakley group, the one the Secret Service specification names
    prime = int("FFFFFFFFFFFFFFFFC90FDAA22168C234C4C6628B80DC1CD129024E088A67CC74020BBEA63B139B22514A08798E3404DD"
                "EF9519B3CD3A431B302B0A6DF25F14374FE1356D6D51C245E485B576625E7EC6F44C42E9A637ED6B0BFF5CB6F406B7ED"
                "EE386BFB5A899FA5AE9F24117C4B1FE649286651ECE65381FFFFFFFFFFFFFFFF", 16)
    DBusGMainLoop(set_as_default=True)
    bus = dbus.SessionBus()
    keys, items = {}, {}
    empty = dbus.ObjectPath("/")

    def paths(found):
        return dbus.Array([dbus.ObjectPath(p) for p in found], signature="o")

    def crypt(key, iv, data, encrypt):
        c = Cipher(algorithms.AES(key), modes.CBC(iv))
        x = c.encryptor() if encrypt else c.decryptor()
        return x.update(data) + x.finalize()

    class Properties(dbus.service.Object):
        def values(self):
            return {}

        @dbus.service.method(dbus.PROPERTIES_IFACE, in_signature="ss", out_signature="v")
        def Get(self, _, name):
            return self.values()[name]

        @dbus.service.method(dbus.PROPERTIES_IFACE, in_signature="s", out_signature="a{sv}")
        def GetAll(self, _):
            return self.values()

    class Item(Properties):
        def __init__(self, path, attributes, value):
            super().__init__(bus, path)
            self.path, self.attributes, self.value = path, attributes, value

        def values(self):
            return {"Locked": dbus.Boolean(False), "Attributes": dbus.Dictionary(self.attributes, signature="ss")}

        @dbus.service.method(S + ".Item", in_signature="o", out_signature="(oayays)")
        def GetSecret(self, session):
            iv = secrets.token_bytes(16)
            pad = 16 - len(self.value) % 16
            return (session, dbus.ByteArray(iv), dbus.ByteArray(crypt(keys[session], iv, self.value + bytes([pad]) * pad, True)), "text/plain")

        @dbus.service.method(S + ".Item", out_signature="o")
        def Delete(self):
            del items[self.path]
            self.remove_from_connection()
            return empty

    def matching(attributes):
        return [p for p, i in items.items() if all(i.attributes.get(k) == v for k, v in attributes.items())]

    class Collection(Properties):
        def values(self):
            return {"Locked": dbus.Boolean(False), "Items": paths(items), "Label": "login"}

        @dbus.service.method(S + ".Collection", in_signature="a{sv}(oayays)b", out_signature="oo", byte_arrays=True)
        def CreateItem(self, properties, secret, replace):
            session, iv, data, _ = secret
            plain = crypt(keys[session], bytes(iv), bytes(data), False)
            attributes = {str(k): str(v) for k, v in properties[S + ".Item.Attributes"].items()}
            for old in matching(attributes) if replace else []:
                items.pop(old).remove_from_connection()
            path = f"{default}/i{secrets.token_hex(4)}"
            items[path] = Item(path, attributes, plain[:-plain[-1]])
            print("stored", attributes["account"], flush=True)
            return dbus.ObjectPath(path), empty

    class Service(Properties):
        def values(self):
            return {"Collections": paths([default])}

        @dbus.service.method(S + ".Service", in_signature="sv", out_signature="vo", byte_arrays=True)
        def OpenSession(self, algorithm, value):
            assert algorithm == "dh-ietf1024-sha256-aes128-cbc-pkcs7"
            private = secrets.randbits(512)
            shared = pow(int.from_bytes(bytes(value), "big"), private, prime).to_bytes(128, "big")
            key = hmac.new(hmac.new(bytes(32), shared, hashlib.sha256).digest(), b"\x01", hashlib.sha256).digest()[:16]
            path = f"{root}/session/s{len(keys)}"
            keys[path] = key
            return dbus.ByteArray(pow(2, private, prime).to_bytes(128, "big"), variant_level=1), dbus.ObjectPath(path)

        @dbus.service.method(S + ".Service", in_signature="a{ss}", out_signature="aoao")
        def SearchItems(self, attributes):
            return paths(matching(attributes)), paths([])

        @dbus.service.method(S + ".Service", in_signature="s", out_signature="o")
        def ReadAlias(self, _):
            return dbus.ObjectPath(default)

        @dbus.service.method(S + ".Service", in_signature="ao", out_signature="aoo")
        def Unlock(self, objects):
            return paths(objects), empty

    name = dbus.service.BusName("org.freedesktop.secrets", bus)
    Service(bus, root), Collection(bus, default)
    print("ready", flush=True)
    GLib.MainLoop().run()


if sys.argv[1] == "zima":
    server = ThreadingHTTPServer(("127.0.0.1", 0), Zima)
    print(server.server_address[1], flush=True)
    server.serve_forever()
else:
    wallet()
