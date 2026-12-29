# English screenshots for the READMEs: bash shell.sh readme-shots.sh <folder> (not a test)
export LANG=en_US.UTF-8 LANGUAGE=en TZ=Europe/London
# The Flathub list of the person running it, for the Store
export LEVEN_TRIAL_LIST=$HOME/.local/share/flatpak/appstream/flathub/x86_64/active LEVEN_TRIAL_ORIGIN_SOURCE=/missing
# A made-up home, so no real file or name gets into a picture
export HOME=$XDG_DATA_HOME/alex; mkdir -p "$HOME"/{Desktop,Documents,Downloads,Music,Pictures,Videos}
printf 'XDG_DESKTOP_DIR="$HOME/Desktop"\nXDG_DOCUMENTS_DIR="$HOME/Documents"\nXDG_DOWNLOAD_DIR="$HOME/Downloads"\nXDG_MUSIC_DIR="$HOME/Music"\nXDG_PICTURES_DIR="$HOME/Pictures"\nXDG_VIDEOS_DIR="$HOME/Videos"\n' >"$XDG_CONFIG_HOME/user-dirs.dirs"
design=$(dirname "$(readlink -f "$(dirname "$SCENARIO")/../../design/CMakeLists.txt")")
i=0; for f in "$design"/wallpapers/*.jpg; do i=$((i+1)); convert "$f" -resize 1600x "$HOME/Pictures/Landscape $i.jpg"; done
printf 'Shopping list\n\n- bread\n- coffee\n- apples\n\nCall the plumber on Friday.\n' >"$HOME/Documents/Notes.txt"
printf 'Weekend trip\n\nSaturday: the old town and the castle.\nSunday: a walk along the river.\n' >"$HOME/Documents/Trip plan.txt"
convert -size 1240x1754 xc:white -fill '#222222' -pointsize 64 -annotate +140+220 'Leven OS' -pointsize 34 -annotate +140+340 'A calm, understandable desktop system.' -annotate +140+420 'This page is a sample document.' "$HOME/Documents/Welcome.pdf"
ffmpeg -v error -f lavfi -i "sine=frequency=330:duration=90" -metadata title="Morning walk" -metadata artist="Sample artist" "$HOME/Music/Morning walk.mp3"
dbus-update-activation-environment LANG LANGUAGE TZ LEVEN_TRIAL_LIST LEVEN_TRIAL_ORIGIN_SOURCE
again; sleep 1
screenshot desktop
invoke toggleMenu; sleep 1.5; screenshot menu; invoke toggleMenu; sleep 0.8
# shot name program [argument]: the picture of the program's window alone
shot() { local name=$1; shift; "$@" >>"$XDG_STATE_HOME/shots.log" 2>&1 & local k=$!; sleep 4; read -r X Y W H < <(window)
  screenshot "full-$name"; convert "$FOLDER/full-$name.png" -crop "${W}x${H}+${X}+${Y}" +repage "$FOLDER/$name.png"; rm -f "$FOLDER/full-$name.png"; kill $k; wait $k 2>/dev/null; sleep 0.8; }
shot calculator leven-calculator
# The drives of the build computer stay hidden
shot files bwrap --dev-bind / / --tmpfs /mnt leven-files "$HOME"
shot editor leven-editor "$HOME/Documents/Notes.txt"
shot photos leven-photos "$HOME/Pictures/Landscape 1.jpg"
shot pdf leven-pdf "$HOME/Documents/Welcome.pdf"
shot player leven-player "$HOME/Music/Morning walk.mp3"
shot clock leven-clock
shot calendar leven-calendar
shot tasks leven-tasks
shot settings leven-settings
shot store leven-store
shot screenshot leven-screenshot
