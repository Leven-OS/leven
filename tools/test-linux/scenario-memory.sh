# Memory of the whole session, without GPU; limits in docs/specification/06-quality.md
everything() { local p; for p in $(grep -lz "^XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR$" /proc/[0-9]*/environ 2>/dev/null | tr '\0' '\n' | cut -d/ -f3); do awk -v n="$(cat /proc/$p/comm 2>/dev/null)" '/^Pss:/{printf "%d %s\n",$2/1024,n}' /proc/$p/smaps_rollup 2>/dev/null; done | awk '{a[$2]+=$1}END{for(k in a)print a[k],k}' | sort -rn; }
# The window manager hides its PSS from a normal user, private and shared are shown
windows() { local p=$PPID; while [ "$p" -gt 1 ] && [ "$(cat /proc/$p/comm)" != kwin_wayland ]; do p=$(awk '/^PPid/{print $2}' /proc/$p/status); done; awk '/^Rss(Anon|Shmem)/{s+=$2}END{print int(s/1024)}' /proc/$p/status; }
how_many() { awk -v n="$1" '$2 ~ n{s+=$1}END{print s+0}' <<<"$2"; }
maxKept() { over "$1: $2 MB, limit $3" [ "$2" -gt 0 -a "$2" -le "$3" ]; }
sleep 10; k=$(everything); o=$(windows)
beside=$(($(pgrep -xc leven-shell) - $(here -x leven-shell | wc -l)))
[ "$beside" -le 0 ] || echo "WARNING $beside other tests are running alongside, real usage is higher"
maxKept "shell after login" "$(how_many leven-shell "$k")" 230
maxKept "window manager" "$o" 300
maxKept "whole session after login" $(($(how_many . "$k") + o)) 470
for a in files editor settings calculator; do "$BUILD/leven-$a" >/dev/null 2>&1 & done; sleep 8; k=$(everything)
for a in files editor settings calculator; do maxKept "$a" "$(how_many "leven-${a:0:9}" "$k")" 115; done
echo "$k" | head -12
# Store over the real Flathub list, if the test Linux has it
LIST=~/.local/share/flatpak/appstream/flathub/x86_64/active
if [ -d "$LIST" ]; then
    LEVEN_TRIAL_LIST=$LIST "$BUILD/leven-store" >/dev/null 2>&1 & sleep 12; k=$(everything); screenshot pa-store
    maxKept "store after opening" "$(how_many '^leven-store' "$k")" 180
    echo "$k" | grep -i "store\|bazaar\|flatpak"
fi
