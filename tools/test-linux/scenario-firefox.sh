# Firefox from Flathub in the panel; needs network, not in the regular set
screenshot ob-panel
input click 94 1048; sleep 12; screenshot ob-firefox; echo "window: $(detect 'String(workspace.activeWindow.resourceClass)')"
over "Firefox opens" bash -c "[[ '$(detect 'String(workspace.activeWindow.resourceClass)')' == *irefox* ]]"
flatpak kill org.mozilla.firefox 2>/dev/null
