# Disk space: folder sizes, thumbnails and trash, all in own folders
RECORD=$HOME/record; export HOME="$XDG_DATA_HOME/home_place" XDG_CACHE_HOME="$XDG_DATA_HOME/home_place/.cache"; T="$XDG_DATA_HOME/Trash"
mkdir -p "$HOME/Dokumenty" "$HOME/Videa" "$HOME/Projekty" "$XDG_CACHE_HOME/thumbnails/large" "$XDG_CACHE_HOME/viewer"
printf 'XDG_DESKTOP_DIR="%s"\nXDG_DOCUMENTS_DIR="%s"\nXDG_VIDEOS_DIR="%s"\n' "$AREA" "$HOME/Dokumenty" "$HOME/Videa" > "$XDG_CONFIG_HOME/user-dirs.dirs"
filled() { head -c "$1" /dev/zero > "$2"; }
filled 30M "$HOME/Videa/film.mkv"; filled 5M "$HOME/Dokumenty/kniha.pdf"; filled 2M "$HOME/Projekty/x"; filled 3M "$XDG_CACHE_HOME/thumbnails/large/a.png"; filled 1M "$XDG_CACHE_HOME/viewer/data"
filled 8M "$HOME/prior.iso"; kioclient move "$HOME/prior.iso" trash:/ 2>/dev/null
over "test has its own trash" [ -e "$T/files/prior.iso" ]
leven-settings computer/"Co jde uklidit" >>"$RECORD/$NAME-settings.log" 2>&1 & sleep 4; read -r NX NY _ < <(window); screenshot uk-spot
n click 1070 235; sleep 1.5; screenshot uk-previews
over "deleting thumbnails leaves other caches alone" bash -c "[ ! -e '$XDG_CACHE_HOME/thumbnails/large/a.png' ] && [ -e '$XDG_CACHE_HOME/viewer/data' ]"
n click 1075 175; sleep 0.6; screenshot uk-query; input key_cap esc; sleep 0.8
over "trash is not emptied without confirmation" [ -e "$T/files/prior.iso" ]
n click 1075 175; sleep 0.6; input key_cap enter; sleep 2.5; screenshot uk-done
over "yes after confirmation" [ ! -e "$T/files/prior.iso" ]
over "other files stayed" bash -c "[ -e '$HOME/Videa/film.mkv' ] && [ -e '$HOME/Dokumenty/kniha.pdf' ] && [ -e '$HOME/Projekty/x' ]"
n click 500 352; sleep 3.5; screenshot uk-folder
over "folder opens in Files" bash -c "[ '$(detect 'String(workspace.activeWindow.caption)')' = 'Videa' ]"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|FINAL' $RECORD/$NAME-settings.log"
