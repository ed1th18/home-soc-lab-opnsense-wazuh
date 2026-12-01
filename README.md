# 🛡️ Home SOC Lab: Segmentación de Red, IDS con Suricata y SIEM con Wazuh

![VirtualBox](https://img.shields.io/badge/VirtualBox-7.x-183A61?style=for-the-badge&logo=virtualbox&logoColor=white)
![OPNsense](https://img.shields.io/badge/OPNsense-26.7-D94F00?style=for-the-badge&logo=opnsense&logoColor=white)
![Suricata](https://img.shields.io/badge/IDS-Suricata-E31C25?style=for-the-badge)
![Wazuh](https://img.shields.io/badge/SIEM-Wazuh_4.14-00A9E0?style=for-the-badge&logo=wazuh&logoColor=white)
![Kali Linux](https://img.shields.io/badge/Red_Team-Kali_Linux-557C94?style=for-the-badge&logo=kalilinux&logoColor=white)
![MITRE ATT&CK](https://img.shields.io/badge/Framework-MITRE_ATT%26CK-8B0000?style=for-the-badge)

> **Laboratorio virtualizado de Operaciones de Seguridad (SOC)** diseñado para simular tráfico ofensivo desde una zona desmilitarizada (`SOC_DMZ`) hacia una red interna protegida (`SOC_LAN`), inspeccionar paquetes en tiempo real mediante un sistema de detección de intrusiones (IDS) y centralizar toda la telemetría y mapeo MITRE ATT&CK en un SIEM.

---

## 📑 Tabla de Contenidos

1. [¿Cómo funciona este laboratorio? (Explicación sencilla)](#-cómo-funciona-este-laboratorio-explicación-sencilla)
2. [Arquitectura y Topología de Red](#-arquitectura-y-topología-de-red)
3. [Especificaciones de Máquinas Virtuales](#-especificaciones-de-máquinas-virtuales)
4. [Políticas de Firewall y Segmentación](#-políticas-de-firewall-y-segmentación)
5. [Flujo Técnico de Telemetría (Paso a Paso)](#-flujo-técnico-de-telemetría-paso-a-paso)
6. [Pruebas de Detección y Simulación de Ataques](#-pruebas-de-detección-y-simulación-de-ataques)
7. [Retos Técnicos Resueltos (Troubleshooting)](#-retos-técnicos-resueltos-troubleshooting)
8. [Evidencias del Laboratorio](#-evidencias-del-laboratorio)
9. [Próximas Mejoras Planificadas](#-próximas-mejoras-planificadas)

---

## 💡 ¿Cómo funciona este laboratorio? (Explicación sencilla)

Imagina este entorno como un **edificio de alta seguridad con tres áreas aisladas** y una caseta de control en el centro. Ninguna máquina puede comunicarse con otra sin pasar primero por esa caseta:

1. **La calle (`WAN` — Internet):** Solo el firewall tiene acceso hacia afuera para descargar actualizaciones del sistema y firmas de amenazas (*Emerging Threats*). Las máquinas internas están aisladas de Internet.
2. **El vestíbulo público (`SOC_DMZ` — Zona no confiable):** Aquí se encuentra **Kali Linux**, simulando un atacante externo o un servidor comprometido en la DMZ. No tiene visibilidad directa hacia la red interna.
3. **La bóveda corporativa (`SOC_LAN` — Red protegida):** Aquí vive **Wazuh Server** (el cerebro de monitoreo donde se almacenan, correlacionan y visualizan todas las alertas de seguridad).
4. **La caseta central (`OPNsense` + `Suricata`):** Cumple tres funciones simultáneas:
   * **Enrutador y Firewall:** Controla qué tráfico puede cruzar entre `SOC_DMZ` y `SOC_LAN`.
   * **Sensor IDS (`Suricata`):** Inspecciona el contenido de los paquetes que entran por `OPT1` buscando firmas de escaneos, exploits o ataques web.
   * **Colector de Telemetría (`os-wazuh-agent`):** Lee en tiempo real las alertas JSON de Suricata (`/var/log/suricata/eve.json`) y los logs del firewall para enviarlos al SIEM.

---

## 🗺️ Arquitectura y Topología de Red

GitHub renderiza automáticamente el siguiente diagrama de flujo entre las tres máquinas virtuales:

```mermaid
flowchart TB
    INET(["🌐 Internet / Host<br/>(NAT VirtualBox)"])
    
    subgraph FW["🛡️ OPNsense 26.7 — Firewall, Enrutador & Sensor IDS"]
        WAN["Interfaz WAN (le0)<br/>10.0.2.15/24 (DHCP)"]
        OPT1["Interfaz OPT1 (le2)<br/>192.168.20.1/24<br/>Sensor Suricata IDS"]
        LAN["Interfaz LAN (le1)<br/>192.168.10.1/24<br/>Servidor DHCP + Wazuh Agent"]
    end

    subgraph DMZ["⚠️ Red Interna: SOC_DMZ (192.168.20.0/24)"]
        KALI["🐉 Kali Linux (eth0)<br/>IP Estática: 192.168.20.50/24<br/>• Simulación de ataques (Nmap / Curl)<br/>• Consola de gestión HTTPS"]
    end

    subgraph INTERNAL["🔒 Red Interna: SOC_LAN (192.168.10.0/24)"]
        WAZUH["📊 Wazuh Server 4.14.11 (eth0)<br/>IP Asignada: 192.168.10.10/24<br/>• Manager (Puertos 1514 / 1515 TCP)<br/>• Dashboard Web (Puerto 443 HTTPS)"]
    end

    INET <--> WAN
    KALI <-->|"1. Tráfico ofensivo y gestión HTTPS"| OPT1
    OPT1 -->|"2. Inspección profunda de paquetes (eve.json)"| LAN
    LAN <-->|"3. Telemetría SIEM (1514/TCP) y Registro (1515/TCP)"| WAZUH
```

### 📋 Tabla de Segmentación e Interfaces

| Segmento / Red VirtualBox | Interfaz OPNsense | Subred y Gateway | Máquina Virtual | Dirección IP | Función Principal |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **NAT** | `WAN` (`le0`) | `10.0.2.0/24` | OPNsense 26.7 | `10.0.2.15` (DHCP) | Descarga de plugins y reglas *Emerging Threats*. |
| **Red Interna: `SOC_DMZ`** | `OPT1` (`le2`) | `192.168.20.0/24` (GW `.1`) | Kali Linux | `192.168.20.50` (Estática) | Atacante simulado y consola web de administración. |
| **Red Interna: `SOC_LAN`** | `LAN` (`le1`) | `192.168.10.0/24` (GW `.1`) | Wazuh Server | `192.168.10.10` (DHCP fijo) | Recolección de logs, correlación y alertas SIEM. |

---

## 💻 Especificaciones de Máquinas Virtuales

| Máquina Virtual | Sistema Operativo | vCPU | RAM | Almacenamiento | Adaptadores de Red (VirtualBox) |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **OPNsense-FW** | FreeBSD 15.1 / OPNsense 26.7 | 2 | 2 GB | 20 GB | `Adapter 1`: NAT · `Adapter 2`: Internal (`SOC_LAN`) · `Adapter 3`: Internal (`SOC_DMZ`) |
| **Wazuh-SIEM** | Amazon Linux 2023 (OVA 4.14.11) | 2 | 4 GB | 50 GB | `Adapter 1`: Internal (`SOC_LAN`) |
| **Kali-Attacker** | Kali Linux Rolling | 2 | 2 GB | 30 GB | `Adapter 1`: Internal (`SOC_DMZ`) |

---

## 🔐 Políticas de Firewall y Segmentación

Para permitir la administración web desde Kali Linux y la simulación de ataques controlados hacia `SOC_LAN` sin comprometer la seguridad del perímetro, se aplicaron las siguientes reglas en OPNsense (ver detalle completo en [`configs/firewall-rules-matrix.md`](configs/firewall-rules-matrix.md)):

* **Interfaz `WAN`:** Bloqueo por defecto de todo tráfico entrante no solicitado (*Default Deny*). Desactivación de *Block private networks* en interfaces internas para permitir enrutamiento RFC 1918.
* **Interfaz `OPT1` (`SOC_DMZ`):**
  * Permite acceso administrativo HTTPS (`TCP/443`) desde `192.168.20.50` hacia `OPT1 address` (`192.168.20.1`).
  * Permite tráfico de prueba desde `SOC_DMZ net` hacia `192.168.10.10` (`SOC_LAN`) bajo inspección activa del motor **Suricata IDS**.
* **Interfaz `LAN` (`SOC_LAN`):**
  * Permite comunicación bidireccional de telemetría entre `OPNsense` (`192.168.10.1`) y `Wazuh Manager` (`192.168.10.10`) en los puertos **`1514/TCP`** (eventos) y **`1515/TCP`** (registro automático).

---

## ⚙️ Flujo Técnico de Telemetría (Paso a Paso)

Cuando se ejecuta una herramienta de reconocimiento o ataque desde **Kali Linux**, ocurre esta cadena de eventos en tiempo real:

1. **Origen (`192.168.20.50`):** Kali envía paquetes dirigidos a `192.168.10.10`. Al pertenecer a otra subred, los envía a su puerta de enlace predeterminada (`192.168.20.1`).
2. **Detección Perimetral (`OPT1`):** **Suricata** (en modo IDS) inspecciona el contenido de cada paquete que cruza la interfaz `OPT1`. Al coincidir con una firma de escaneo o ataque web, escribe una alerta estructurada en `/var/log/suricata/eve.json`.
3. **Transporte al SIEM (`os-wazuh-agent`):** El agente instalado dentro de OPNsense se autentica contra Wazuh Manager por el puerto **`1515/tcp`** (*Enrollment*) y envía continuamente los eventos de Suricata (`JSON`) y registros del firewall (`syslog`) por el puerto **`1514/tcp`**.
4. **Correlación y Visualización (`Wazuh Dashboard`):** El Manager indexa los eventos, los mapea contra tácticas **MITRE ATT&CK** y permite consultarlos desde `https://192.168.10.10`.

---

## 🧪 Pruebas de Detección y Simulación de Ataques

Desde la terminal de **Kali Linux** (`192.168.20.50`) hacia `192.168.10.10`:

* **Escaneo de puertos, versiones y scripts NSE:**
  ```bash
  sudo nmap -sS -sV --script=http-title -Pn -p 22,80,443,1514,1515 192.168.10.10
  ```
* **Simulación de firmas ofensivas HTTP (SQL Injection y Path Traversal):**
  ```bash
  curl -m 3 -A "sqlmap/1.7" "http://192.168.10.10/index.php?id=1'%20OR%20'1'='1"
  curl -m 3 -A "Nikto/2.1.6" "http://192.168.10.10/../../../../etc/passwd"
  ```
* **Consulta de verificación en Wazuh Threat Hunting:**
  ```text
  data.src_ip: "192.168.20.50" OR rule.groups: "suricata"
  ```

*(Consulta el detalle de comandos, firmas esperadas y reglas XML personalizadas en [`detections/simulation-and-queries.md`](detections/simulation-and-queries.md) y [`detections/local_rules.xml`](detections/local_rules.xml)).*

---

## 🔧 Retos Técnicos Resueltos (Troubleshooting)

Durante el despliegue se documentaron y resolvieron tres incidencias reales de infraestructura:

* **Persistencia de red en redes aisladas sin DHCP (Kali Linux):** En `SOC_DMZ`, NetworkManager desactivaba `eth0` al no recibir respuesta DHCP. Se solucionó creando un perfil manual persistente (`soc-dmz`) mediante `nmcli`.
* **Asignación limpia de IP estática en Wazuh OVA (Amazon Linux 2023):** En lugar de editar archivos manualmente desde una consola sin soporte de teclado en español, se configuró un rango DHCP dedicado (`192.168.10.10 - 192.168.10.10`) en la interfaz `LAN` de OPNsense.
* **Regeneración de menús web en OPNsense (`configd`):** Tras instalar `os-wazuh-agent`, el submenú no aparecía en la interfaz gráfica; se resolvió forzando la reinstalación del paquete (`pkg install -fy os-wazuh-agent`) y reiniciando el demonio de menús (`service configd restart`).

---

## 📸 Evidencias del Laboratorio

| 1. Segmentación de Interfaces en OPNsense | 2. Reconocimiento Nmap desde Kali (`SOC_DMZ`) |
| :---: | :---: |
| ![OPNsense Dashboard](screenshots/01-opnsense-dashboard.png) | ![Kali Nmap Scan](screenshots/02-kali-nmap-scan.png) |

| 3. Threat Hunting y Mapeo MITRE ATT&CK en Wazuh | 4. Evaluación de Configuración (CIS Benchmark) |
| :---: | :---: |
| ![Wazuh Threat Hunting](screenshots/03-wazuh-threat-hunting.png) | ![Wazuh SCA](screenshots/04-wazuh-sca-events.png) |

---

## 🚀 Próximas Mejoras Planificadas

- [ ] Añadir una cuarta máquina virtual (**Ubuntu Server** en `192.168.10.20`) como servidor objetivo con servicios SSH/Nginx y agente Wazuh local (`auditd` + `auth.log`).
- [ ] Desplegar las reglas personalizadas de [`detections/local_rules.xml`](detections/local_rules.xml) en `/var/ossec/etc/rules/local_rules.xml` para elevar la severidad ante escaneos repetitivos desde `SOC_DMZ`.
- [ ] Habilitar **Active Response** en OPNsense para bloquear automáticamente IPs atacantes tras superar un umbral de alertas críticas.
