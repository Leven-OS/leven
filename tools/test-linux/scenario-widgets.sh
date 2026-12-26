# Desktop widgets: saved ones show, note saves, editing and removal
mkdir -p "$XDG_STATE_HOME/$ID"; printf '{"version":1,"icons":{},"widgets":[{"kind":"clock","r":24,"y":24,"text":""},{"kind":"note","r":24,"y":208,"text":"Koupit mléko"},{"kind":"calendar","r":24,"y":392,"text":""}]}' > "$XDG_STATE_HOME/$ID/area.json"
again; screenshot w-widgets
input click 1700 330; sleep 0.3; input writeOut abc; sleep 1.2
over "note is saved" grep -q 'abc' "$XDG_STATE_HOME/$ID/area.json"
input toRight 700 500; sleep 0.6; screenshot w-menu
