#!/bin/bash
set -eu
D=$1 SPEED=${2:-6000}; mkdir -p "$D"; cd "$D"
make() { # id name extent-kB version [summary]
  local s=apps/$1; rm -rf "$s"; mkdir -p "$s/files/bin" "$s/export/share/applications" "$s/files/share/app-info/xmls" "$s/files/share/app-info/icons/flatpak/128x128"
  printf '[Application]\nname=%s\nruntime=org.trial.Base/x86_64/1\nsdk=org.trial.Base/x86_64/1\ncommand=launch\n[Context]\nshared=network;\nsockets=pulseaudio;wayland;\nfilesystems=host;\n' "$1" >"$s/metadata"
  printf '#!/bin/sh\nsleep 60\n' >"$s/files/bin/launch"; chmod +x "$s/files/bin/launch"; echo "$4" >"$s/files/version"
  [ "$3" = 0 ] || head -c $(($3*1024)) /dev/urandom >"$s/files/data"
  printf '[Desktop Entry]\nType=Application\nName=%s\nExec=launch\nIcon=%s\n' "$2" "$1" >"$s/export/share/applications/$1.desktop"
  cp "$(dirname "$SCRIPT")/data/org.gimp.GIMP.png" "$s/files/share/app-info/icons/flatpak/128x128/$1.png"
  printf '<?xml version="1.0"?><components version="0.8" origin="x"><component type="desktop-application"><id>%s</id><name>%s</name><summary>%s</summary><description><p>Popis.</p></description><developer><name>Zkouška</name></developer><categories><category>Graphics</category></categories><icon type="cached" width="128" height="128">%s.png</icon><releases><release version="%s" timestamp="1700000000"/></releases><bundle type="flatpak" runtime="org.zkouska.Zaklad/x86_64/1">app/%s/x86_64/stable</bundle></component></components>' "$1" "$2" "${5:-Zkouška}" "$1" "$4" "$1" | gzip >"$s/files/share/app-info/xmls/$1.xml.gz"
  flatpak build-export --disable-sandbox -s "$4" repo "$s" stable >/dev/null
}
SCRIPT=$(readlink -f "$0" 2>/dev/null); [ "${3:-}" = "" ] || SCRIPT=$3
if [ ! -e repo/config ]; then
  mkdir -p base/files base/usr; printf '[Runtime]\nname=org.trial.Base\nruntime=org.trial.Base/x86_64/1\nsdk=org.trial.Base/x86_64/1\n' >base/metadata
  head -c 3000000 /dev/urandom >base/usr/data; head -c 1000 /dev/urandom >base/files/data
  flatpak build-export --disable-sandbox --runtime repo base 1 >/dev/null
  make org.kde.krita Krita 24000 1 "Malování"
  make org.gimp.GIMP GIMP 300 1 "Úprava obrázků"
  make org.trial.Former Stará 200 1
  make org.trial.FreshOne Nová 200 1
fi
flatpak build-update-repo --generate-static-deltas repo >/dev/null
printf '%s' "$SPEED" >speed
cat >server.py <<'P'
import http.server,os,sys,time
class H(http.server.SimpleHTTPRequestHandler):
    protocol_version='HTTP/1.1'
    def log_message(self,*a): pass
    def do_GET(self):
        p=self.translate_path(self.path)
        if not os.path.isfile(p): self.send_error(404); return
        d=open(p,'rb').read(); self.send_response(200); self.send_header('Content-Length',str(len(d))); self.end_headers()
        k=int(open('speed').read())*1024//20
        for i in range(0,len(d),k):
            self.wfile.write(d[i:i+k])
            if len(d)>k: time.sleep(.05)
s=http.server.ThreadingHTTPServer(('127.0.0.1',int(sys.argv[1]) if len(sys.argv)>1 else 0),H)
open('port.n','w').write(str(s.server_port)); os.replace('port.n','port'); s.serve_forever()
P
rm -f port; python3 server.py >/dev/null 2>&1 & echo $! >server.pid
for _ in $(seq 40); do [ -s port ] && break; sleep .1; done
printf '[Flatpak Repo]\nTitle=Flathub\nUrl=http://127.0.0.1:%s/repo/\n' "$(cat port)" >sourceRef.flatpakrepo
echo "$D/sourceRef.flatpakrepo"
