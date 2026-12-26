# Player: video, music, folder queue, subtitles, fullscreen, resume, MPRIS, damaged file
M=$(mktemp -d); mkdir "$M/filmy" "$M/music"
F="ffmpeg -nostdin -loglevel error -y"
printf '1\n00:00:00,000 --> 00:03:20,000\nPříliš žluťoučký kůň\n' > "$M/cs.srt"; sed 's/Příliš.*/The quick brown fox/' "$M/cs.srt" > "$M/en.srt"
# The second film is a copy, generating a longer one would slow the test
$F -f lavfi -i testsrc2=s=640x360:r=12:d=200 -f lavfi -i sine=440:d=200 -f lavfi -i sine=880:d=200 -i "$M/cs.srt" -i "$M/en.srt" -map 0 -map 1 -map 2 -map 3 -map 4 \
    -c:v libx264 -preset ultrafast -c:a aac -b:a 64k -c:s srt -metadata:s:a:0 language=cze -metadata:s:a:1 language=eng -metadata:s:a:1 title=Komentář -metadata:s:s:0 language=cze -metadata:s:s:1 language=eng "$M/filmy/Film 2.mkv"
cp "$M/filmy/Film 2.mkv" "$M/filmy/Film 10.mkv"; head -c 200000 /dev/urandom > "$M/filmy/Film 3.mp4"
$F -f lavfi -i "gradients=s=600x600:c0=0x7a3b1e:c1=0xe8b04a:x0=0:y0=0:x1=600:y1=600:d=1" -frames:v 1 "$M/wrapper.png"
$F -f lavfi -i sine=330:d=60 -i "$M/wrapper.png" -map 0 -map 1 -c:a libmp3lame -c:v mjpeg -disposition:v attached_pic -id3v2_version 3 -metadata title="Ranní vlak" -metadata artist="Zkušební kapela" -metadata album="Koleje" "$M/music/01 vlak.mp3"

mpris() { "$Q" org.mpris.MediaPlayer2.leven_player /org/mpris/MediaPlayer2 "$@" 2>&1; }
playerCommand() { mpris org.mpris.MediaPlayer2.Player."$@"; }
status() { equals "$(playerCommand PlaybackStatus)" "$1"; }
detail() { playerCommand Metadata | sed -n "s/^$1: //p"; }
# Position in tenths of a second and whether it is between two values
kde() { echo $(($(playerCommand Position) / 100000)); }
between() { [ "$1" -ge "$2" ] && [ "$1" -le "$3" ] || { echo "   is: $1, should be $2 to $3"; false; }; }
open_up() { leven-player "$@" >>"$HOME/record/$NAME-settings.log" 2>&1 & playerCommand=$!; sleep 2.2; read -r X Y S V < <(window); }
# Click measured from the window's bottom right corner, where the controls are
o() { input click $((X+S-$1)) $((Y+V-$2)); sleep 0.5; }
# allSame a b w h x y: the screenshots do not differ in the crop
allSame() { local v="crop=$3:$4:$5:$6"; cmp -s <(ffmpeg -nostdin -loglevel error -i "$FOLDER/$1.png" -vf "$v" -f rawvideo -) <(ffmpeg -nostdin -loglevel error -i "$FOLDER/$2.png" -vf "$v" -f rawvideo -); }
# Test film is colorful, mean brightness about 128; black means nothing is drawn
image() { local j; j=$(ffmpeg -nostdin -loglevel error -i "$FOLDER/$1.png" -vf "crop=700:300:610:330,scale=1:1:flags=area,format=gray" -f rawvideo - | od -An -tu1); between $((j)) 80 180; }
different() { ! allSame "$@"; }

timeout 60 dbus-monitor --session "interface='org.freedesktop.ScreenSaver'" > "$M/awakeCookie" 2>/dev/null &
open_up "$M/filmy/Film 2.mkv"; echo "window: $X $Y $S $V"
over "přehrává se" status Playing
a=$(kde); sleep 1; b=$(kde); over "čas běží" between $((b-a)) 6 25
over "při videu nezhasne obrazovka" grep -q "member=Inhibit" "$M/awakeCookie"
input relocate $((X+300)) $((Y+200)); sleep 0.4; screenshot p-video; over "obraz filmu je vidět" image p-video
o $((S/2)) 32; over "tlačítko pozastaví" status Paused
over "při pauze smí zhasnout" grep -q "member=UnInhibit" "$M/awakeCookie"
a=$(kde); sleep 0.5; over "při pauze čas stojí" equals "$(kde)" "$a"
sleep 2.6; o $((S/2)) 74; over "klik na osu skočí doprostřed, i když ovládání mezitím zmizelo" between "$(kde)" 950 1050
input stroke $((X+S/2)) $((Y+V-74)) $((X+S/2+200)) $((Y+V-74)); sleep 0.6; over "tažení po ose" between "$(kde)" 1350 1550
input key_cap toLeft; sleep 0.4; over "šipka vrátí o 5 sekund" between "$(kde)" 1300 1500
o 230 32; over "hlasitost myší" between "$(playerCommand Volume | awk '{print int($1*100)}')" 25 50
input writeOut m; sleep 0.3; over "M ztlumí" equals "$(playerCommand Volume)" 0
input writeOut m; o 142 32; screenshot p-subtitles
# Menu from bottom: audio English, Czech, subtitles English, Czech, no subtitles
o 200 $((54+8+6+9+2*36+18)); screenshot p-anglicky
over "v nabídce jdou přepnout titulky" different p-subtitles p-anglicky 400 60 $((X+S/2-200)) $((Y+V-180))
input writeOut f; sleep 1; over "F zapne celou obrazovku" equals "$(window)" "0 0 1920 1080"
input relocate 700 400; sleep 0.4; screenshot p-whole_word; sleep 2; screenshot p-dismissed; over "obraz na celé obrazovce" image p-dismissed
over "ovládání po dvou vteřinách zmizí" different p-whole_word p-dismissed 600 80 660 990
input key_cap esc; sleep 0.8; over "Esc ukončí celou obrazovku" equals "$(window)" "$X $Y $S $V"
a=$(kde); kill $playerCommand; wait $playerCommand 2>/dev/null
open_up "$M/filmy/Film 2.mkv"; over "pokračuje tam, kde se skončilo" between "$(kde)" "$a" $((a+40))
screenshot p-resumed; over "obraz po novém spuštění" image p-resumed
o 106 32; o $((S/2-42)) 32; over "Předchozí nejdřív vrátí na začátek" between "$(kde)" 0 20
o $((S/2-42)) 32; o $((S/2+42)) 32; sleep 0.8; over "další je přirozeně v pořadí Film 3" equals "$(detail xesam:title)" "Film 3"
over "poškozený soubor se nepřehrává" status Stopped; screenshot p-error
input click $((X+S-150)) $((Y+42+8+48+4+2*40+20)); sleep 1; over "klik ve frontě přehraje Film 10" equals "$(detail xesam:title) $(playerCommand PlaybackStatus)" "Film 10 Playing"
screenshot p-queue
playerCommand OpenUri "file://$M/music/01%20vlak.mp3" >/dev/null; sleep 1.2
over "MPRIS: název, umělec, album" equals "$(detail xesam:title), $(detail xesam:artist), $(detail xesam:album)" "Ranní vlak, Zkušební kapela, Koleje"
over "MPRIS: obal je soubor" test -s "$(detail mpris:artUrl | sed 's|file://||')"
playerCommand Pause; over "MPRIS: pauza" status Paused; playerCommand Seek 20000000; sleep 0.4; over "MPRIS: skok" between "$(kde)" 200 230
screenshot p-music; apply dark false; screenshot p-music-lightSet
playerCommand Play; playerCommand OpenUri "file://$M/filmy/Film%2010.mkv"; sleep 1; input relocate $((X+200)) $((Y+200)); screenshot p-lightOnes
mpris org.mpris.MediaPlayer2.Quit; sleep 0.6; over "MPRIS: ukončení" [ ! -d /proc/$playerCommand ]
rm -rf "$M"
