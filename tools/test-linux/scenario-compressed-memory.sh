# Compressed memory switched from Task Manager and Settings; a made-up system and helper
export LEVEN_TRIAL_ROOT="$XDG_DATA_HOME/root" PATH="$XDG_DATA_HOME/bin:$PATH"
mkdir -p "$LEVEN_TRIAL_ROOT/usr/lib/systemd/system-generators" "$LEVEN_TRIAL_ROOT/etc/systemd/zram-generator.conf.d" "$XDG_DATA_HOME/bin"
touch "$LEVEN_TRIAL_ROOT/usr/lib/systemd/system-generators/zram-generator"
cat >"$XDG_DATA_HOME/bin/pkexec" <<'P'
#!/bin/sh
echo "$@" >>"$LEVEN_TRIAL_ROOT/asked"
f="$LEVEN_TRIAL_ROOT/etc/systemd/zram-generator.conf.d/99-leven-off.conf"
[ -e "$LEVEN_TRIAL_ROOT/full" ] && exit 3
[ "$2" = off ] && touch "$f" || rm -f "$f"
P
chmod +x "$XDG_DATA_HOME/bin/pkexec"
off="$LEVEN_TRIAL_ROOT/etc/systemd/zram-generator.conf.d/99-leven-off.conf"
leven-settings computer >"$HOME/record/$NAME-settings.log" 2>&1 & sleep 4; read -r X Y W V < <(window)
echo "window: $X $Y $W $V"; screenshot cm-settings
input click $((X+1117)) $((Y+370)); sleep 2
over "Settings turns it off through the helper" grep -q "leven-memory-administrator off" "$LEVEN_TRIAL_ROOT/asked"
over "it is off" [ -e "$off" ]
input click $((X+1117)) $((Y+370)); sleep 2
over "and on again" [ ! -e "$off" ]
touch "$LEVEN_TRIAL_ROOT/full"; input click $((X+1117)) $((Y+370)); sleep 2; screenshot cm-full
over "a full memory keeps it on" [ ! -e "$off" ]
rm "$LEVEN_TRIAL_ROOT/full"; closeHere -x leven-settings; sleep 1
leven-tasks >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 4; read -r X Y W V < <(window); echo "window: $X $Y $W $V"; screenshot cm-tasks
input click $((X+75)) $((Y+111)); sleep 2; screenshot cm-performance
input click $((X+522)) $((Y+131)); sleep 2; screenshot cm-memory
input click $((X+985)) $((Y+577)); sleep 2; screenshot cm-memory-off
over "Task Manager turns it off too" [ -e "$off" ]
input click $((X+985)) $((Y+577)); sleep 2
over "and Task Manager turns it on" [ ! -e "$off" ]
