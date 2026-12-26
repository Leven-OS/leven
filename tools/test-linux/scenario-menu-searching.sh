# Menu finds and opens apps, settings and files; uses its own home
export HOME="$XDG_DATA_HOME/home_place"; mkdir -p "$HOME/Dokumenty/Byt" "$HOME/record"
echo "mléko" > "$HOME/Dokumenty/Byt/Nákup na víkend.txt"; echo x > "$HOME/Dokumenty/Byt/Nájemní smlouva.odt"
again
over "Settings lists what can be found in it" sh -c 'leven-settings --textLookup | python3 -c "import json,sys; d=json.load(sys.stdin); sys.exit(len(d) < 40 or not all(x[\"kde\"] for x in d))"'
input key_cap meta; sleep 1; input writeOut nakup; sleep 1; screenshot h-file
input key_cap enter; sleep 3
over "Enter opens the found file" sh -c "pgrep -af 'N[á]kup na víkend'"
over "the menu closes after opening" menu false
screenshot h-opened
input key_cap meta; sleep 1; input writeOut hlasit; sleep 1; screenshot h-option
input key_cap enter; sleep 3.5; screenshot h-settings
over "Enter opens that option directly, not just Settings" here -f "leven-settings sound/"
input key_cap meta; sleep 1; input writeOut pasmo; sleep 1; input key_cap enter; sleep 2; screenshot h-timezone
input key_cap meta; sleep 1; input writeOut so; sleep 1; screenshot h-everything
input key_cap esc; sleep 0.3; input key_cap esc; sleep 0.5
input key_cap meta; sleep 1; input writeOut qxqxqx; sleep 1; screenshot h-nothing
input key_cap esc; sleep 0.3; over "Escape first clears the query" menu true
# A KDE program we replace is not listed but is found by name
input key_cap esc; sleep 0.5; input key_cap meta; sleep 1; input writeOut dolphin; sleep 1; screenshot h-lookalike
input key_cap enter; sleep 3; over "a hidden program can be found by name" here -x dolphin
input key_cap esc; sleep 0.3; input key_cap esc; sleep 0.5
echo "Výpovědní lhůta kaučukovníku je tři měsíce" > "$HOME/Dokumenty/Byt/Poznámky.txt"
/usr/lib/x86_64-linux-gnu/libexec/kf6/baloo_file >/dev/null 2>&1 & baloo=$!
for _ in $(seq 40); do [ -n "$(baloosearch6 kaucukovnik 2>/dev/null | grep Pozn)" ] && break; sleep 0.5; done
input key_cap meta; sleep 1; input writeOut kaucuk; sleep 1; screenshot h-contents
input key_cap enter; sleep 3; over "finds a document by what is in it" equals "$(detect 'String(workspace.activeWindow.caption).includes("Poznámky.txt")')" true
input key_cap meta; sleep 1; input writeOut '12*12'; sleep 0.8; screenshot h-count
input key_cap enter; sleep 0.8; over "calculates an expression and copies it" equals "$(wl-paste -n 2>/dev/null)" 144
input key_cap meta; sleep 1; input writeOut '5 mil na km'; sleep 0.8; screenshot h-conversion
input key_cap enter; sleep 0.8; over "a conversion too" equals "$(wl-paste -n 2>/dev/null)" 8,04672
kill $baloo
