#!/bin/bash
# Genera el certificado TLS autofirmado para el portal legitimo (lab 0682).
# Crea cert.pem y key.pem validos para portal.0682.lab (172.16.82.10).
openssl req -x509 -newkey rsa:2048 -nodes \
  -keyout key.pem -out cert.pem -days 365 \
  -subj "/C=DO/ST=SantoDomingo/O=Grupo 0682/OU=TI/CN=portal.0682.lab" \
  -addext "subjectAltName=DNS:portal.0682.lab,IP:172.16.82.10"
echo "[*] Certificado creado: cert.pem / key.pem (CN=portal.0682.lab)"
