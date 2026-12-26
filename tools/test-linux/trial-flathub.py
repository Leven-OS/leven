#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""Run by trial-flathub.sh. Internet goes through a local proxy that can be turned off and counts downloaded bytes."""
import json, os, select, socket, subprocess, sys, threading, time
import dbus
SERVICE, ID, APP = sys.argv[1:]
downloaded = 0; isWorking = True; connection = set(); errorCount = 0
def serve(k):
    global downloaded
    v = None
    try:
        h = b""
        while b"\r\n\r\n" not in h: h += k.recv(4096) or sys.exit()
        destination = h.split()[1].decode().rsplit(":", 1); v = socket.create_connection((destination[0], int(destination[1])), 15)
        connection.update((k, v)); k.sendall(b"HTTP/1.1 200 OK\r\n\r\n")
        while isWorking:
            for s in select.select([k, v], [], [], 0.5)[0]:
                d = s.recv(65536)
                if not d: return
                if s is v: downloaded += len(d)
                (k if s is v else v).sendall(d)
    except (OSError, SystemExit): pass
    finally:
        for s in (k, v):
            if s: connection.discard(s); s.close()
def listener(port=0):
    s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.bind(("127.0.0.1", port)); s.listen(64)
    def thread_loop():
        while True:
            try: k, _ = s.accept()
            except OSError: return
            threading.Thread(target=serve, args=(k,), daemon=True).start()
    threading.Thread(target=thread_loop, daemon=True).start(); return s
def over(co, yes):
    global errorCount
    print(("OK    " if yes else "ERROR ") + co, flush=True); errorCount += not yes
def wait(co, s):
    k = time.time() + s
    while time.time() < k:
        if co(): return True
        time.sleep(0.3)
    return False
s = listener(); port = s.getsockname()[1]
for x in ("http_proxy", "https_proxy", "all_proxy"): os.environ[x] = "http://127.0.0.1:%d" % port
bus = dbus.SessionBus(); p = subprocess.Popen([SERVICE])
wait(lambda: bus.name_has_owner(ID + ".Installation"), 8)
r = dbus.Interface(bus.get_object(ID + ".Installation", "/Installation"), ID + ".Installation")
def status(): return json.loads(r.status(timeout=30))
def job(): return next((u for u in status()["tasks"] if u["id"] == APP), {})
REF = "app/%s/x86_64/stable" % APP
t = time.time(); d = json.loads(r.specifics(REF, timeout=60)); total = d.get("downloadSize", 0)
over("size up front: downloads %d MB, takes %d MB (%.1f s)" % (total / 1e6, d.get("takesSpace", 0) / 1e6, time.time() - t), total > 100e6)
downloaded = 0; t = time.time(); r.install(REF, APP, "")
over("downloading", wait(lambda: job().get("ratio", 0) > 0.4, 280)); pred = job(); print("      before outage", pred.get("done"), "estimated remaining", pred.get("remaining"), "s")
isWorking = False; s.shutdown(socket.SHUT_RDWR); s.close()
for x in list(connection):
    try: x.shutdown(socket.SHUT_RDWR)
    except OSError: pass
over("outage: waits for internet", wait(lambda: job().get("status") == "offlineCount", 60)); untilOutage = downloaded
time.sleep(3); isWorking = True; s = listener(port)
over("resumes by itself and finishes", wait(lambda: APP in status()["installed"] or job().get("status") == "error", 420) and APP in status()["installed"]); print("     ", job())
print("      %.0f s, size %d MB, transferred %d MB, of that %d MB before outage" % (time.time() - t, total / 1e6, downloaded / 1e6, untilOutage / 1e6))
over("resumed, did not download from the start", downloaded < total * 1.25)
du = lambda c: int(subprocess.run(["du", "-sb", c], capture_output=True, text=True).stdout.split()[0])
K = os.environ["XDG_DATA_HOME"] + "/flatpak"; spot = int(subprocess.run(["du", "-s", "--block-size=1", K], capture_output=True, text=True).stdout.split()[0])
print("      translations on disk:", {r: "%d MB" % (du(K + "/runtime/" + r) / 1e6) for r in os.listdir(K + "/runtime") if r.endswith("Locale")})
over("space estimate fits: said %d MB, took %d MB" % (d["takesSpace"] / 1e6, spot / 1e6), 0.8 * spot < d["takesSpace"] < 1.35 * spot)
b = subprocess.run(["flatpak", "run", "--user", "--command=sh", APP, "-c", "cat /.flatpak-info | head -3; id -u"], capture_output=True, text=True, timeout=60)
over("app starts in sandbox: " + " ".join(b.stdout.split()), b.returncode == 0 and APP in b.stdout); print("     ", b.stderr[-300:]) if b.returncode else None
r.remove(APP); over("after removal not even the runtime stays", wait(lambda: APP not in status()["installed"] and not status()["tasks"], 90) and not [x for x in os.listdir(os.environ["XDG_DATA_HOME"] + "/flatpak/runtime") if "Platform" in x])
p.terminate(); p.wait(10); sys.exit(errorCount > 0)
