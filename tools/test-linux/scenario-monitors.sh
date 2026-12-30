# Where monitors stand: drag, apply, keep or go back, identify, orientation. Run with SCREEN_COUNT=2, any size and scale
places() { detect 'workspace.screens.map(s=>[s.name,s.geometry.x,s.geometry.y,s.geometry.width,s.geometry.height].join(",")).sort().join(" ")'; }
leven-settings screen >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 4; read -r X Y W V < <(window)
echo "window: $X $Y $W $V"; echo "screens: $(places)"; screenshot mo-page
# Logical sizes differ with the screen and its scale
read -r W0 H0 W1 H1 < <(detect '["Virtual-0","Virtual-1"].map(n=>workspace.screens.find(s=>s.name==n).geometry).map(g=>g.width+" "+g.height).join(" ")')
lefts() { detect 'workspace.screens.map(s=>s.name+":"+s.geometry.x).sort().join(" ")'; }
# A wider window keeps the page centred, positions are given for 1200
at() { read -r X Y W V < <(window); S=$(((W-1200)/2)); }
c() { at; input click $((X+S+$1)) $((Y+$2)); sleep "${3:-1}"; }
at; input relocate $((X+S+861)) $((Y+322)) $((X+S+340)) $((Y+335)); sleep 1; screenshot mo-dragged
over "nothing changes before Apply" equals "$(lefts)" "Virtual-0:0 Virtual-1:$W0"
c 1100 491 2; echo "after apply: $(places)"; screenshot mo-question
over "the second screen stands on the left, edges touching" equals "$(lefts)" "Virtual-0:$W1 Virtual-1:0"
input key_cap enter; sleep 2
over "Go back returns the previous places" equals "$(lefts)" "Virtual-0:0 Virtual-1:$W0"
at; input relocate $((X+S+861)) $((Y+322)) $((X+S+340)) $((Y+322)); sleep 1; c 1100 491 2
input key_cap tab; input key_cap enter; sleep 16
over "Keep stays after the countdown" equals "$(lefts)" "Virtual-0:$W1 Virtual-1:0"
c 994 491 1.5; screenshot mo-identify
over "a number shows on each screen" equals "$(detect 'workspace.stackingOrder.filter(w=>Math.round(w.frameGeometry.width)==200&&Math.round(w.frameGeometry.height)==200).map(w=>w.output.name).sort().join()')" "Virtual-0,Virtual-1"
sleep 4; over "the numbers go away" equals "$(detect 'workspace.stackingOrder.filter(w=>Math.round(w.frameGeometry.width)==200).length')" 0
# The orientation row is reached from the bottom, whatever the window height
bottom() { at; input wheelTurn $((X+W/2)) $((Y+V/2)) 30; sleep 1; }
bottom; screenshot mo-bottom
at; input click $((X+S+1078)) $((Y+V-471)); sleep 1; screenshot mo-orientation
# Lists open in the middle of the window
choose() { at; input click $((X+W/2-189)) $((Y+V/2+$1)); sleep 2; }
choose -9; echo "portrait: $(places)"; screenshot mo-portrait
size() { detect "[workspace.screens.find(s=>s.name=='$1').geometry].map(g=>g.width+'x'+g.height)[0]"; }
over "the second screen is turned to portrait" equals "$(size Virtual-1)" "${H1}x$W1"
over "the first screen stays beside it" equals "$(lefts)" "Virtual-0:$H1 Virtual-1:0"
input key_cap esc; sleep 2
over "Escape turns it back" equals "$(size Virtual-1) $(lefts)" "${W1}x$H1 Virtual-0:$W1 Virtual-1:0"
top() { at; input wheelTurn $((X+W/2)) $((Y+V/2)) -30; sleep 1; }
top; c 1063 173; screenshot mo-mirror-list
choose 12; screenshot mo-mirror-question
input key_cap tab; input key_cap enter; sleep 2; screenshot mo-mirrored
over "both screens show one picture" equals "$(detect 'workspace.screens.length')" 1
c 1063 173; choose -30; input key_cap tab; input key_cap enter; sleep 2; screenshot mo-extended
over "and the desktop extends again, side by side" equals "$(detect 'workspace.screens.length+" "+workspace.virtualScreenSize.width')" "2 $((W0+W1))"
