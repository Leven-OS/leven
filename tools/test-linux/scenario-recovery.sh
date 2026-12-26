# Session restore: clean start by default; save and start are called directly
K=$XDG_CONFIG_HOME/ksmserverrc; L=/usr/lib/x86_64-linux-gnu/libexec
mode() { kreadconfig6 --file ksmserverrc --group General --key loginMode; }
which kreadconfig6 >/dev/null || echo "MISSING kreadconfig6"
over "the default is to start fresh" [ "$(mode)" = emptySession ]
leven-settings app >"$HOME/record/$NAME-settings.log" 2>&1 & p=$!; sleep 3; read -r NX NY NW NH < <(window); echo "window $NX $NY $NW $NH"
input wheelTurn $((NX+700)) $((NY+400)) 20; sleep 0.8; screenshot ob-settings
kill $p; sleep 0.5
launch leven-calculator; launch leven-files "$HOME"; sleep 3; window
$L/plasma-fallback-session-save; echo "saved: $?"; find "$XDG_CONFIG_HOME" "$XDG_STATE_HOME" "$XDG_DATA_HOME" -name "plasmasessionrestore*" -exec cat {} +
