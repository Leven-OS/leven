# Basics of our apps: they start and have a window
for a in files player pdf photos editor calculator; do leven-$a >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 1.5; over "window $a" [ "$(detect "workspace.stackingOrder.some(w=>w.resourceClass==\"$ID.$a\")")" = true ]; done
screenshot a-base
