# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# "Everyone" mode: a clipboard entry is sent to a device nearby
S=$XDG_DATA_HOME/Stažené; mkdir -p "$S" "$XDG_DATA_HOME/f"; printf 'XDG_DOWNLOAD_DIR="%s"\n' "$S" >> "$XDG_CONFIG_HOME/user-dirs.dirs"
R=$ID.Devices; API=https://127.0.0.1:53317/api/localsend/v2
read -r W H < <(detect 'workspace.virtualScreenSize.width+" "+workspace.virtualScreenSize.height')
over "no port before it is turned on" bash -c '! ss -Hlnt "sport = :53317" | grep -q .'
gdbus call --session --dest "$R" --object-path /Devices --method "$R.everyone" true >/dev/null; again; sleep 1
# Sending from the clipboard to a device nearby; python plays its receiving side
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -days 2 -subj /CN=peer -keyout "$XDG_DATA_HOME/f/key.pem" -out "$XDG_DATA_HOME/f/cert.pem" 2>/dev/null
FP=$(openssl x509 -in "$XDG_DATA_HOME/f/cert.pem" -outform der | sha256sum | cut -d' ' -f1 | tr a-f A-F)
python3 - "$XDG_DATA_HOME/f" <<'P' &
import http.server,ssl,sys
folder=sys.argv[1]
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(s):
        open(folder+"/got","ab").write(s.rfile.read(int(s.headers.get("content-length",0)))+b"\n")
        s.send_response(204); s.end_headers()
    def log_message(*a): pass
server=http.server.HTTPServer(("127.0.0.1",53999),H)
c=ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); c.load_cert_chain(folder+"/cert.pem",folder+"/key.pem")
server.socket=c.wrap_socket(server.socket,server_side=True)
server.serve_forever()
P
sleep 0.7
over "a device nearby registers" curl -sfk -o /dev/null -X POST "$API/register" -H 'Content-Type: application/json' -d "{\"alias\":\"Tablet Eva\",\"version\":\"2.1\",\"deviceType\":\"mobile\",\"fingerprint\":\"$FP\",\"port\":53999,\"protocol\":\"https\"}"
apply clipboardHistory true; printf 'Sraz v 18:00' | timeout 3 wl-copy; sleep 1
invoke toggleClipboard; sleep 1.2; input motion $((W-220)) 200; sleep 0.6; screenshot ls-send
input click $((W-108)) 162; sleep 2.5; screenshot ls-sent
over "the text from the clipboard arrives there" grep -q "Sraz v 18:00" "$XDG_DATA_HOME/f/got"
input key_cap esc; sleep 0.5
