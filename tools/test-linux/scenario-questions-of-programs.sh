# Program asks via portal: camera access and what to open a file with
R=$(mktemp); ask() { : > "$R"; python3 - "$ID" "$@" > "$R" 2>&1 <<'P' &
import dbus,sys
ID,co=sys.argv[1:3]; b=dbus.SessionBus(); o=b.get_object(ID+".Shell","/org/freedesktop/portal/desktop"); V=lambda d:dbus.Dictionary(d,signature="sv")
if co=="camera":
    r,x=dbus.Interface(o,"org.freedesktop.impl.portal.Access").AccessDialog(dbus.ObjectPath("/zk/k"),"org.levenos.photos","","Povolit aplikaci Fotky používat kameru?","Aplikace chce snímat obraz z kamery.","Změnit to můžete kdykoli v Nastavení.",V({}),timeout=40)
    print(int(r))
else:
    r,x=dbus.Interface(o,"org.freedesktop.impl.portal.AppChooser").ChooseApplication(dbus.ObjectPath("/zk/a"),"org.trial","",dbus.Array([ID+".editor",ID+".files"],signature="s"),V({"filename":"flush.txt","content_type":"text/plain"}),timeout=40)
    print(int(r),x.get("choice",""))
P
sleep 1.6; }
answer() { for i in $(seq 20); do [ -s "$R" ] && break; sleep 0.2; done; sed 's/ *$//' "$R" | tail -3; }
ask camera; input key_cap enter; sleep 0.5; over "a half-typed Enter allows nothing" [ ! -s "$R" ]; screenshot op-camera
input key_cap esc; over "Esc does not allow" equals "$(answer)" 1
ask camera; input key_cap tab; input key_cap tab; input key_cap enter; over "the button allows" equals "$(answer)" 0
ask instead; screenshot op-instead; input key_cap enter; over "the selection returns the first offered one" equals "$(answer)" "0 $ID.editor"
ask instead; input click 200 200; sleep 0.4; over "clicking beside does nothing" [ ! -s "$R" ]; input key_cap esc; over "Esc does not choose" equals "$(answer)" 1
R1=$R; ask camera; R=$(mktemp); ask instead; input key_cap esc; sleep 1.2; screenshot op-secondOne; over "the second question waits for the first" bash -c "[ -s $R1 ] && [ ! -s $R ]"
input key_cap enter; over "and then asks" equals "$(answer)" "0 $ID.editor"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a|Binding loop' $HOME/record/$NAME-shell.log"
