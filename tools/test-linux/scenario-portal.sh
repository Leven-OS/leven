# What Flathub apps learn from us: window buttons, dark theme and its change at runtime
cti() { timeout 9 "$Q" --literal org.freedesktop.portal.Desktop /org/freedesktop/portal/desktop org.freedesktop.portal.Settings.ReadOne "$1" "$2" 2>&1 | head -1; }
over "window buttons" bash -c "[[ '$(cti org.gnome.desktop.wm.preferences button-layout)' == *:minimize,maximize,close* ]]"
a=$(cti org.freedesktop.appearance color-scheme); echo "theme: $a, color: $(cti org.freedesktop.appearance accent-color)"
over "dark appearance" bash -c "[[ '$a' == *': 1]'* ]]"
apply dark false; sleep 1.5; b=$(cti org.freedesktop.appearance color-scheme); echo "after change: $b"
over "light right after switching" bash -c "[[ '$b' == *': 2]'* ]]"
over "contrast is off" bash -c "[[ '$(cti org.freedesktop.appearance contrast)' == *': 0]'* ]]"
apply contrast true; sleep 1.5
over "high contrast is reported to apps" bash -c "[[ '$(cti org.freedesktop.appearance contrast)' == *': 1]'* ]]"
over "the rest still from KDE" bash -c "'$Q' org.freedesktop.portal.Desktop /org/freedesktop/portal/desktop | grep -q portal.FileChooser"
