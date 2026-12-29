# Foreign programs, rapid actions and a shell crash
WHOLE="8 8 1904 1004"
launch dolphin; sleep 3; g0=$(window); hotkey "Window Maximize"; hotkey "Window Close"; sleep 1
launch dolphin; sleep 3; g=$(window); echo "dolphin: $g0 -> $g"; over "a program launched already maximized has gaps" equals "$g" "$WHOLE"
hotkey "Window Maximize"; g=$(window); echo "restored: $g"; over "and can be shrunk to a floating window" [ "${g##* }" -lt 990 -a "${g%% *}" -gt 100 ]
hotkey "Window Close"; sleep 1
for a in files calculator tasks; do leven-$a >/dev/null 2>&1 & done; sleep 5
z=$(detect '(()=>{const v=workspace.stackingOrder.filter(w=>w.normalWindow&&!w.skipTaskbar).map(w=>w.frameGeometry);return v.length+":"+v.filter((f,i)=>v.slice(i+1).some(g=>g.y<f.y+30&&g.y+g.height>f.y&&g.x<f.x+140&&g.x+g.width>f.x+f.width-140)).length+":"+v.filter(g=>g.x<8||g.y<8||g.y+g.height>1016||g.x+g.width>1912).length})()')
over "three windows at once: not covered and inside the space above the panel ($z)" [ "$z" = 3:0:0 ]
screenshot o-atOnce
hotkey "Window Quick Tile Left"; l=$(window files); kill -9 $shell; again; for i in 1 2 3 4; do p=$(window files); [ "$p" = "$l" ] && break; done; echo "crash: $l -> $p, active $(window)"; over "stays snapped after a shell crash" equals "$p" "$l"
hotkey "Window Maximize"; over "maximizes with gaps after a shell crash" equals "$(window)" "$WHOLE"
for i in 1 2 3 4 5; do "$Q" org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "Window Maximize"; sleep 0.12; "$Q" org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "Window Quick Tile Right"; sleep 0.12; done; sleep 1
input key_cap esc; sleep 0.8; over "quick alternation ends correctly" equals "$(window)" "964 8 948 1004"
