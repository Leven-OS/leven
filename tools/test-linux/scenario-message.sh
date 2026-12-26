# Helper report: errors from fake logs without personal data, copy, save
RECORD=$HOME/record; export HOME="$XDG_DATA_HOME/home_place"; P="$XDG_DATA_HOME/spoof"; D="$HOME/Docs"; mkdir -p "$D" "$P"
printf 'XDG_DOCUMENTS_DIR="%s"\n' "$D" > "$XDG_CONFIG_HOME/user-dirs.dirs"
cat > "$P/journalctl" <<J
#!/bin/sh
for i in 1 2 3; do echo '{"SYSLOG_IDENTIFIER":"cupsd","MESSAGE":"Tiskárna neodpovídá, pokus '\$i'"}'; done
echo '{"SYSLOG_IDENTIFIER":"player","MESSAGE":"Nejde otevřít $HOME/isSecret-svatba.mp4 od $(id -un) přes 192.168.1.7"}'
J
printf '#!/bin/sh\n[ "$1" = --user ] || echo "cups.service loaded failed failed CUPS Scheduler"\n' > "$P/systemctl"
chmod +x "$P"/*
cat > "$P/clipboard.cpp" <<'C'
#include <KSystemClipboard>
#include <QGuiApplication>
#include <QMimeData>
#include <QTimer>
#include <cstdio>
#include <unistd.h>
int main(int c, char **v)
{
    QGuiApplication a(c, v);
    auto *s = KSystemClipboard::instance();
    QTimer::singleShot(700, [&] { if (auto *m = s->mimeData(QClipboard::Clipboard)) fputs(m->text().toUtf8().constData(), stdout); fflush(stdout); _exit(0); });
    return a.exec();
}
C
g++ -fPIC -o "$P/clipboard" "$P/clipboard.cpp" $(pkg-config --cflags --libs Qt6Gui) -I/usr/include/KF6/KGuiAddons -lKF6GuiAddons || echo "FAIL clipboard reader did not compile"
settingsCmd() { PATH="$P:$PATH" leven-settings "$@" >>"$RECORD/$NAME-settings.log" 2>&1 & sleep 4; read -r NX NY _ < <(window); }
settingsCmd computer/"Zpráva pro pomocníka"; screenshot zp-page
n click 700 277; input writeOut netiskne; sleep 0.4
n click 988 156; sleep 1.2; screenshot zp-saved
S=$(ls "$D"/*.txt 2>/dev/null | head -1); cat "$S"
over "report is saved to Documents" [ -s "$S" ]
over "it contains what the user wrote" grep -q "Co se děje: netiskne" "$S"
over "the same error appears once with a count" bash -c "[ \$(grep -c 'Tiskárna neodpovídá' '$S') = 1 ] && grep -q '(3×)' '$S'"
over "and the service that crashed" grep -q "cups.service" "$S"
over "no file name, account or address in it" bash -c "! grep -qE 'svatba|192\.168|$(id -un)|$HOME' '$S'"
n click 988 156; sleep 1; over "second save does not overwrite the first report" bash -c "[ \$(ls '$D'/*.txt | wc -l) = 2 ]"
n click 1084 156; sleep 0.4; screenshot zp-duplicate; timeout 5 "$P/clipboard" > "$P/duplicate"
over "copy matches the saved report" bash -c "[ -s '$P/duplicate' ] && cmp -s <(tail -n +2 '$P/duplicate') <(tail -n +2 '$S')"
closeHere -x leven-settings; sleep 0.5
printf '#!/bin/sh\nexit 1\n' > "$P/journalctl"; settingsCmd computer/"Zpráva pro pomocníka"; screenshot zp-withoutLog
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|FINAL|is not a type' $RECORD/$NAME-settings.log"
