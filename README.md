# OT/IoT Security Lab — Cuve Industrielle Simulée

Simulation d’une architecture industrielle OT/IoT en laboratoire virtuel isolé (`OpenPLC`, `Node-RED`, `Mosquitto`, `Modbus TCP`, `Wireshark`, `Snort++ 3.13.3.0`) avec analyse de trafic normal, scénario d’accès Modbus non autorisé et détection IDS.

---

## 1. Architecture du laboratoire isolé

```mermaid
flowchart LR
    subgraph ISO["🌐 Réseau isolé — 192.168.56.0/24 (ens34)"]
        direction LR

        subgraph TEST["🧪 ZOUINE-TEST (192.168.56.20/24)"]
            direction TB
            SC["⚠️ scenario_b_modbus.py\n(Lecture FC3)"]
            IDS["🛡️ Snort++ 3.13.3.0\n(IDS passif)"]
        end

        subgraph OT["🏭 ZOUINE-OT (192.168.56.10/24)"]
            direction TB
            PLC["⚙️ OpenPLC v3\nModbus TCP :502"]
            NR["📊 Node-RED\nSupervision UI"]
            MQTT["📡 Mosquitto\nMQTT :1883"]
            NR <-->|"127.0.0.1:502"| PLC
            NR <-->|"127.0.0.1:1883"| MQTT
        end

        SC -.->|"🚨 Accès non autorisé :502"| PLC
        IDS -.->|"👁️ Écoute ens34"| OT
    end

    classDef plc fill:#1d4ed8,stroke:#93c5fd,stroke-width:2px,color:#ffffff
    classDef nodered fill:#0f766e,stroke:#5eead4,stroke-width:2px,color:#ffffff
    classDef mqtt fill:#6d28d9,stroke:#c4b5fd,stroke-width:2px,color:#ffffff
    classDef attack fill:#b91c1c,stroke:#fca5a5,stroke-width:2px,color:#ffffff
    classDef ids fill:#15803d,stroke:#86efac,stroke-width:2px,color:#ffffff

    class PLC plc
    class NR nodered
    class MQTT mqtt
    class SC attack
    class IDS ids

    style ISO fill:#1e293b,stroke:#64748b,stroke-width:2px,color:#f8fafc
    style OT fill:#0f172a,stroke:#38bdf8,stroke-width:2px,color:#e0f2fe
    style TEST fill:#0f172a,stroke:#f59e0b,stroke-width:2px,color:#fef3c7

    linkStyle 0 stroke:#38bdf8,stroke-width:2px
    linkStyle 1 stroke:#a78bfa,stroke-width:2px
    linkStyle 2 stroke:#f87171,stroke-width:2.5px,stroke-dasharray:6 4
    linkStyle 3 stroke:#4ade80,stroke-width:2px,stroke-dasharray:4 4
```

| VM | Hostname | Utilisateur | OS | Interface | IP |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `ZOUINE-OT` | `ZOUINE-OT` | `zouine-ot` | Ubuntu 26.04.1 LTS (VMware) | `ens34` | `192.168.56.10/24` |
| `ZOUINE-TEST` | `ZOUINE-TEST` | `zouine-test` | Ubuntu 26.04.1 LTS (VMware) | `ens34` | `192.168.56.20/24` |

---

## 2. Logique de régulation de la cuve (OpenPLC)

```mermaid
flowchart TD
    S1["💧 Capteur Niveau\n%MW0 (1024)"]
    S2["🌡️ Capteur Température\n%MW1 (1025)"]

    S1 --> C1{"Niveau < 30 % ?"}
    C1 -->|"Oui"| P_ON["🟢 Pompe ON\n(%QX0.0 = TRUE)"]
    C1 -->|"Non"| C2{"Niveau > 90 % ?"}
    C2 -->|"Oui"| P_OFF["🔴 Pompe OFF\n(%QX0.0 = FALSE)"]
    C2 -->|"Non"| P_KEEP["⏸️ Maintien état pompe"]

    S1 --> C3{"Niveau >= 95 % ?"}
    C3 -->|"Oui"| V_ON["🚰 Vanne OUVERTE\n(%QX0.1 = TRUE)"]
    C3 -->|"Non"| C4{"Niveau <= 70 % ?"}
    C4 -->|"Oui"| V_OFF["🔒 Vanne FERMÉE\n(%QX0.1 = FALSE)"]

    S2 --> C5{"Temp > 60 °C ?"}
    C5 -->|"Oui"| A_ON["🚨 Alarme ACTIVE\n(%QX0.2 = TRUE)"]
    C5 -->|"Non"| A_OFF["✅ Température OK\n(%QX0.2 = FALSE)"]

    classDef sensor fill:#1d4ed8,stroke:#93c5fd,stroke-width:2px,color:#ffffff
    classDef cond fill:#b45309,stroke:#fcd34d,stroke-width:2px,color:#ffffff
    classDef ok fill:#15803d,stroke:#86efac,stroke-width:2px,color:#ffffff
    classDef warn fill:#b91c1c,stroke:#fca5a5,stroke-width:2px,color:#ffffff
    classDef neutral fill:#334155,stroke:#94a3b8,stroke-width:2px,color:#f8fafc

    class S1,S2 sensor
    class C1,C2,C3,C4,C5 cond
    class P_ON,V_OFF,A_OFF ok
    class P_OFF,V_ON,A_ON warn
    class P_KEEP neutral
```

---

## 3. Scénario B & détection Snort++ 3.13.3.0

```mermaid
sequenceDiagram
    autonumber
    participant NR as 📊 Node-RED (127.0.0.1)
    participant PLC as ⚙️ OpenPLC :502
    participant TEST as ⚠️ ZOUINE-TEST (192.168.56.20)
    participant IDS as 🛡️ Snort++ 3.13.3.0

    Note over NR,PLC: ✅ Trafic normal (lo) — 919 paquets capturés
    NR->>PLC: Modbus Write / Read (%MW0, %MW1, Coils)
    PLC-->>NR: États Pompe, Vanne, Alarme

    Note over TEST,IDS: 🚨 Scénario B (ens34) — Accès non autorisé
    TEST->>PLC: TCP SYN -> 192.168.56.10:502
    PLC-->>TEST: TCP SYN-ACK
    TEST->>PLC: Modbus FC3 Read Holding Registers (1024, count=2)
    IDS-->>IDS: ⚡ Match sid:1000001 (3 alertes générées)
    PLC-->>TEST: Réponse registres [47, 61]
    Note over TEST,PLC: 10 paquets TCP/Modbus capturés — 0 perdu
```

### Résultats clés

| Étape | Observation |
| :--- | :--- |
| **Connectivité ICMP** | `ZOUINE-OT` ↔ `ZOUINE-TEST` : 4/4 reçus, `0 %` perte (`0.764 ms` / `0.703 ms`) |
| **Trafic normal (`lo`)** | **919 paquets** (`670` Modbus/TCP, `60` MQTT, `189` TCP) |
| **Scénario B (`ens34`)** | Lecture **FC3** sans authentification : registres **`[47, 61]`** (`10` paquets) |
| **Détection Snort 3** | **3 alertes `[1:1000001:1]`** (`Priority: 0`), `11` paquets analysés (`743` octets) |

### Règle Snort 3 — [`snort/rules/ot_zouine.rules`](snort/rules/ot_zouine.rules)

```snort
alert tcp 192.168.56.20 any -> 192.168.56.10 502 ( msg:"ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST"; flow:to_server,established; sid:1000001; rev:1; )
```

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

## 4. Architecture sécurisée proposée

```mermaid
flowchart LR
    IT["🏢 Zone IT\nBureautique"]
    PF1["🔥 PF 1\nFiltrage"]
    DMZ["🛡️ DMZ Industrielle\nMQTT TLS :8883 · Bastion · Logs"]
    PF2["🔥 PF 2\n:502 strict"]
    OT["🏭 Zone OT\nOpenPLC · Node-RED"]
    PF3["🔥 PF 3\nFiltrage"]
    IOT["📡 Zone IoT\nCapteurs LoRaWAN"]

    VPN["🔐 VPN + MFA"] -.-> IT
    LOG["📋 Journaux & IDS"] -.-> DMZ
    BKP["💾 Sauvegardes"] -.-> OT

    IT <--> PF1 <--> DMZ <--> PF2 <--> OT <--> PF3 <--> IOT

    classDef it fill:#1d4ed8,stroke:#93c5fd,stroke-width:2px,color:#ffffff
    classDef dmz fill:#6d28d9,stroke:#c4b5fd,stroke-width:2px,color:#ffffff
    classDef ot fill:#c2410c,stroke:#fdba74,stroke-width:2px,color:#ffffff
    classDef iot fill:#15803d,stroke:#86efac,stroke-width:2px,color:#ffffff
    classDef fw fill:#b91c1c,stroke:#fca5a5,stroke-width:2px,color:#ffffff
    classDef sec fill:#334155,stroke:#94a3b8,stroke-width:2px,color:#f8fafc

    class IT it
    class DMZ dmz
    class OT ot
    class IOT iot
    class PF1,PF2,PF3 fw
    class VPN,LOG,BKP sec
```

| Faiblesse initiale | Mesure recommandée |
| :--- | :--- |
| Réseau plat | Segmentation IT / DMZ / OT / IoT (VLAN dédiés) |
| Modbus TCP sans authentification | Filtrage pare-feu strict sur le port `502` |
| Flux MQTT en clair et anonyme | Désactivation d’`allow_anonymous`, ACL et TLS (`:8883`) |
| Accès distant non protégé | Bastion en DMZ avec VPN + MFA |
| Absence de supervision centralisée | Journalisation centralisée et sonde IDS dédiée |
| Connectivité capteurs distants | **LoRaWAN** (longue portée, faible conso, AES-128) |

---

## 5. Structure du dépôt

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

## 6. Captures principales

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
