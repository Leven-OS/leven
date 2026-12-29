# Brightness slider in quick settings and in Display settings
python3 "$(dirname "$SCENARIO")/../../platform/tests/standIns-backlight.py" >"$XDG_RUNTIME_DIR/backlight" 2>&1 & sleep 1
invoke toggleQuickSettings; sleep 1; screenshot br-quick
input stroke 1760 930 1640 930; sleep 0.8; screenshot br-quick-dimmed
over "slider in quick settings dims the display" grep -q "^SetBrightness" "$XDG_RUNTIME_DIR/backlight"
invoke toggleQuickSettings; sleep 0.5
leven-settings screen >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; screenshot br-settings
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-shell.log $HOME/record/$NAME-settings.log"
