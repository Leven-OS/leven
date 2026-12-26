# Terminal in our look, dark and light, the user's own choice wins
lightOnes() { [ "$(ffmpeg -nostdin -loglevel error -i "$FOLDER/$1.png" -vf "crop=1:1:$2:$3,format=gray" -f rawvideo - | od -An -tu1)" -gt 200 ]; }
P=$XDG_DATA_HOME/konsole/$ID; over "shell připraví barvy a profil" bash -c "[ -s $P.colorscheme ] && [ -s $P.profile ]"
cat >"$XDG_DATA_HOME/colors.sh" <<'U'
clear; for i in 0 1 2 3 4 5 6 7; do printf "\033[3${i}m tint $i \033[1mtučně\033[0m\n"; done; ls --color=always /usr | head -8; echo příliš žluťoučký kůň; exec sleep 60
U
konsole -e bash "$XDG_DATA_HOME/colors.sh" >"$HOME/record/$NAME-settings.log" 2>&1 & k=$!; sleep 4; screenshot te-dark
launch kate -n; sleep 3
apply dark false; sleep 3; screenshot te-change; over "open KDE app gets recolored" lightOnes te-change 1500 800
# Several times in a row, it used to work only sometimes
is_bad=0; for m in true false true false true false; do apply dark $m; sleep 1.2; screenshot te-step >/dev/null; if [ $m = false ]; then lightOnes te-step 1500 800 || is_bad=$((is_bad+1)); else lightOnes te-step 1500 800 && is_bad=$((is_bad+1)); fi; done; echo "   wrong: $is_bad of 6"
over "and every time, even in quick succession" [ $is_bad = 0 ]; kill $k; sleep 1
konsole -e bash "$XDG_DATA_HOME/colors.sh" >/dev/null 2>&1 & k=$!; sleep 3.5; screenshot te-light; kill $k
grep -h "" "$XDG_CONFIG_HOME/konsolerc" 2>/dev/null | head -12
