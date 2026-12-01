# Configuración del Agente Wazuh en OPNsense (`os-wazuh-agent`)

## 1. Instalación y registro en el menú web (Shell de OPNsense)
```sh
pkg install -fy os-wazuh-agent
service configd restart
```

## 2. Parámetros en `Services > Wazuh Agent > Settings`

* **General Settings:**
  * **Enable:** `Activado`
  * **Manager hostname:** `192.168.10.10`
  * **Applications:** `Seleccionadas (Firewall / System logs)`
  * **Intrusion detection events:** `Activado` *(ingesta automática de `/var/log/suricata/eve.json`)*
* **Enrollment:**
  * **Password:** *(Vacío — registro automático permitido en red interna `SOC_LAN`)*
  * **Enrollment port:** `1515`

## 3. Verificación en Wazuh Dashboard
1. Acceder a `https://192.168.10.10` desde Firefox en Kali Linux.
2. Navegar a **Endpoints** y confirmar que `OPNsense.internal` aparece en estado **Active** con IP `192.168.10.1`.
