# System update settings over a fake folder, the real system is untouched
K=$(mktemp -d -p ~/.cache/zkousky); S=$K/var/lib/leven-updates; L=$K/usr/lib/leven-updates; mkdir -p "$S" "$L" "$K/etc/$ID"
cat >"$L/leven-updates-approve" <<P
#!/bin/sh
sleep 0.4
case \$1 in yes) echo ready >$S/n;; ne) echo downloaded >$S/n;; automatically) touch $K/etc/$ID/forUpdate-automatically; exit;; notAutomatic) rm $K/etc/$ID/forUpdate-automatically; exit;; esac
mv $S/n $S/status
P
printf '#!/bin/sh\nexit 0\n' >"$L/leven-updates-check"; chmod +x "$L"/*
setStatus() { echo "$1" >"$S/n"; mv "$S/n" "$S/status"; sleep 0.8; }
export LEVEN_UPDATES_ROOT=$K; date +%s >"$S/checksum"; printf 'kwin 1 2\nmesa 1 2\n' >"$S/list"; echo nothing >"$S/status"
openSettings; leven-settings updates; sleep 1.5; screenshot as-nothing
setStatus downloaded; screenshot as-downloaded
n click "${APPROVE_X:-1038}" "${APPROVE_Y:-298}"; sleep 1.2; over "the approval is saved" equals "$(cat "$S/status")" ready; screenshot as-ready
n click "${APPROVE_X2:-935}" "${APPROVE_Y:-298}"; sleep 1.2; over "and can be cancelled" equals "$(cat "$S/status")" downloaded
n click 1117 "${APPROVE_Y2:-358}"; sleep 1.2; over "automatic mode can be turned on" test -e "$K/etc/$ID/forUpdate-automatically"
echo 4 >"$S/failure"; setStatus "error spot"; screenshot as-error
# The panel reports the rollback after login once, then stays quiet
closeHere -x leven-settings; again; sleep 10; screenshot as-notification
over "the rollback is reported" grep -q '^failure=' <(cat "$XDG_CONFIG_HOME"/*/*.conf "$XDG_CONFIG_HOME"/*.conf 2>/dev/null)
sleep 7; again; sleep 10; screenshot as-quiet
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop' $HOME/record/$NAME-settings.log"
rm -rf "$K"
