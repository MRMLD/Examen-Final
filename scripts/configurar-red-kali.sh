#!/bin/bash
# =====================================================================
# Configuracion de red PERSISTENTE de los Kali del laboratorio 0682
# (eth0 = LAN hacia el switch;  eth1 = gestion/DHCP hacia la nube Net)
#
# Ejecutar el bloque que corresponda segun la maquina.
# Se usa nmcli para que la IP NO se caiga (el problema del DHCP que pisaba
# la direccion estatica). La ruta /16 evita que el trafico del lab salga
# por la interfaz de gestion.
# =====================================================================

# ---------- VICTIMA  (PC-0682 / mario)  192.168 -> 172.16.82.10 ----------
victima() {
  sudo nmcli connection modify "Wired connection 1" connection.autoconnect no 2>/dev/null
  sudo nmcli connection add type ethernet ifname eth0 con-name USUARIO-0682 \
    ipv4.method manual \
    ipv4.addresses 172.16.82.10/24 \
    ipv4.gateway 172.16.82.1 \
    ipv4.dns 172.16.82.1
  sudo nmcli connection modify USUARIO-0682 +ipv4.routes "172.16.0.0/16 172.16.82.1"
  sudo nmcli connection up USUARIO-0682
  # Resolucion de nombres del laboratorio:
  grep -q portal.0682.lab /etc/hosts || {
    echo "172.16.82.10  portal.0682.lab"  | sudo tee -a /etc/hosts
    echo "172.16.68.20  portal-0682.lab"  | sudo tee -a /etc/hosts
  }
}

# ---------- ATACANTE (KALI-0682 / alejandro)  -> 172.16.68.20 ----------
atacante() {
  sudo nmcli connection modify "Wired connection 1" connection.autoconnect no 2>/dev/null
  sudo nmcli connection add type ethernet ifname eth0 con-name ATAQUE-0682 \
    ipv4.method manual \
    ipv4.addresses 172.16.68.20/24 \
    ipv4.gateway 172.16.68.1 \
    ipv4.dns 172.16.68.1
  sudo nmcli connection modify ATAQUE-0682 +ipv4.routes "172.16.0.0/16 172.16.68.1"
  sudo nmcli connection up ATAQUE-0682
}

echo "Uso:  source configurar-red-kali.sh  &&  victima    (en el PC)"
echo "      source configurar-red-kali.sh  &&  atacante   (en el Kali atacante)"
