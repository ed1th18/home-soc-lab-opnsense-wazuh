#!/usr/bin/env bash
# Configuración persistente de IP estática en Kali Linux para la red interna SOC_DMZ
# Evita que NetworkManager desactive eth0 al no existir servidor DHCP en la DMZ

sudo nmcli con add type ethernet \
  ifname eth0 \
  con-name soc-dmz \
  ipv4.addresses 192.168.20.50/24 \
  ipv4.gateway 192.168.20.1 \
  ipv4.dns 192.168.20.1 \
  ipv4.method manual \
  autoconnect yes

sudo nmcli con up soc-dmz
ip -br a
ping -c 3 192.168.20.1
