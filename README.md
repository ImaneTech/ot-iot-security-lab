# OT/IoT Security Lab — Cuve Industrielle Simulée

Simulation d’une architecture industrielle OT/IoT en laboratoire virtuel isolé (`OpenPLC`, `Node-RED`, `Mosquitto`, `Modbus TCP`, `Wireshark`, `Snort++ 3.13.3.0`) avec analyse de trafic normal, scénario d’accès Modbus non autorisé et détection IDS.

---

## Architecture

```mermaid
flowchart LR
    subgraph ISO["Réseau isolé — 192.168.56.0/24 (ens34)"]
        direction LR

        subgraph OT["ZOUINE-OT — 192.168.56.10/24"]
            PLC["OpenPLC v3 (Modbus TCP :502)"]
            NR["Node-RED (Supervision)"]
            MQTT["Mosquitto (MQTT :1883)"]
            NR <-->|"127.0.0.1:502"| PLC
            NR <-->|"127.0.0.1:1883"| MQTT
        end

        subgraph TEST["ZOUINE-TEST — 192.168.56.20/24"]
            SC["scenario_b_modbus.py (FC3)"]
            IDS["Snort++ 3.13.3.0 (IDS)"]
        end

        SC -.->|"Accès non autorisé :502"| PLC
        IDS -.->|"Écoute passive (ens34)"| OT
    end
```

### Topologie des machines virtuelles

| VM | Hostname | Utilisateur | OS | Interface | IP |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `ZOUINE-OT` | `ZOUINE-OT` | `zouine-ot` | Ubuntu 26.04.1 LTS (VMware) | `ens34` | `192.168.56.10/24` |
| `ZOUINE-TEST` | `ZOUINE-TEST` | `zouine-test` | Ubuntu 26.04.1 LTS (VMware) | `ens34` | `192.168.56.20/24` |

### Logique du procédé (OpenPLC)
- **Pompe (`%QX0.0`)** : `ON` si `Niveau < 30 %`, `OFF` si `Niveau > 90 %`
- **Alarme température (`%QX0.2`)** : active si `Temp > 60 °C`
- **Vanne de vidange (`%QX0.1`)** : ouverte si `Niveau >= 95 %`, fermée si `Niveau <= 70 %`
- **Registres Modbus** : `%MW0` = niveau (`1024`), `%MW1` = température (`1025`)

---

## Résultats observés

### Connectivité réseau (ICMP)
- `ZOUINE-OT` → `192.168.56.20` : 4/4 paquets reçus, `0 %` perte, RTT moy. `0.764 ms`
- `ZOUINE-TEST` → `192.168.56.10` : 4/4 paquets reçus, `0 %` perte, RTT moy. `0.703 ms`

### Trafic normal (Wireshark sur `lo`)
- **919 paquets** capturés (`670` Modbus/TCP, `60` MQTT, `189` TCP)
- Flux légitimes confinés sur `127.0.0.1` (Modbus `:502` et MQTT `:1883`)

### Scénario B — Accès Modbus TCP non autorisé
- Exécution de [`vm-test/scenario_b_modbus.py`](vm-test/scenario_b_modbus.py) depuis `ZOUINE-TEST` (`192.168.56.20`) vers `ZOUINE-OT` (`192.168.56.10:502`)
- Lecture **FC3** sans authentification des registres `%MW0` et `%MW1` : **`[47, 61]`**
- Capture `tcpdump` sur `ens34` : **10 paquets**, `0` perdu

### Détection IDS — Snort++ 3.13.3.0 (`ZOUINE-TEST`)
- **Règle :** [`snort/rules/ot_zouine.rules`](snort/rules/ot_zouine.rules) (`sid:1000001`, `rev:1`)

```snort
alert tcp 192.168.56.20 any -> 192.168.56.10 502 ( msg:"ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST"; flow:to_server,established; sid:1000001; rev:1; )
```

- **Alertes générées :** **3 alertes `[1:1000001:1]`** (`Priority: 0`), `11` paquets analysés (`743` octets)

```text
12/24-17:36:27.507947 [**] [1:1000001:1] "ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST" [**] [Priority: 0] {TCP} 192.168.56.20:56814 -> 192.168.56.10:502
12/24-17:36:27.601558 [**] [1:1000001:1] "ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST" [**] [Priority: 0] {TCP} 192.168.56.20:56814 -> 192.168.56.10:502
12/24-17:36:27.602380 [**] [1:1000001:1] "ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST" [**] [Priority: 0] {TCP} 192.168.56.20:56814 -> 192.168.56.10:502
```

1. **Trafic détecté :** connexion TCP établie de `192.168.56.20:56814` vers `192.168.56.10:502`.
2. **Pourquoi suspect :** seul le flux local `127.0.0.1` doit accéder au port `502` d’OpenPLC.
3. **Règle déclenchée :** `ot_zouine.rules` (`sid:1000001`, `rev:1`).
4. **Alerte obtenue :** 3 alertes `[1:1000001:1]` journalisées.

---

## Mesures de sécurité proposées

| Faiblesse initiale | Mesure recommandée |
| :--- | :--- |
| Réseau plat | Segmentation IT / DMZ / OT / IoT (VLAN dédiés) |
| Modbus TCP sans authentification | Filtrage pare-feu strict sur le port `502` |
| Flux MQTT en clair et anonyme | Désactivation d’`allow_anonymous`, ACL et TLS (`:8883`) |
| Accès distant non protégé | Bastion en DMZ avec VPN + MFA |
| Absence de supervision centralisée | Journalisation centralisée et sonde IDS dédiée |
| Connectivité capteurs distants | **LoRaWAN** (longue portée, faible conso, AES-128) |

---

## Structure du dépôt

```text
ot-iot-security-lab/
├── README.md
├── .gitignore
├── vm-ot/
│   ├── 01-ot-lab.yaml
│   ├── cuve_zouine.st
│   ├── flows_zouine.json
│   ├── hostname
│   ├── hosts
│   ├── ot_lab.conf
│   ├── trafic_normal.pcapng
│   └── scenario_b_modbus.pcapng
├── vm-test/
│   ├── 01-ot-lab.yaml
│   ├── hostname
│   ├── hosts
│   └── scenario_b_modbus.py
├── snort/rules/ot_zouine.rules
└── screenshots/
    ├── 01_*.png … 15_*.png
    ├── mitigation/        # Preuves Snort++ 3.13.3.0
    └── annexes/           # Captures complémentaires
```

## Captures principales

| # | Fichier | Description |
| :---: | :--- | :--- |
| 01 | [`01_vm_ot_hostnamectl_ip.png`](screenshots/01_vm_ot_hostnamectl_ip.png) | `ZOUINE-OT` — `hostnamectl` et `ip -br a` (`192.168.56.10/24`) |
| 02 | [`02_vm_test_hostnamectl_ip.png`](screenshots/02_vm_test_hostnamectl_ip.png) | `ZOUINE-TEST` — `hostnamectl` et `ip -br a` (`192.168.56.20/24`) |
| 03 | [`03_vm_ot_netplan_config.png`](screenshots/03_vm_ot_netplan_config.png) | `ZOUINE-OT` — configuration Netplan |
| 04 | [`04_vm_test_netplan_config.png`](screenshots/04_vm_test_netplan_config.png) | `ZOUINE-TEST` — configuration Netplan |
| 05 | [`05_ping_ot_vers_test.png`](screenshots/05_ping_ot_vers_test.png) | Ping `ZOUINE-OT` → `ZOUINE-TEST` (4/4 reçus) |
| 06 | [`06_ping_test_vers_ot.png`](screenshots/06_ping_test_vers_ot.png) | Ping `ZOUINE-TEST` → `ZOUINE-OT` (4/4 reçus) |
| 07 | [`07_services_mosquitto_nodered_actifs.png`](screenshots/07_services_mosquitto_nodered_actifs.png) | Services `mosquitto` et `nodered` actifs |
| 08 | [`08_openplc_dashboard_running.png`](screenshots/08_openplc_dashboard_running.png) | OpenPLC v3 actif (`Cuve_ZOUINE`, port `502`) |
| 09 | [`09_openplc_monitoring_cuve_live.png`](screenshots/09_openplc_monitoring_cuve_live.png) | Monitoring OpenPLC temps réel |
| 10 | [`10_nodered_flow_cuve_zouine.png`](screenshots/10_nodered_flow_cuve_zouine.png) | Flux Node-RED (MQTT + Modbus TCP) |
| 11 | [`11_nodered_dashboard_supervision_zouine.png`](screenshots/11_nodered_dashboard_supervision_zouine.png) | Dashboard de supervision Node-RED |
| 12 | [`12_wireshark_trafic_normal_mqtt_modbus.png`](screenshots/12_wireshark_trafic_normal_mqtt_modbus.png) | Wireshark — trafic normal MQTT/Modbus |
| 13 | [`13_wireshark_detail_modbus_fc3_1024.png`](screenshots/13_wireshark_detail_modbus_fc3_1024.png) | Wireshark — détail FC3 (`1024`) |
| 14 | [`14_wireshark_stats_trafic_normal.png`](screenshots/14_wireshark_stats_trafic_normal.png) | Wireshark — statistiques (`919` paquets) |
| 15 | [`15_scenario_b_execution_lecture_modbus.png`](screenshots/15_scenario_b_execution_lecture_modbus.png) | Scénario B — lecture registres `[47, 61]` |
| 16 | [`snort3_version_3_13_3_0.jpg`](screenshots/mitigation/snort3_version_3_13_3_0.jpg) | Version `Snort++ 3.13.3.0` |
| 17 | [`snort3_alerte_scenario_b.png`](screenshots/mitigation/snort3_alerte_scenario_b.png) | Détection Snort 3 (3 alertes `[1:1000001:1]`) |

---

> **Avertissement :** Usage éducatif uniquement, dans un laboratoire virtuel isolé.
