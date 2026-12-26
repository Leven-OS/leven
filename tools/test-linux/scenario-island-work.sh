# Island with work progress: small, expanded, stuck, strip only, done
. "$(dirname "$SCENARIO")/island.inc"
python3 - <<'P' &
import dbus,time
b=dbus.SessionBus()
s=dbus.Interface(b.get_object("org.kde.JobViewServer","/JobViewServer"),"org.kde.JobViewServerV2")
j=dbus.Interface(b.get_object("org.kde.JobViewServer",s.requestView("org.levenos.files",1,dbus.Dictionary({},signature="sv"))),"org.kde.JobViewV3")
u=lambda **k: j.update(dbus.Dictionary(k,signature="sv"))
for p in range(20,95):
    u(title="Kopírování",infoMessage="12 fotek, 118 z 410 MB",percent=dbus.UInt32(p)); time.sleep(.2)
u(infoMessage="Zkopírováno 12 položek"); j.terminate(dbus.UInt32(0),"",dbus.Dictionary({},signature="sv")); time.sleep(1)
P
K=$!; sleep 1.2; over "a short job is not shown" equals "$(islandWindows)" 0
sleep 2.2; screenshot o-work; over "a longer one is" equals "$(islandWindows)" 1
input click 960 24; sleep 0.8; screenshot o-work-isLarge; input key_cap esc; sleep 0.5; input motion 300 700
apply spaces false; sleep 1; screenshot o-stuck
apply islandStrip true; sleep 0.9; screenshot o-strip
input motion 960 1; sleep 1.2; screenshot o-leaned; input motion 300 700; sleep 1
apply islandStrip false; apply spaces true
for i in $(seq 40); do kill -0 $K 2>/dev/null || break; sleep 0.2; done; screenshot o-done
sleep 6; over "disappears when done" equals "$(islandWindows)" 0
islandErrors
