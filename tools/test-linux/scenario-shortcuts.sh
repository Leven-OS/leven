# Stage E: own keyboard shortcut viewer and editor (replaces kcm_keys)
leven-settings language/shortcuts >"$HOME/record/$NAME-view.log" 2>&1 & SPID=$!; sleep 3.5; read -r NX NY W H < <(window); screenshot se-view
kill $SPID 2>/dev/null || true; sleep 0.5
leven-settings language/editShortcuts >"$HOME/record/$NAME-edit.log" 2>&1 & SPID=$!; sleep 3.5; read -r NX NY W H < <(window); screenshot se-edit
kill $SPID 2>/dev/null || true; sleep 0.5
over "no errors in view log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-view.log"
over "no errors in edit log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-edit.log"
