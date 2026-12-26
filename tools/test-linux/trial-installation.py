#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""Prověří službu leven-installation proti místnímu zdroji. Spouští se uvnitř dbus-run-session s prázdným XDG_DATA_HOME.
trial-installation.py služba složka-sources PROJECT_ID progress|cancellation|network|updates|requests|permissions|automatically|system|spot"""
import json, os, signal, subprocess, sys, time
import dbus, dbus.service, dbus.mainloop.glib
from gi.repository import GLib
SERVICE, ORIGIN_SOURCE, ID, PART = sys.argv[1:]
dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus(); context = GLib.MainContext.default()
KRITA = "app/org.kde.krita/x86_64/stable"; GIMP = "app/org.gimp.GIMP/x86_64/stable"; FORMER = "app/org.trial.Former/x86_64/stable"
errorCount = 0; record = []; panel = []; terminated = []

class View(dbus.service.Object):
    """Place of the future island: standard org.kde.JobViewServer"""
    @dbus.service.method("org.kde.JobViewServerV2", in_signature="sia{sv}", out_signature="o")
    def requestView(self, apps, schopnosti, keyRows):
        record.append({"apps": str(apps), "schopnosti": int(schopnosti)})
        self.p = One(bus, "/view/%d" % len(record)); return self.p.path
class One(dbus.service.Object):
    def __init__(self, b, path): super().__init__(b, path); self.path = dbus.ObjectPath(path); self.mine = record[-1]
    @dbus.service.method("org.kde.JobViewV3", in_signature="a{sv}")
    def update(self, d): self.mine.setdefault("progress", []).append({str(k): v for k, v in d.items()})
    @dbus.service.method("org.kde.JobViewV3", in_signature="usa{sv}")
    def terminate(self, code, text, keyRows): terminated.append(int(code))
    @dbus.service.signal("org.kde.JobViewV3", signature="")
    def cancelRequested(self): pass

notification = []
class Notification(dbus.service.Object):
    @dbus.service.method("org.freedesktop.Notifications", in_signature="susssasa{sv}i", out_signature="u")
    def Notify(self, who, id, icon, headline, text, action, keyRows, time): notification.append(str(headline)); return dbus.UInt32(len(notification))

def toc(s):
    k = time.time() + s
    while time.time() < k:
        while context.pending(): context.iteration(False)
        time.sleep(0.02)
def over(co, yes):
    global errorCount
    print(("OK    " if yes else "ERROR ") + co, flush=True); errorCount += not yes
def iface(): return dbus.Interface(bus.get_object(ID + ".Installation", "/Installation"), ID + ".Installation")
def status(): return json.loads(iface().status())
def job(i): return next((u for u in status()["tasks"] if u["id"] == i), None)
def wait(co, s=20):
    k = time.time() + s
    while time.time() < k:
        toc(0.1)
        if co(): return True
    return False
def isAlive(): return p.poll() is None
def launch():
    global p
    p = subprocess.Popen([SERVICE], stderr=open(ORIGIN_SOURCE + "/service.log", "a")); return wait(lambda: bus.name_has_owner(ID + ".Installation"), 8)
def je(i): return i in status()["installed"]
def speed(k): open(ORIGIN_SOURCE + "/speed", "w").write(str(k))

bus.add_signal_receiver(lambda u, d: panel.append((str(u), float(d["progress"]), bool(d["progress-visible"]))), "Update", "com.canonical.Unity.LauncherEntry")
name = dbus.service.BusName("org.kde.JobViewServer", bus); server = View(name, "/JobViewServer"); label2 = dbus.service.BusName("org.freedesktop.Notifications", bus); tabs = Notification(label2, "/org/freedesktop/Notifications")
over("service starts", launch())
if PART != "progress":
    iface().specifics(GIMP, timeout=30)  # creates sourceRef
    subprocess.run(["flatpak", "remote-modify", "--user", "--no-gpg-verify", "flathub"], check=True)
if PART == "progress":
    d = json.loads(iface().specifics(KRITA, timeout=30))
    over("size up front including runtime: %s" % d, d.get("downloadSize", 0) > 26e6 and d.get("apps", 0) > 24e6 and d["takesSpace"] > d["apps"])
    over("permissions", set(d.get("smi", [])) == {"files", "internet", "sound"})
    over("unknown app reports an error", json.loads(iface().specifics("app/org.missing.Nothing/x86_64/stable", timeout=30)).get("error") == "missing")

    iface().install(GIMP, "GIMP", ""); over("does not install an unsigned app", wait(lambda: (job("org.gimp.GIMP") or {}).get("status") == "error", 15) and not je("org.gimp.GIMP"))
    subprocess.run(["flatpak", "remote-modify", "--user", "--no-gpg-verify", "flathub"], check=True)
    speed(8000); iface().install(KRITA, "Krita", "org.kde.krita"); iface().install(KRITA, "Krita", ""); iface().install(GIMP, "GIMP", "")
    ratios = []; remaining = []
    def watch():
        s = status(); u = next((x for x in s["tasks"] if x["id"] == "org.kde.krita"), None)
        if u: ratios.append(u["ratio"]); remaining.append(u["remaining"])
        return not u
    over("queue holds two jobs, not three", len(status()["tasks"]) == 2 and job("org.gimp.GIMP")["status"] == "waiting")
    def noError():
        u = job("org.kde.krita") or {}
        return watch() or u.get("status") == "error"
    over("installation finishes", wait(noError, 30) and je("org.kde.krita"))
    if not je("org.kde.krita"): print("     ", status()["tasks"], open(ORIGIN_SOURCE + "/service.log").read()[-1500:]); p.kill(); sys.exit(1)
    over("progress grows and never drops (%d different)" % len(set(ratios)), len(set(ratios)) > 5 and ratios == sorted(ratios) and ratios[-1] <= 1)
    over("remaining time estimate", any(0 <= z < 30 for z in remaining))
    over("second in queue gets done", wait(lambda: je("org.gimp.GIMP"), 15))
    progress = [x for x in record[0].get("progress", [])] if record else []
    over("standard for the island: app, percent and bytes", bool(record) and record[0]["apps"] == ID + ".store" and any("percent" in x for x in progress) and any("totalBytes" in x for x in progress))
    over("standard: end without error", wait(lambda: len(terminated) >= 2, 3) and terminated[-2:] == [0, 0] and terminated[0] != 0)
    wait(lambda: panel and not panel[-1][2], 3)
    over("panel got the bar and hid it again", any(v and 0 < q < 1 for _, q, v in panel) and panel[-1][2] is False and panel[-1][0] == "application://%s.store.desktop" % ID)

    iface().remove("org.kde.krita"); over("removal", wait(lambda: not je("org.kde.krita"), 10) and je("org.gimp.GIMP"))

elif PART == "cancellation":
    speed(3000); iface().install(KRITA, "Krita", ""); wait(lambda: job("org.kde.krita")["ratio"] > 0.05, 10)
    iface().cancel("org.kde.krita"); over("cancel", wait(lambda: not job("org.kde.krita"), 5) and not je("org.kde.krita"))
    iface().install(KRITA, "Krita", ""); wait(lambda: job("org.kde.krita")["ratio"] > 0.05, 10); server.p.cancelRequested()
    over("cancel through the standard", wait(lambda: not job("org.kde.krita"), 5) and not je("org.kde.krita"))

    iface().install(KRITA, "Krita", ""); wait(lambda: job("org.kde.krita")["ratio"] > 0.1, 10)
    p.send_signal(signal.SIGKILL); p.wait(); toc(0.3); speed(40000); launch()
    over("finishes by itself after being killed", wait(lambda: je("org.kde.krita"), 15)); over("removal works after kill too", (iface().remove("org.kde.krita"), wait(lambda: not je("org.kde.krita"), 10))[1])

elif PART == "network":
    speed(3000); iface().install(KRITA, "Krita", ""); wait(lambda: job("org.kde.krita")["ratio"] > 0.05, 10)
    os.kill(int(open(ORIGIN_SOURCE + "/server.pid").read()), signal.SIGKILL)
    def offlineCount(): return (job("org.kde.krita") or {}).get("status") == "offlineCount"
    def server(): subprocess.Popen(["python3", "server.py", open(ORIGIN_SOURCE + "/port").read()], cwd=ORIGIN_SOURCE); wait(lambda: os.path.exists(ORIGIN_SOURCE + "/port"), 3); toc(0.4)
    over("outage midway waits for internet", wait(offlineCount, 25)); n = len(terminated)
    over("and progress stays in the panel", n == 0 and len(record) == 1)
    iface().cancel("org.kde.krita"); toc(0.4); over("waiting can be cancelled", job("org.kde.krita") is None and wait(lambda: len(terminated) == 1, 2))
    iface().install(KRITA, "Krita", ""); over("without network from the start also waits", wait(offlineCount, 25))
    server(); speed(40000); over("finishes by itself when network returns", wait(lambda: je("org.kde.krita"), 40)); print("     ", job("org.kde.krita"))
    iface().remove("org.kde.krita"); wait(lambda: not je("org.kde.krita"), 10)
    speed(3000); iface().install(KRITA, "Krita", ""); wait(lambda: job("org.kde.krita")["ratio"] > 0.05, 10); pid = int(subprocess.check_output(["pgrep", "-n", "-f", "server.py " + open(ORIGIN_SOURCE + "/port").read()]))
    os.kill(pid, signal.SIGSTOP); over("when nothing arrives it says so", wait(lambda: (job("org.kde.krita") or {}).get("isStalled"), 22))
    os.kill(pid, signal.SIGCONT); speed(40000); over("and continues", wait(lambda: je("org.kde.krita"), 20))
    # Half an hour offline is an error; the test shortens the wait
    os.environ["LEVEN_TRIAL_NETWORK"] = "1"; p.send_signal(signal.SIGTERM); p.wait(5); toc(0.3); launch(); os.kill(pid, signal.SIGKILL)
    iface().install(GIMP, "GIMP", ""); over("does not wait forever", wait(lambda: (job("org.gimp.GIMP") or {}).get("error") == "network", 30))
    iface().forget("org.gimp.GIMP"); toc(0.4); over("error can be closed", job("org.gimp.GIMP") is None)
    subprocess.run(["flatpak", "uninstall", "--user", "-y", "--noninteractive", "org.kde.krita"], capture_output=True)
    over("notices outside change", wait(lambda: not je("org.kde.krita"), 5))

elif PART == "spot":
    # Small in-memory disk; Flatpak always reserves 500 MB, mount counts in MiB
    DISK = os.environ["XDG_DATA_HOME"]
    def disk(mb): subprocess.run(["mount", "-o", "remount,size=%dM" % mb, DISK], check=True)
    disk(490); d = json.loads(iface().specifics(KRITA, timeout=30)); over("says up front how much is missing: %s" % d.get("isMissing"), 5e6 < d.get("isMissing", 0) < 40e6)
    iface().install(KRITA, "Krita", ""); over("does not start and says how much", wait(lambda: (job("org.kde.krita") or {}).get("error") == "spot", 15) and 5e6 < job("org.kde.krita")["isMissing"] < 40e6)
    disk(600); speed(3000); iface().install(KRITA, "Krita", ""); wait(lambda: (job("org.kde.krita") or {}).get("ratio", 0) > 0.05, 10)
    with open(DISK + "/film", "wb") as f: f.write(b"x" * 115_000_000)
    over("notices disk filled midway", wait(lambda: (job("org.kde.krita") or {}).get("error") == "spot", 25)); print("     ", job("org.kde.krita"), [r for r in open(ORIGIN_SOURCE + "/service.log") if r.startswith("org.kde.krita")][-1:])
    os.remove(DISK + "/film"); speed(40000); iface().install(KRITA, "Krita", ""); over("works after freeing space", wait(lambda: je("org.kde.krita"), 20))

elif PART == "updates":
    iface().install(GIMP, "GIMP", ""); iface().install(FORMER, "Stará", ""); wait(lambda: je("org.trial.Former"), 10)
    s = ORIGIN_SOURCE + "/apps/org.gimp.GIMP"; open(s + "/files/version", "w").write("2")
    subprocess.run(["flatpak", "build-export", "--disable-sandbox", "-s", "2", ORIGIN_SOURCE + "/repo", s, "stable"], check=True, capture_output=True)
    subprocess.run(["flatpak", "build-commit-from", "--src-ref=app/org.trial.Former/x86_64/stable", "--end-of-life-rebase=org.trial.Former=org.trial.FreshOne", "--force", ORIGIN_SOURCE + "/repo", FORMER], check=True, capture_output=True)
    subprocess.run(["flatpak", "build-update-repo", ORIGIN_SOURCE + "/repo"], check=True, capture_output=True)
    iface().checkNow(True); over("finds updates", wait(lambda: len(status()["updates"]) >= 2, 20)); print("     ", status()["updates"])
    iface().runUpdate(""); wait(lambda: not status()["tasks"], 20)
    over("updates and replaces the renamed one", wait(lambda: je("org.trial.FreshOne") and not je("org.trial.Former"), 5) and not status()["updates"])
    over("app list downloaded", os.path.exists(os.environ["XDG_DATA_HOME"] + "/flatpak/appstream/flathub/x86_64/active/appstream.xml"))
    t = status()["checkedAt"]; iface().checkNow(False); toc(1); over("does not ask twice a day", status()["checkedAt"] == t)
elif PART == "permissions":
    speed(40000); [iface().install(r, "", "") for r in (KRITA, GIMP, FORMER)]; wait(lambda: len(status()["installed"]) >= 3, 25)
    def version(i): return open(os.environ["XDG_DATA_HOME"] + "/flatpak/app/%s/current/active/files/version" % i).read().strip()
    def publishRelease(i, v, alter=lambda m: m):
        s = ORIGIN_SOURCE + "/apps/" + i; open(s + "/files/version", "w").write(v); m = open(s + "/metadata").read(); open(s + "/metadata", "w").write(alter(m))
        subprocess.run(["flatpak", "build-export", "--disable-sandbox", "-s", v, ORIGIN_SOURCE + "/repo", s, "stable"], check=True, capture_output=True)
    camera = lambda m: m.replace("filesystems=host;", "filesystems=host;\ndevices=all;")
    publishRelease("org.kde.krita", "2"); publishRelease("org.gimp.GIMP", "2", camera); publishRelease("org.trial.FreshOne", "2", lambda m: m + "[Session Bus Policy]\norg.freedesktop.systemd1=talk\n")
    subprocess.run(["flatpak", "build-commit-from", "--src-ref=app/org.trial.Former/x86_64/stable", "--end-of-life-rebase=org.trial.Former=org.trial.FreshOne", "--force", ORIGIN_SOURCE + "/repo", FORMER], check=True, capture_output=True)
    restore = lambda: subprocess.run(["flatpak", "build-update-repo", ORIGIN_SOURCE + "/repo"], check=True, capture_output=True); restore()
    iface().checkNow(True); wait(lambda: status()["checkedAt"] and not status()["isChecking"], 20); n = status()["newPermissions"]
    over("says up front who wants more: %s" % n, n == {"org.gimp.GIMP": ["devices"], "org.trial.Former": ["system"]})
    iface().runUpdate(""); wait(lambda: not status()["tasks"], 25)
    over("the others get updated", version("org.kde.krita") == "2" and "app/org.kde.krita/x86_64/stable" not in status()["updates"])
    over("the one wanting more stayed as it was", version("org.gimp.GIMP") == "1" and GIMP in status()["updates"])
    over("gets no permissions even by renaming", je("org.trial.Former") and not je("org.trial.FreshOne"))
    iface().runUpdate("org.gimp.GIMP"); over("alone without consent ends with an explanation", wait(lambda: (job("org.gimp.GIMP") or {}).get("error") == "permissions", 15) and version("org.gimp.GIMP") == "1")
    publishRelease("org.gimp.GIMP", "3", lambda m: m.replace("pulseaudio;", "pulseaudio;cups;")); restore()
    iface().updateWithPermissions("org.gimp.GIMP", ["devices"]); over("consent covers no more than what the user saw", wait(lambda: (job("org.gimp.GIMP") or {}).get("error") == "permissions" and "printing" in status()["newPermissions"]["org.gimp.GIMP"], 15) and version("org.gimp.GIMP") == "1")
    iface().updateWithPermissions("org.gimp.GIMP", ["devices", "printing"]); over("updates after consent", wait(lambda: not job("org.gimp.GIMP") and version("org.gimp.GIMP") == "3", 15) and "org.gimp.GIMP" not in status()["newPermissions"])

elif PART == "system":
    helper = subprocess.Popen(["/usr/libexec/flatpak-system-helper", "--session", "--no-idle-exit"], stderr=open(ORIGIN_SOURCE + "/helper.log", "w"))
    wait(lambda: bus.name_has_owner("org.freedesktop.Flatpak.SystemHelper"), 5); speed(40000)
    S = os.environ["FLATPAK_SYSTEM_DIR"]; U = os.environ["XDG_DATA_HOME"] + "/flatpak"
    KDE = "org.kde.krita"; GI = "org.gimp.GIMP"
    def version(i, kde=S):
        try: return open(kde + "/app/%s/current/active/files/version" % i).read().strip()
        except OSError: return ""
    def publishRelease(i, v, alter=lambda m: m):
        s = ORIGIN_SOURCE + "/apps/" + i; open(s + "/files/version", "w").write(v); m = open(s + "/metadata").read(); open(s + "/metadata", "w").write(alter(m))
        subprocess.run(["flatpak", "build-export", "--disable-sandbox", "-s", v, ORIGIN_SOURCE + "/repo", s, "stable"], check=True, capture_output=True)
        subprocess.run(["flatpak", "build-update-repo", ORIGIN_SOURCE + "/repo"], check=True, capture_output=True)
    subprocess.run(["flatpak", "remote-add", "--system", "--no-gpg-verify", "flathub", "file://" + ORIGIN_SOURCE + "/repo"], check=True)
    subprocess.run(["flatpak", "install", "--system", "-y", "--noninteractive", "flathub", KRITA, GIMP], check=True, capture_output=True)
    over("shows as shared", wait(lambda: je(KDE) and status()["installed"][KDE]["system"], 8))
    publishRelease(KDE, "2"); publishRelease(GI, "2", lambda m: m.replace("filesystems=host;", "filesystems=host;\ndevices=all;"))
    os.environ["LEVEN_TRIAL_SHORTWAIT"] = "yes"; os.environ["LEVEN_TRIAL_PEOPLE"] = "1"; p.send_signal(signal.SIGTERM); p.wait(5); toc(0.3); launch()
    iface().checkNow(False); over("shared one updates by itself", wait(lambda: version(KDE) == "2" and not status()["tasks"], 25)); toc(1)
    over("and no second one appeared next to it", not os.path.exists(U + "/app/" + KDE))
    over("with new permissions waits for the user", version(GI) == "1" and GI in status()["newPermissions"])
    over("is in history", [h["id"] for h in status()["history"]] == [KDE])
    iface().updateWithPermissions(GI, status()["newPermissions"][GI]); over("updates after consent", wait(lambda: version(GI) == "2" and not status()["tasks"], 20))
    BASE = S + "/runtime/org.trial.Base/x86_64/"
    subprocess.run("cp -r base base2; sed -i 's|/1$|/2|' base2/metadata; flatpak build-export --disable-sandbox --runtime repo base2 2", shell=True, cwd=ORIGIN_SOURCE, check=True, capture_output=True)
    def newBase(i, v): publishRelease(i, v, lambda m: m.replace("Base/x86_64/1", "Base/x86_64/2")); iface().checkNow(True); wait(lambda: any(i in x for x in status()["updates"]) and not status()["isChecking"], 15)
    subprocess.run(["flatpak", "install", "--user", "-y", "--noninteractive", "flathub", FORMER], capture_output=True)
    over("my app did not download the runtime again", not os.path.exists(U + "/runtime/org.trial.Base") and os.path.exists(U + "/app/org.trial.Former"))
    newBase(KDE, "2.1"); iface().runUpdate(KDE); wait(lambda: version(KDE) == "2.1" and not status()["tasks"], 20)
    newBase(GI, "2.1"); iface().runUpdate(GI); wait(lambda: version(GI) == "2.1" and not status()["tasks"], 20); toc(0.5)
    over("runtime needed by my app stayed", os.path.exists(BASE + "1") and os.path.exists(BASE + "2"))
    iface().remove("org.trial.Former"); wait(lambda: not status()["tasks"] and not je("org.trial.Former"), 15)
    os.environ["LEVEN_TRIAL_PEOPLE"] = "2"; p.send_signal(signal.SIGTERM); p.wait(5); toc(0.3); launch()
    publishRelease(GI, "2.2"); iface().checkNow(True); wait(lambda: GIMP in status()["updates"] and not status()["isChecking"], 15); iface().runUpdate(GI); wait(lambda: version(GI) == "2.2" and not status()["tasks"], 20); toc(0.5)
    over("with more people on the computer nothing is cleaned", os.path.exists(BASE + "1"))
    os.environ["LEVEN_TRIAL_PEOPLE"] = "1"; p.send_signal(signal.SIGTERM); p.wait(5); toc(0.3); launch()
    publishRelease(GI, "2.3"); iface().checkNow(True); wait(lambda: GIMP in status()["updates"] and not status()["isChecking"], 15); iface().runUpdate(GI); wait(lambda: version(GI) == "2.3" and not status()["tasks"], 20); toc(0.5)
    over("otherwise old runtime goes and new stays", not os.path.exists(BASE + "1") and os.path.exists(BASE + "2"))
    subprocess.run(["flatpak", "install", "--user", "-y", "--noninteractive", "flathub", KRITA], check=True, capture_output=True)
    wait(lambda: not status()["installed"][KDE]["system"], 8); publishRelease(KDE, "3"); iface().checkNow(True); wait(lambda: KRITA in status()["updates"] and not status()["isChecking"], 15)
    iface().runUpdate(KDE); over("of two copies both get fixed", wait(lambda: version(KDE) == version(KDE, U) == "3" and not status()["tasks"], 25)); toc(0.8)
    iface().remove(KDE); over("only mine is removed", wait(lambda: not version(KDE, U) and not status()["tasks"], 20) and version(KDE) == "3"); toc(0.8)
    wait(lambda: status()["installed"].get(KDE, {}).get("system"), 8)
    iface().remove(KDE); over("then the shared one can be removed too", wait(lambda: not version(KDE) and not je(KDE), 20))
    helper.kill()

elif PART == "automatically":
    speed(40000); [iface().install(r, "", "") for r in (KRITA, GIMP)]; wait(lambda: je("org.kde.krita") and je("org.gimp.GIMP") and not status()["tasks"], 25)
    def version(i): return open(os.environ["XDG_DATA_HOME"] + "/flatpak/app/%s/current/active/files/version" % i).read().strip()
    def publishRelease(i, v, alter=lambda m: m):
        s = ORIGIN_SOURCE + "/apps/" + i; open(s + "/files/version", "w").write(v); m = open(s + "/metadata").read(); open(s + "/metadata", "w").write(alter(m))
        subprocess.run(["flatpak", "build-export", "--disable-sandbox", "-s", v, ORIGIN_SOURCE + "/repo", s, "stable"], check=True, capture_output=True)
        subprocess.run(["flatpak", "build-update-repo", ORIGIN_SOURCE + "/repo"], check=True, capture_output=True)
    FILE = os.environ["XDG_STATE_HOME"] + "/" + ID + "/installation.json"
    def dayLater(shortWait="yes"):
        """As if a day passed since the last check"""
        p.send_signal(signal.SIGTERM); p.wait(5); toc(0.3)
        d = json.load(open(FILE)); d["checkedAt"] = 1; json.dump(d, open(FILE, "w")); os.environ["LEVEN_TRIAL_SHORTWAIT"] = shortWait; launch()
        iface().checkNow(False); wait(lambda: status()["checkedAt"] > 1 and not status()["isChecking"], 20); toc(0.5); wait(lambda: not status()["tasks"], 20); toc(0.8)
    publishRelease("org.kde.krita", "2"); publishRelease("org.gimp.GIMP", "2", lambda m: m.replace("filesystems=host;", "filesystems=host;\ndevices=all;"))
    dayLater("ne"); over("waits at a bad moment", version("org.kde.krita") == "1" and KRITA in status()["updates"])
    os.environ["LEVEN_TRIAL_SHORTWAIT"] = "yes"; p.send_signal(signal.SIGTERM); p.wait(5); toc(0.3); launch(); toc(0.5)
    iface().setAutomatic(False); iface().checkNow(False); toc(2); over("when off does nothing", version("org.kde.krita") == "1")
    iface().setAutomatic(True); iface().checkNow(False); over("updates by itself at a good moment, even without a new check", wait(lambda: version("org.kde.krita") == "2" and not status()["tasks"], 20)); toc(0.8)
    over("one wanting new permissions waits for the user", version("org.gimp.GIMP") == "1" and "org.gimp.GIMP" in status()["newPermissions"])
    h = status()["history"]; over("what and when is recorded", len(h) == 1 and h[0]["id"] == "org.kde.krita" and h[0]["isAutomatic"] and time.time() - h[0]["when"] < 60)
    iface().undo("org.kde.krita"); over("can be reverted", wait(lambda: version("org.kde.krita") == "1" and not status()["tasks"], 20)); print("     ", status()["tasks"]); toc(0.8)
    h = status()["history"]; over("revert is visible and is not another update", len(h) == 1 and h[0].get("wasRolledBack") is True)
    dayLater(); over("reverted one is not forced next day", version("org.kde.krita") == "1" and KRITA in status()["updates"])
    publishRelease("org.kde.krita", "3"); dayLater(); over("a newer one is", version("org.kde.krita") == "3" and len(status()["history"]) == 2)
    os.kill(int(open(ORIGIN_SOURCE + "/server.pid").read()), signal.SIGKILL); publishRelease("org.kde.krita", "4")
    dayLater(); over("without network nothing stays hanging", not status()["tasks"] and version("org.kde.krita") == "3")

elif PART == "requests":
    # leven-apps command with user confirmation; window-replacement.sh stands in for the window
    O = os.environ["TEST_WINDOW"]; FOLDER = os.path.dirname(SERVICE)
    def answer(o): open(O + "/answer", "w").write(o)
    def wins(): return len(open(O + "/window.count").readlines()) if os.path.exists(O + "/window.count") else 0
    def release(*a, **env): return subprocess.Popen([FOLDER + "/leven-apps", *a], stdout=subprocess.PIPE, text=True, env={**os.environ, **env})
    def result(q, s=30): wait(lambda: q.poll() is not None, s); return q.returncode, json.loads(q.stdout.read())
    def apps(*a, **env): return result(release(*a, **env))
    def again():
        p.send_signal(signal.SIGTERM); p.wait(5); toc(0.3); return launch()
    K, G, S = "org.kde.krita", "org.gimp.GIMP", "org.trial.Former"; BOUNDS = os.environ["XDG_STATE_HOME"] + "/" + ID + "/requests.json"
    speed(40000)
    over("without app list it says so", apps("search", "krita")[0] == 8)
    iface().checkNow(True); wait(lambda: status()["checkedAt"] and not status()["isChecking"], 20)
    k, v = apps("search", "krita"); over("search", k == 0 and [a["id"] for a in v["apps"]] == [K])
    k, v = apps("info", K); over("info with size and permissions", k == 0 and v["app"]["downloadBytes"] > 20e6 and "files" in v["app"]["permissions"])
    answer("yes"); k, v = apps("install", "org.missing.Nothing"); over("unknown app: code 3 and no window", k == 3 and wins() == 0)
    over("rejects nonsense instead of a name", apps("install", "../../etc")[0] == 2 and apps("install", "--user")[0] == 2)

    k, v = apps("install", K); over("installs after approval: %s" % v, k == 0 and v["status"] == "installed" and je(K) and wins() == 1)
    u = json.load(open(O + "/window.json")); over("window gets publisher, size, permissions and requester: %s" % u.get("requester"), u["author"] == "Zkouška" and u["downloadSize"] > 20e6 and "files" in u["smi"] and u["verified"] is False and "trial-installation" in u["requester"])
    k, v = apps("install", K); over("installed one does not ask again", k == 0 and wins() == 1)

    answer("wait"); q = release("install", G); wait(lambda: wins() == 2, 5); pid = int(open(O + "/window.pid").read())
    k, v = apps("install", S); over("second request at once: %s" % v.get("error"), k == 6 and v["error"] == "busy" and wins() == 2)
    q.kill(); q.wait(); over("when requester exits the window disappears", wait(lambda: not os.path.exists("/proc/%d" % pid), 5))

    answer("crash"); k, v = apps("install", G); over("crashed window is not consent", k == 7 and not je(G))
    answer("ne"); k, v = apps("install", G); over("rejection: code 4 and nothing installs", k == 4 and v["error"] == "denied" and not je(G) and not status()["tasks"])
    n = wins(); answer("yes"); k, v = apps("install", G); over("does not ask for an hour after rejection", k == 6 and v["error"] == "rate_limited" and wins() == n)
    again(); over("not even after service restart", apps("install", G)[0] == 6 and wins() == n)
    answer("wait"); k, v = apps("install", S); over("expires without answer: code 5", k == 5 and not je(S))
    k, v = apps("install", S); over("third failure", k == 5); n = wins(); answer("yes")
    k, v = apps("install", "org.trial.FreshOne"); over("after three failures it is quiet for everyone", k == 6 and wins() == n)

    p.send_signal(signal.SIGTERM); p.wait(5); os.remove(BOUNDS); launch()
    n = wins(); answer("ne"); iface().install(GIMP, "Neškodný nástroj", ""); over("direct call asks too", wait(lambda: wins() == n + 1, 15)); toc(1)
    over("and nothing after rejection", not je(G) and not status()["tasks"]); over("caller cannot make up the name in the window", json.load(open(O + "/window.json"))["label"] == "GIMP")
    answer("yes"); iface().install(FORMER, "", ""); over("installs after approval", wait(lambda: je(S), 20))
    try: iface().updateWithPermissions(K, ["system"]); over("foreign program cannot approve new permissions", False)
    except dbus.DBusException as e: over("foreign program cannot approve new permissions", "AccessDenied" in e.get_dbus_name())
    k = len(notification); toc(1.5); over("approved one is not called foreign", not any("Nová aplikace" in x for x in notification))
    subprocess.run(["flatpak", "install", "--user", "-y", "--noninteractive", "flathub", "org.trial.FreshOne"], check=True, capture_output=True)
    over("announces app added with flatpak command", wait(lambda: any(x == "Nová aplikace: Nová" for x in notification[k:]), 10)); print("     ", notification)
    p.send_signal(signal.SIGTERM); p.wait(5); os.remove(BOUNDS); launch(); n = wins(); answer("yes")
    over("no window shown remotely", apps("install", S, SSH_CONNECTION="1.2.3.4 1 1.2.3.4 22")[0] == 7 and wins() == n)
    k, v = apps("remove", K); over("removal after approval", k == 0 and v["status"] == "not_installed" and wait(lambda: not je(K), 5) and json.load(open(O + "/window.json"))["removeButton"] is True)
    k, v = apps("remove", K); over("missing one is not removed and not asked about", k == 0 and wins() == n + 1)
    speed(3000); k, v = apps("install", K, "--wait", "3"); over("long download: code 10", k == 10 and v["status"] == "installing")
    k, v = apps("status", K); over("status shows progress", v["status"] == "installing" and 0 <= v["progress"] < 1)
    iface().cancel(K); wait(lambda: not job(K), 5)
    over("live service knows no window substitute", b"LEVEN_TRIAL_WINDOW" not in open(FOLDER + "/leven-installation", "rb").read() and b"LEVEN_TRIAL_WINDOW" in open(SERVICE, "rb").read())
p.send_signal(signal.SIGTERM); over("logout ends it", p.wait(5) == 0)
sys.exit(errorCount > 0)
