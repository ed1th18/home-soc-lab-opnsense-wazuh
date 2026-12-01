# Matriz de Reglas de Firewall y Enrutamiento (OPNsense)

| Orden | Interfaz | Acción | Protocolo | Origen | Destino | Puerto | Descripción |
| :---: | :--- | :---: | :---: | :--- | :--- | :---: | :--- |
| 1 | `OPT1` (`SOC_DMZ`) | **Pass** | TCP | `192.168.20.50` | `OPT1 address` | `443` | Acceso administrativo a la interfaz web de OPNsense desde Kali. |
| 2 | `OPT1` (`SOC_DMZ`) | **Pass** | Any | `SOC_DMZ net` | `192.168.10.10` | Any | Permite tráfico de prueba y gestión HTTPS hacia Wazuh bajo inspección IDS. |
| 3 | `LAN` (`SOC_LAN`) | **Pass** | Any | `LAN net` | Any | Any | Regla base de salida para comunicación entre Wazuh Server y el gateway. |
| 4 | `WAN` | **Block** | Any | Any | Any | Any | Bloqueo predeterminado de conexiones entrantes desde el exterior. |

## Configuración DHCP en `LAN` (`Services > Kea DHCP / ISC DHCPv4`)
* **Subred:** `192.168.10.0/24`
* **Rango asignado:** `192.168.10.10` – `192.168.10.10` (garantiza que Wazuh OVA obtenga siempre la IP `.10` sin edición manual en consola).
