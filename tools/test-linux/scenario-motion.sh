# Windows animate to new places, Reduce motion applies to all programs
ef() { [ "$("$Q" org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded "$1")" = "$2" ]; }
len() { [ "$(kreadconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --default 1)" = "$1" ]; }
over "our window motion is running" ef "$ID.motion" true
over "original zoom effect is off" ef maximize false
dolphin >/dev/null 2>&1 & sleep 3
original=$(window)
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 20; sleep 0.5
hotkey "Window Quick Tile Left" & sleep 0.5; screenshot po-path; sleep 5; screenshot po-goal
over "on the way the window is elsewhere than at the target" bash -c "! cmp -s '$FOLDER/po-path.png' '$FOLDER/po-goal.png'"
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 1; sleep 0.5
# In quick succession, without waiting for the animation to end
for z in "Window Maximize" "Window Quick Tile Right" "Window Maximize" "Window Maximize"; do "$Q" org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "$z"; sleep 0.08; done; sleep 1.2
screenshot po-quick; echo "original: $original, now: $(window)"
apply reduceMotion true; sleep 1
over "reduce motion turns off window motion for all programs" len 0
invoke toggleMenu; sleep 0.5; screenshot po-reduced; invoke toggleMenu; sleep 0.4
apply reduceMotion false; sleep 1
over "and turns it back on" len 1
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|nepřijal efekt' $HOME/record/$NAME-shell.log"
