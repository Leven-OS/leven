# Browsing an archive in Files without extracting, in a temporary folder
D=$(mktemp -d /tmp/archive-inside-XXXXXX); A="$D/Dokumenty"; mkdir -p "$A" "$D/z/Fotky/Léto"
echo more > "$D/z/Fotky/Léto/moře.txt"; echo hory > "$D/z/Fotky/hory.txt"; echo smlouva > "$D/z/smlouva.txt"
python3 -c 'import shutil,sys; shutil.make_archive(sys.argv[1],"zip",sys.argv[2])' "$A/od Jany" "$D/z"
XDG_CACHE_HOME="$D/cache" "$BUILD/leven-files" "$A" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 2.5; read -r X Y W V < <(window)
s() { input "$1" $((X+$2)) $((Y+$3)); sleep 0.6; }
r() { echo $((161+42*$1)); }
s doubleClick 340 "$(r 0)"; screenshot au-inside
over "double-click only shows the archive" equals "$(ls -A "$A")" "od Jany.zip"
s toRight 340 "$(r 0)"; screenshot au-menu; s click 400 $(($(r 0)+132)); sleep 1; screenshot au-takenOut
over "the selected folder is extracted next to the archive" equals "$(cat "$A/Fotky/Léto/moře.txt")" more
over "nothing else was extracted" equals "$(ls -A "$A" | wc -l)" 2
s doubleClick 340 "$(r 1)"; s click 340 "$(r 1)"; s toRight 340 "$(r 1)"; s click 400 $(($(r 1)+105))
"$BUILD/input" click $((X+26)) $((Y+72)); sleep 0.8; screenshot au-back
s doubleClick 340 "$(r 0)"; s doubleClick 340 "$(r 0)"; s toRight 500 240; s click 560 300; sleep 1; screenshot au-pasted
over "a copied file is extracted where it is pasted" equals "$(cat "$A/Fotky/Léto/smlouva.txt")" smlouva
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|is not a function|Cannot assign' $HOME/record/$NAME-settings.log"
# Locked archive: list visible, password asked only once on opening a file
B="$D/Zamčené"; mkdir "$B"
python3 - "$B/secret.zip" heslo <<'P'
import sys,ctypes as c
l=c.CDLL('libarchive.so.13'); p=c.c_void_p
for f in ('archive_write_new','archive_entry_new'): getattr(l,f).restype=p
a=p(l.archive_write_new()); l.archive_write_set_format_zip(a)
assert l.archive_write_set_options(a,b'zip:encryption=aes256')==0
l.archive_write_set_passphrase(a,sys.argv[2].encode()); assert l.archive_write_open_filename(a,sys.argv[1].encode())==0
for n in (b'unit.txt',b'one.txt'):
    e=p(l.archive_entry_new()); l.archive_entry_set_pathname(e,n); l.archive_entry_set_filetype(e,0o100000); l.archive_entry_set_perm(e,0o644); l.archive_entry_set_size(e,c.c_int64(6))
    l.archive_write_header(a,e); l.archive_write_data(a,b'secret',c.c_size_t(6))
assert l.archive_write_close(a)==0
P
XDG_CACHE_HOME="$D/cache" "$BUILD/leven-files" "$B/secret.zip" >>"$HOME/record/$NAME-settings.log" 2>&1 & waitWindow secret.zip; sleep 0.5; read -r X Y W V < <(window)
s toRight 340 "$(r 0)"; s click 400 $(($(r 0)+60)); screenshot au-heslo
input writeOut jine; input key_cap enter; sleep 1
over "a wrong password extracts nothing" equals "$(ls -A "$B")" secret.zip
input writeOut heslo; input key_cap enter; sleep 1.2
over "the right password extracts only the selected file" equals "$(ls -A "$B" | tr '\n' ' ')" "one.txt secret.zip "
s doubleClick 340 "$(r 1)"; s click $((W-450)) 72; sleep 1; screenshot au-everything
over "Extract all no longer asks for the password" equals "$(cat "$B/secret/unit.txt")" secret
XDG_CACHE_HOME="$D/cache" "$BUILD/leven-files" "$A/od Jany.zip" >>"$HOME/record/$NAME-settings.log" 2>&1 & waitWindow "od Jany"; sleep 0.5; read -r X Y W V < <(window)
s click $((W-120)) 72; input writeOut more; sleep 0.8; screenshot au-searching; input key_cap esc; sleep 0.6; screenshot au-directly
s doubleClick 340 "$(r 1)"; sleep 2; screenshot au-file
over "the file opens as a read-only copy" bash -c 'f=$(find "$1" -name smlouva.txt); [ "$(cat "$f")" = smlouva ] && [ "$(stat -c %a "$f")" = 400 ]' _ "$D/cache"
