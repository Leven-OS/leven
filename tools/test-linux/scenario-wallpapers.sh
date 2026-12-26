# Look over foreign wallpapers from WALLPAPERS: windows, menu and side panel for each
sh() { "$Q" "$ID.Shell" /Shell "$ID.Shell.$1" "${@:2}"; }
T=${WALLPAPERS:-$(readlink -f ../../design/wallpapers)}
leven-settings >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 2.5
leven-files "$HOME" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 2.5
leven-calculator >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 2.5
screenshot x-freshOne-windows
# Every title bar must stay visible after opening three windows
covered=$(detect '(()=>{const v=workspace.stackingOrder.filter(w=>w.normalWindow&&!w.skipTaskbar).map(w=>w.frameGeometry);return v.length+":"+v.filter((f,i)=>v.slice(i+1).some(g=>g.y<f.y+30&&g.y+g.height>f.y&&g.x<f.x+140&&g.x+g.width>f.x+f.width-140)).length})()')
over "new windows do not cover other titles ($covered)" [ "$covered" = 3:0 ]
detect 'workspace.stackingOrder.filter(w=>w.normalWindow).forEach(w=>{const s=String(w.resourceClass).includes("files");w.frameGeometry={x:s?620:880,y:s?330:60,width:s?960:1000,height:640}})' >/dev/null
for f in $(ls "$T"/*.* | grep -v front | head -${WALLPAPER_COUNT:-3}); do
    j=$(basename "${f%.*}"); apply wallpaper "\"file://$f\""; sleep 1.5
    input click 34 1048; sleep 1.2; screenshot "x-$j"; input key_cap esc; sleep 0.4
done
input click 1870 1048; sleep 1.2; screenshot x-sidebar
over "side panel opens above windows" [ "$(sh opened)" = sidebar ]
apply dark false; sleep 1.2; screenshot x-sidebar-light
input key_cap esc; sleep 0.5; input click 34 1048; sleep 1.2; screenshot x-light
