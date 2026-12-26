# Panel icon: title, window previews, context menu, Super+number
count() { detect "workspace.stackingOrder.filter(w=>w.normalWindow&&String(w.resourceClass).includes('$1')).length"; }
input relocate 149 1048; sleep 1.1; screenshot j-label
leven-files "$HOME" >/dev/null 2>&1 & sleep 2.5; leven-files /usr >/dev/null 2>&1 & sleep 2.5
over "two Files windows are running" [ "$(count files)" = 2 ]
input relocate 700 500; sleep 0.6; input relocate 85 1048; sleep 2.2; screenshot j-previews
input relocate 700 300; sleep 0.8; screenshot j-gone
a=$(detect 'workspace.activeWindow.caption'); input click 85 1048; sleep 3.5; screenshot j-click
input click 120 930; for i in $(seq 8); do sleep 0.5; b=$(detect 'workspace.activeWindow.caption'); [ "$a" != "$b" ] && break; done; echo "active: $a -> $b"
over "clicking a preview switches the window" [ "$a" != "$b" ]
# The preview must not disappear while the user looks at it
previews() { equals "$(detect 'workspace.stackingOrder.filter(w=>Math.round(w.frameGeometry.width)===1920&&Math.round(w.frameGeometry.height)===312).length')" "$1"; }
input relocate 700 300; sleep 0.8; input relocate 85 1048; sleep 1.2; input relocate 100 1010; input relocate 120 930; sleep 1
over "previews under the mouse stay" previews 1
input relocate 206 866; sleep 1; over "even when it rests on the close button" previews 1
input relocate 700 300; sleep 0.8; over "and disappear after moving away" previews 0
input click 85 1048; sleep 1.5; input click 85 1048; sleep 0.7; screenshot j-closed
input relocate 700 300; sleep 0.8; input relocate 85 1048; sleep 1.2; input click 203 1048; for _ in $(seq 1 40); do here -x leven-player >/dev/null && break; sleep 0.2; done; sleep 2
over "with previews shown another icon can be clicked" here -x leven-player
closeHere -x leven-player; sleep 1; input relocate 700 300; sleep 0.8
# A constantly changing window: the preview must not rebuild under the pointer
cat >"$XDG_RUNTIME_DIR/changes.js" <<'J'
const t = new QTimer(); t.interval = 25; t.singleShot = false
t.timeout.connect(() => { for (const w of workspace.stackingOrder) if (w.normalWindow && w.caption === "usr") w.keepBelow = !w.keepBelow })
t.start()
J
"$Q" org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$XDG_RUNTIME_DIR/changes.js" changes; "$Q" org.kde.KWin /Scripting org.kde.kwin.Scripting.start
a=$(detect 'workspace.activeWindow.caption'); input click 85 1048; sleep 1.5; input click $([ "$a" = usr ] && echo 120 || echo 340) 930; sleep 1
over "a click counts even while the window is changing" [ "$a" != "$(detect 'workspace.activeWindow.caption')" ]
"$Q" org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript changes; input relocate 700 300; sleep 0.8
input click 85 1048; sleep 2.5; screenshot j-cross0; input click 206 866; for i in $(seq 8); do sleep 0.5; [ "$(count files)" = 1 ] && break; done; screenshot j-cross
over "the close button in a preview closes the window" [ "$(count files)" = 1 ]
input relocate 700 300; sleep 0.8
input toRight 85 1048; sleep 0.8; screenshot j-menu
input key_cap esc; sleep 0.4
input toRight 900 1048; sleep 0.8; screenshot j-blankMessage; input key_cap esc; sleep 0.4
input key_cap super2; sleep 2.5
over "Super+2 launches the second icon" here -x leven-photos
# The Czech keyboard has "ě" on the 2 key
closeHere -x leven-photos; kwriteconfig6 --file kxkbrc --group Layout --key Use --notify true; kwriteconfig6 --file kxkbrc --group Layout --key LayoutList --notify cz; sleep 1
dbus-send --session --type=signal /Layouts org.kde.keyboard.reloadConfig; sleep 1.5
input key_cap super2; sleep 2.5
over "Super+2 with the Czech keyboard" here -x leven-photos
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign' $HOME/record/$NAME-shell.log"
