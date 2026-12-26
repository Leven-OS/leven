# Emoji and symbols: Czech search, insert into a foreign app, clipboard kept, recents
S=$(mktemp -d)/text.txt; : >"$S"; launch kate "$S"; sleep 4; read -r X Y W V < <(window); input click $((X+W/2)) $((Y+V/2)); sleep 0.5
printf original | wl-copy 2>/dev/null
input writeOut ahoj; invoke toggleGlyphs; sleep 1.2; screenshot iconGlyph-opened; over "opens" equals "$(invoke opened)" chars
input writeOut srdce; sleep 0.8; screenshot iconGlyph-searching; input key_cap enter; sleep 1; over "closes after selection" equals "$(invoke opened)" ""
invoke toggleGlyphs; sleep 1; input writeOut paragraf; sleep 0.6; input key_cap enter; sleep 1; input writeOut x; sleep 0.3
invoke toggleGlyphs; sleep 1; screenshot iconGlyph-lastTime; input key_cap enter; sleep 1; screenshot iconGlyph-pasted
input key_cap ctrls; sleep 1.2; echo "   text: $(cat "$S")"
over "characters are in the foreign app where the user was typing" python3 -c 'import sys; t=open(sys.argv[1],encoding="utf8").read().strip(); sys.exit(not (t.startswith("ahoj") and t.endswith("§x§") and len(t)>7 and max(map(ord,t))>0x2000))' "$S"
command -v wl-paste >/dev/null && over "clipboard stayed" equals "$(wl-paste -n)" original
over "recently used are saved" grep -q § "$XDG_STATE_HOME/$ID/chars.json"
invoke toggleGlyphs; sleep 0.8; input key_cap esc; sleep 0.8; over "Esc closes and inserts nothing" equals "$(invoke opened)" ""
over "no errors in log" bash -c "! grep -qE 'GlyphSelection.*(TypeError|ReferenceError|Unable|Cannot|loop)' $HOME/record/$NAME-shell.log"; grep GlyphSelection "$HOME/record/$NAME-shell.log" | head -5
