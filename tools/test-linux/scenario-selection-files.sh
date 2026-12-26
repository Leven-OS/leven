# Open and Save dialogs for foreign programs, via the portal's interface
D=$XDG_DATA_HOME/v; mkdir -p "$D/Dovolená" "$D/Stará"; for i in 1 2 3; do ffmpeg -y -nostdin -loglevel error -f lavfi -i "gradients=s=300x200:d=1:seed=$i" -frames:v 1 "$D/fotka$i.png"; done; echo a > "$D/smlouva.txt"; echo b > "$D/flush.odt"
R=$(mktemp); submitRequest() { : > "$R"; python3 - "$ID" "$D" "$@" > "$R" 2>&1 <<'P' &
import dbus,sys
ID,D,co=sys.argv[1:4]; b=dbus.SessionBus()
o=dbus.Interface(b.get_object(ID+".Shell","/org/freedesktop/portal/desktop"),"org.freedesktop.impl.portal.FileChooser")
S=lambda t:dbus.ByteArray(t.encode()+b"\0")
f=dbus.Array([dbus.Struct(("Obrázky",dbus.Array([dbus.Struct((dbus.UInt32(0),"*.[pP][nN][gG]"),signature="us"),dbus.Struct((dbus.UInt32(1),"image/jpeg"),signature="us")],signature="(us)")),signature="sa(us)"),
  dbus.Struct(("Všechny soubory",dbus.Array([dbus.Struct((dbus.UInt32(0),"*"),signature="us")],signature="(us)")),signature="sa(us)")],signature="(sa(us))")
v={"openButton":{"multiple":True,"filters":f},"folder":{"directory":True},"saveOption":{"current_name":"fotka1.png","filters":f},"save-fresh":{"current_name":"nová","filters":f}}[co]
v["current_folder"]=S(D)
m=o.SaveFile if co.startswith("save") else o.OpenFile
r,x=m(dbus.ObjectPath("/zk/"+co.replace("-","_")),"org.trial","","",dbus.Dictionary(v,signature="sv"),timeout=60)
print(int(r)," ".join(u.rsplit("/",1)[1] for u in x.get("uris",[])),"|",x["current_filter"][0] if "current_filter" in x else "")
P
sleep 2.6; read -r NX NY NW NH < <(window); }
k() { input "$1" $((NX+$2)) $((NY+$3)); sleep 0.5; }
answer() { for i in $(seq 25); do [ -s "$R" ] && break; sleep 0.2; done; sed "s/ *|/|/; s/ *$//" "$R"; }
submitRequest openButton; echo "window $NX $NY $NW $NH"; screenshot v-openButton
over "ukáže se naše okno" [ "$(detect 'String(workspace.activeWindow.caption)')" = "Vyberte soubory" ]
input key_cap esc; over "Esc zruší" equals "$(answer)" "1|"
submitRequest openButton; input writeOut f; sleep 0.5; input key_cap enter; over "filtr nechá obrázky a Enter vrátí vybraný" equals "$(answer)" "0 fotka1.png| Obrázky"
submitRequest folder; screenshot v-folder; k click $((NW-60)) $((NH-28)); over "bez výběru vrátí otevřenou složku" equals "$(answer)" "0 v|"
submitRequest saveOption; screenshot v-saveOption; input key_cap enter; sleep 0.7; screenshot v-overwritePrompt
over "na existující se zeptá" [ ! -s "$R" ]
input key_cap esc; sleep 0.5; over "a nic se nestane" [ ! -s "$R" ]; input key_cap esc; sleep 0.8
submitRequest save-fresh; input key_cap enter; over "nový soubor dostane příponu" equals "$(answer | python3 -c 'import sys,urllib.parse; print(urllib.parse.unquote(sys.stdin.read()).strip())')" "0 nová.png| Obrázky"
over "žádné okno nezbylo" bash -c "[ -z \"$(window files)\" ]"
over "bez chyb v záznamu" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-shell.log"
