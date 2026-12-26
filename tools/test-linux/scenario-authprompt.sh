# Admin password request against a fake verifier, real polkit untouched
V=$(mktemp); request() { : > "$V"; "$BUILD/authprompt-trial" "$@" >>"$V" 2>>"$HOME/record/$NAME-settings.log" & sleep 2.5; }
is_running() { pgrep -f [a]uthprompt-trial; }
leven-editor >/dev/null 2>&1 & sleep 3; pred=$(detect 'workspace.activeWindow.caption')
request; screenshot o-idleTime
input click 200 300; sleep 0.6; over "click outside closes nothing" is_running
input writeOut spatne; input key_cap enter; sleep 0.5; screenshot o-verifying
sleep 1.8; screenshot o-is_bad
over "a wrong password asks again" is_running
input writeOut spravne; input key_cap enter; sleep 2.2
over "after the right password the window disappears" bash -c "! pgrep -f [a]uthprompt-trial"
over "the authenticator got two attempts and the permission" equals "$(tr '\n' ' ' < "$V")" "entered jana entered jana allowed "
over "the password did not fall through to the window below" equals "$(detect 'workspace.activeWindow.caption')" "$pred"
request 2; screenshot o-two
input key_cap esc; sleep 1
over "Esc denies the request" equals "$(cat "$V")" "cancelled"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|is not|Unable to assign|Cannot' $HOME/record/$NAME-settings.log"
