# Windows program as .msi, standalone .exe, one that fails, and removal
. "$(dirname "$SCENARIO")/windows-trial.inc"
poklepej $S/putty-64bit*.msi; screenshot wd-msi; secondField 250; sleep 0.8; main
over ".msi installs" cekejNa 150 test -s "$N/windows-putty@0.desktop"; sleep 2; screenshot wd-msi-done; input key_cap esc; sleep 0.6
echo "   in menu: $(sed -n 's/^Name=//p' "$N"/windows-putty@*.desktop | tr '\n' ',')"
zNabidky putty; over "can be started from menu" cekejNa 30 maOkno putty; sleep 2; screenshot wd-putty; input key_cap esc; over "closes and cleans up" cekejNa 20 bezServeru
poklepej $S/putty.exe; screenshot wd-prenosny; secondField 250; sleep 0.8; main
over "standalone .exe is added" cekejNa 60 test -s "$N/windows-putty-suite@0.desktop"; sleep 1.5; main; over "and opens" cekejNa 30 maOkno putty; sleep 1; input key_cap esc; sleep 5
poklepej $S/VeraCrypt*.exe; screenshot wd-unavailable; main; over "what failed silently shows the vendor wizard" cekejNa 40 maOkno veracrypt; sleep 2; screenshot wd-unavailable-is_running
input key_cap esc; sleep 12; screenshot wd-unavailable-end; over "nothing remains after failure" bash -c "! ls -d $W/veracrypt* $N/windows-veracrypt*"
over "closing the program is not a failure" bash -c "! pgrep -fa -- '[-]-unavailable' | grep -q '$XDG_DATA_HOME\|putty'"
