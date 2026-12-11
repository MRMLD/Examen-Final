#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
portal_real_server.py - Publica el PORTAL LEGITIMO con HTTPS (lab 0682)

Sirve portal_real.html cifrado con TLS (puerto 443), multihilo.
Se ejecuta en la VICTIMA/servidor interno (mario, 172.16.82.10).

Requiere cert.pem y key.pem (ver generar-cert.sh).
    sudo python3 portal_real_server.py
    -> https://portal.0682.lab/
"""
import http.server, ssl, os

DIR    = os.path.dirname(os.path.abspath(__file__))
PUERTO = 443
os.chdir(DIR)


class H(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path in ("/", ""):
            self.path = "/portal_real.html"
        return super().do_GET()

    def do_POST(self):
        # El portal real NO roba credenciales: solo confirma (demo).
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(
            "<h2 style='font-family:sans-serif;color:#0a2540'>"
            "Autenticacion procesada por el servidor interno (lab 0682)."
            "</h2>".encode("utf-8")
        )


httpd = http.server.ThreadingHTTPServer(("0.0.0.0", PUERTO), H)
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain("cert.pem", "key.pem")
httpd.socket = ctx.wrap_socket(httpd.socket, server_side=True)
print(f"[*] Portal legitimo publicado en https://0.0.0.0:{PUERTO}/  (Ctrl+C para detener)")
httpd.serve_forever()
