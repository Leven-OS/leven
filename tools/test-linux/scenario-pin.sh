# PIN sign-in on the three places that ask and in Settings; greetd, the verifier and our helper are made up
T=$(mktemp -d); V=$T/listing; root=$(dirname "$SCENARIO")/../..
export GREETD_SOCK=$T/s LEVEN_TRIAL=1 LEVEN_ACCOUNTS=$T/accounts LEVEN_PICTURES=$T/o LEVEN_GREETER=$T/p.json PIN_USER=jana
printf '%s\n' 'jana:x:1000:1000:Jana,,,:/home/jana:/bin/bash' > "$T/accounts"; mkdir "$T/o"; echo '{"design":"centered"}' > "$T/p.json"
python3 "$root/greeter/tests/greetd_fake.py" "$T/s" >> "$V" 2>&1 & replacement=$!; sleep 0.5
"$BUILD/leven-greeter" >>"$T/errors" 2>&1 & p=$!; sleep 2.5; screenshot pin-greeter
input writeOut 111111; input key_cap enter; sleep 1.6; screenshot pin-greeter-wrong
over "a wrong PIN is refused" grep -q ^is_bad_pin "$V"
input writeOut 123456; input key_cap enter; sleep 2.2
over "the right PIN signs in" grep -q ^pin "$V"
kill $p 2>/dev/null; kill $replacement
over "no errors in greeter" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign|Cannot|loop' $T/errors"
V=$T/verifier; "$BUILD/authprompt-trial" 1 pin >"$V" 2>>"$HOME/record/$NAME-settings.log" & sleep 2.5; screenshot pin-admin
input writeOut 123456; input key_cap enter; sleep 2.5
over "the PIN allows the change" bash -c "grep -q ^allowed $V"
# Settings, with the helper reporting a chosen state
export LEVEN_HELLO_ROOT=$T; mkdir -p "$T/usr/libexec/leven-hello"
printf '%s\n' '#!/bin/sh' "[ \"\$1\" = status ] && cat $T/state || echo \"\$*\" >> $T/asked" > "$T/usr/libexec/leven-hello/apply"; chmod +x "$T/usr/libexec/leven-hello/apply"
printf '%s\n' tpm=yes running=no greeter=yes signin=no unlock=no admin=no me=no > "$T/state"
leven-settings account >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY _ < <(window); screenshot pin-settings-off
closeHere -f "leven-settings account"; sleep 0.8
printf '%s\n' tpm=yes running=no greeter=yes signin=no unlock=yes admin=no me=yes > "$T/state"
leven-settings account >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; screenshot pin-settings-on
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not a|Unable to assign' $HOME/record/$NAME-settings.log"
