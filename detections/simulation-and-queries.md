# Guía de Simulación de Ataques y Consultas en Wazuh

## 1. Reconocimiento de Red con Nmap
Envía paquetes SYN y sondas HTTP con el *User-Agent* de Nmap Scripting Engine a través de `OPT1`:
```bash
sudo nmap -sS -sV --script=http-title -Pn -p 22,80,443,1514,1515 192.168.10.10
```
* **Firmas esperadas en Suricata:** `ET SCAN Nmap Scripting Engine User-Agent Detected` / `ET SCAN Potential SSH Scan`.
* **Táctica MITRE ATT&CK:** `TA0043 - Reconnaissance` (`T1046 - Network Service Discovery`).

## 2. Simulación de Ataques Web (SQLi y Path Traversal)
```bash
curl -m 3 -A "sqlmap/1.7" "http://192.168.10.10/index.php?id=1'%20OR%20'1'='1"
curl -m 3 -A "Nikto/2.1.6" "http://192.168.10.10/../../../../etc/passwd"
```
* **Firmas esperadas en Suricata:** `ET SCAN Sqlmap SQL Injection Scan` / `ET SCAN Nikto Web App Scan in Progress`.
* **Táctica MITRE ATT&CK:** `TA0001 - Initial Access` (`T1190 - Exploit Public-Facing Application`).

## 3. Filtros en Wazuh Dashboard (`Threat Hunting > Events`)
```text
data.src_ip: "192.168.20.50" OR rule.groups: "suricata"
```
