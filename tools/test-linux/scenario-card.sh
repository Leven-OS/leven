# Which renderer is used and CPU cost when idle and moving
"$Q" org.kde.KWin /KWin supportInformation | grep -iE "renderer|Compositing Type|vendor|driver:|opengl version|Animation" 
cpu() { local p=$(pgrep -s 0 -x "$1" | head -1); local a=$(awk '{print $14+$15}' /proc/$p/stat); sleep 3; local b=$(awk '{print $14+$15}' /proc/$p/stat); echo "$1 $2: $(( (b-a)/3 )) %"; }
dolphin >/dev/null 2>&1 & sleep 3
cpu kwin_wayland idleTime & cpu leven-shell idleTime; wait $!
( for i in 1 2 3 4 5 6; do invoke toggleMenu; sleep 0.5; done ) & cpu kwin_wayland menu & cpu leven-shell menu; sleep 0.3
screenshot ka-menu
