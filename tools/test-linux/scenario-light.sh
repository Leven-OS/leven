N="$XDG_CONFIG_HOME/$ID/settings.json"
# Pin via context menu, restart the shell and check it stayed
input click 34 1048; sleep 0.8; input toRight 66 500; sleep 0.4; input click 140 555; sleep 0.5
over "pinning to panel is saved right away" grep -q kolourpaint "$N"
sed -i 's/"dark": true/"dark": false/' "$N"
launch dolphin; sleep 2
again
over "settings survive restart" grep -q kolourpaint "$N"
input click 34 1048; sleep 1
screenshot l-menu
echo "{ rozbite" > "$N"; rm -f "$N.backup"
again
over "damaged settings do not crash the shell" kill -0 $shell
over "damaged settings are kept aside" ls "$N".poskozeno-*
over "damaged settings are survived by window frame too" [ -n "$(window dolphin)" ]
