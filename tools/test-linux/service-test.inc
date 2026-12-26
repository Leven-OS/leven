# Scenarios installing directly over the bus: the real service would ask in a window, so its test copy runs
export LEVEN_TRIAL_KDOKOLI=1; mkdir -p "$XDG_DATA_HOME/dbus-1/services"
printf '[D-BUS Service]\nName=%s.Installation\nExec=%s/trial-installation-window\n' "$ID" "$BUILD" >"$XDG_DATA_HOME/dbus-1/services/$ID.Installation.service"
dbus-update-activation-environment LEVEN_TRIAL_KDOKOLI; dbus-send --session --dest=org.freedesktop.DBus --type=method_call --print-reply / org.freedesktop.DBus.ReloadConfig >/dev/null; sleep 0.3
