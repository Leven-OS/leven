# Archives in Files: pack, extract, double-click, locked and damaged
D=$(mktemp -d /tmp/archives-XXXXXX); A="$D/Dokumenty"; mkdir -p "$A/Účtenky"; echo ahoj > "$A/Účtenky/žluťoučký kůň.txt"; echo b > "$A/Účtenky/b.txt"
"$BUILD/leven-files" "$A" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 2.5; read -r X Y _ < <(window)
s() { input "$1" $((X+$2)) $((Y+$3)); sleep 0.6; }
r() { echo $((150+40*$1)); }
s toRight 340 "$(r 0)"; screenshot ar-menu
s click 400 $(($(r 0)+249)); sleep 1; screenshot ar-packed
over "compress creates a ZIP next to the folder" [ -s "$A/Účtenky.zip" ]
over "Windows can read the names in it too" python3 -c 'import sys,zipfile; z=zipfile.ZipFile(sys.argv[1]); assert z.testzip() is None and "Účtenky/žluťoučký kůň.txt" in z.namelist()' "$A/Účtenky.zip"
s toRight 340 "$(r 1)"; screenshot ar-rozbalit; s click 400 $(($(r 1)+60)); sleep 1; screenshot ar-expanded
over "extract does not overwrite the original folder" equals "$(cat "$A/Účtenky (2)/žluťoučký kůň.txt")" ahoj
rm -rf "$A"/*; echo "tohle není ZIP" > "$A/a vadný.zip"
lock() { python3 - "$1" "$2" <<'P'
import sys,ctypes as c
l=c.CDLL('libarchive.so.13'); p=c.c_void_p
for f in ('archive_write_new','archive_entry_new'): getattr(l,f).restype=p
a=p(l.archive_write_new()); l.archive_write_set_format_zip(a)
assert l.archive_write_set_options(a,b'zip:encryption=aes256')==0
l.archive_write_set_passphrase(a,sys.argv[2].encode()); assert l.archive_write_open_filename(a,sys.argv[1].encode())==0
e=p(l.archive_entry_new()); l.archive_entry_set_pathname(e,b'secret.txt'); l.archive_entry_set_filetype(e,0o100000); l.archive_entry_set_perm(e,0o644); l.archive_entry_set_size(e,c.c_int64(6))
l.archive_write_header(a,e); l.archive_write_data(a,b'secret',c.c_size_t(6)); assert l.archive_write_close(a)==0
P
}
lock "$A/b zamčený.zip" heslo
sleep 1; s toRight 340 "$(r 0)"; s click 400 $(($(r 0)+60)); sleep 0.6; screenshot ar-broken
s toRight 340 "$(r 1)"; s click 400 $(($(r 1)+60)); sleep 0.6; screenshot ar-locked
input writeOut jine; input key_cap enter; sleep 1; screenshot ar-is_bad
over "nothing is left after a wrong password" equals "$(ls -A "$A" | wc -l)" 2
input writeOut heslo; input key_cap enter; sleep 1; screenshot ar-unlocked
over "the right password extracts the archive" equals "$(cat "$A/secret.txt")" secret
s toRight 340 "$(r 1)"; s click 400 $(($(r 1)+60)); input key_cap esc; sleep 0.6
over "Esc stops asking and extracts nothing" equals "$(ls -A "$A" | wc -l)" 3
rm -f "$A"/*; head -c 700000000 /dev/urandom > "$A/film.bin"; sleep 1
s toRight 340 "$(r 0)"; s click 400 $(($(r 0)+213)); sleep 0.5; screenshot ar-progress
rm -rf "$D"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign' $HOME/record/$NAME-settings.log"
