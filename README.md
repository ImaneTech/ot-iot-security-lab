# ZOUINE_Imane_Projet_OT_IoT — Sécurité d'une Cuve Industrielle Simulée (OT/IoT)

> **Étudiante :** Imane ZOUINE  
> **Filière / Semestre :** CCN — S5 (2026–2027)  
> **Établissement :** ENSA El Jadida  
> **Encadrante :** Pr. Nabila ZINE  
> **Dépôt :** **Privé** (jusqu'à évaluation) — laboratoire virtuel isolé uniquement

---

## 1. Architecture initiale et topologie réseau

Ce projet académique individuel simule le fonctionnement et l'analyse de sécurité d'une **cuve industrielle** dans un **réseau virtuel isolé VMware Host-Only (`192.168.56.0/24`)** composé de deux machines virtuelles Ubuntu 26.04.1 LTS Desktop :

| VM | Utilisateur | Interface isolée (`ens34`) | Rôle et services |
| :--- | :--- | :--- | :--- |
| `ZOUINE-OT` | `zouine-ot` | `192.168.56.10/24` | OpenPLC v3 (`:502`, web `:8080`), Node-RED (`:1880`), Mosquitto (`:1883`), Wireshark, `tcpdump` |
| `ZOUINE-TEST` | `zouine-test` | `192.168.56.20/24` | Wireshark, client Python `pymodbus` (`scenario_b_modbus.py`) |

```mermaid
flowchart LR
    subgraph LAB["Réseau Virtuel Isolé VMware (ens34 — 192.168.56.0/24)"]
        direction LR

        subgraph OT["VM ZOUINE-OT — 192.168.56.10/24"]
            direction TB
            PLC["OpenPLC v3\ncuve_zouine.st\nModbus TCP :502"]
            NR["Node-RED\nSupervision Cuve — Imane ZOUINE\nHTTP :1880"]
            MQTT["Mosquitto\nBroker MQTT :1883"]
            WS_OT["Wireshark / tcpdump"]

            NR <-->|"Modbus TCP (502)\n%MW0/%MW1 & %QX0.0..2"| PLC
            NR <-->|"MQTT (1883)\ncuve/zouine/#"| MQTT
            WS_OT -.->|"Capture passive"| PLC
        end

        subgraph TEST["VM ZOUINE-TEST — 192.168.56.20/24"]
            direction TB
            PY["Python (pymodbus)\nscenario_b_modbus.py"]
            WS_TEST["Wireshark"]
        end

        PY -->|"Scénario B : lecture FC3\n192.168.56.10:502"| PLC
    end
```

### Preuves d'identification des VMs et de connectivité isolée

![Identification et IP de ZOUINE-OT](screenshots/01_vm_ot_hostnamectl_ip.png)

![Identification et IP de ZOUINE-TEST](screenshots/02_vm_test_hostnamectl_ip.png)

![Configuration Netplan ZOUINE-OT](screenshots/03_vm_ot_netplan_config.png)

![Configuration Netplan ZOUINE-TEST](screenshots/04_vm_test_netplan_config.png)

![Ping de ZOUINE-OT vers ZOUINE-TEST](screenshots/05_ping_ot_vers_test.png)

![Ping de ZOUINE-TEST vers ZOUINE-OT](screenshots/06_ping_test_vers_ot.png)

*Les tests `ping -c 4` confirment une connectivité bidirectionnelle isolée avec `0 %` de perte (`0.764 ms` RTT moyen de OT vers TEST, `0.703 ms` de TEST vers OT).*

---

## 2. Services et procédé OpenPLC (`cuve_zouine.st`)

Le programme Structured Text (`cuve_zouine.st`) pilote la cuve à partir de deux registres mémoire **`%MW0`** et **`%MW1`** (adresses Modbus `1024` et `1025`) :

| Variable | Type / Adresse | Règle de pilotage |
| :--- | :--- | :--- |
| `Niveau` | `INT` — `%MW0` (Modbus `1024`) | Capteur de niveau simulé (`%`) |
| `Temp` | `INT` — `%MW1` (Modbus `1025`) | Capteur de température simulé (`°C`) |
| `Pompe` | `BOOL` — `%QX0.0` | **ON** si `Niveau < 30 %` ; **OFF** si `Niveau > 90 %` (hystérésis) |
| `Vanne_Vidange` | `BOOL` — `%QX0.1` | **ON** si `Niveau >= 95 %` ; **OFF** si `Niveau <= 70 %` |
| `Alarme_Temp` | `BOOL` — `%QX0.2` | Active si `Temp > 60 °C` |

![Services Mosquitto et Node-RED actifs](screenshots/07_services_mosquitto_nodered_actifs.png)

![Dashboard OpenPLC Running Cuve_ZOUINE](screenshots/08_openplc_dashboard_running.png)

*Dans les journaux d'exécution d'OpenPLC v3, on observe l'ouverture simultanée du serveur **Modbus/TCP (`:502`)**, mais aussi d'autres protocoles industriels actifs par défaut : **EtherNet/IP (`enip:44818`)** et **Siemens S7 (`Snap7`)**.*

![Monitoring temps réel OpenPLC](screenshots/09_openplc_monitoring_cuve_live.png)

---

## 3. Supervision Node-RED et échanges MQTT / Modbus

Le flux Node-RED (`node-red/flows_zouine.json` — JSON standard sans commentaires) simule toutes les 2 secondes le niveau et la température, publie les mesures en MQTT (`cuve/zouine/niveau`, `cuve/zouine/temperature`), écrit les registres `%MW0` / `%MW1` en Modbus (`1024` / `1025`) et lit les sorties `%QX0.0..2` pour alimenter le tableau de bord **`Supervision Cuve — Imane ZOUINE`**.

![Flux Node-RED Cuve Industrielle](screenshots/10_nodered_flow_cuve_zouine.png)

![Dashboard Node-RED Supervision Cuve — Imane ZOUINE](screenshots/11_nodered_dashboard_supervision_zouine.png)

---

## 4. Analyse Wireshark du trafic normal (`lo`)

Capture effectuée sur l'interface loopback `lo` (`captures/trafic_normal.pcapng`) avec le filtre d'affichage Wireshark `tcp.port == 1883 || tcp.port == 502`.

| Protocole | Paquets | Part (`%`) | Octets | Détail |
| :--- | :---: | :---: | :---: | :--- |
| **Total (Frame)** | **919** | **100,0 %** | **69 790** | Trafic normal capturé |
| **Modbus/TCP** | **670** | **72,9 %** | 7 546 (2 856 Modbus) | Écritures FC6 et lectures FC3/FC1 |
| **MQTT** | **60** | **6,5 %** | 1 590 | Publications `cuve/zouine/niveau` & `temperature` |
| **TCP** | **189** | — | — | Paquets de contrôle (ACK) |

![Trafic normal Wireshark MQTT et Modbus](screenshots/12_wireshark_trafic_normal_mqtt_modbus.png)

![Détail trame Modbus/TCP FC3 référence 1024](screenshots/13_wireshark_detail_modbus_fc3_1024.png)

![Protocol Hierarchy Statistics trafic_normal.pcapng](screenshots/14_wireshark_stats_trafic_normal.png)

---

## 5. Vulnérabilités identifiées

| # | Vulnérabilité | Preuve observée | Impact | Correctif recommandé |
| :---: | :--- | :--- | :--- | :--- |
| 1 | **Absence d'authentification Modbus/TCP (`:502`)** | Scénario B : lecture directe des registres `[47, 61]` depuis `ZOUINE-TEST` | Espionnage ou modification non autorisée du procédé | Filtrage IP strict (liste blanche), passerelle/proxy applicatif, VLAN OT isolé |
| 2 | **Trafic OT et IoT en clair** | Wireshark `lo` : charges utiles MQTT et trames Modbus lisibles en clair | Interception et altération (MitM) des mesures et commandes | MQTT sur **TLS (`8883`)**, tunnel VPN/IPsec pour Modbus inter-zones |
| 3 | **Absence de segmentation réseau** | `ZOUINE-TEST` (`192.168.56.20`) atteint directement `192.168.56.10:502` | Propagation latérale facile vers l'automate | Architecture segmentée **IT / DMZ industrielle / OT / IoT** avec pare-feu |
| 4 | **Broker MQTT non authentifié** | `listener 1883 0.0.0.0` et `allow_anonymous true` | Publication/souscription libre sur `cuve/zouine/#` | Désactiver l'accès anonyme, comptes + **ACL** par topic + TLS |
| 5 | **Services industriels supplémentaires exposés (`enip:44818`, `Snap7`)** | Journaux OpenPLC v3 (`08_openplc_dashboard_running.png`) | Surface d'attaque inutilement élargie | Désactiver les protocoles inutilisés et bloquer les ports par pare-feu |

---

## 6. Scénario B — Accès Modbus non autorisé (laboratoire isolé)

Depuis **`ZOUINE-TEST` (`192.168.56.20`)**, le script `scenario_b_modbus.py` réalise une **lecture Modbus/TCP non autorisée (FC3)** sur **`ZOUINE-OT` (`192.168.56.10:502`)** des registres `%MW0` (`Niveau`) et `%MW1` (`Temp`).

- **Résultat du script :** registres lus **`[47, 61]`** (`Niveau = 47 %`, `Temp = 61 °C`).
- **Capture `tcpdump` sur `ens34` (`scenario_b_modbus.pcapng`) :** **10 paquets capturés, 0 perdu** (poignée de main TCP 3-way + requête/réponse Modbus FC3 + fermeture FIN).

![Exécution du Scénario B depuis ZOUINE-TEST](screenshots/15_scenario_b_execution_lecture_modbus.png)

![Capture tcpdump 10 paquets sur ens34](screenshots/annexes/annexe_20_scenario_b_tcpdump_10_paquets.png)

---

## 7. Note sur Snort

L'intégration de **Snort** était **facultative** dans l'énoncé du projet. Lors des essais sur **Ubuntu 26.04.1 LTS**, le paquet `snort` n'est pas disponible dans les dépôts `apt` par défaut. La détection/surveillance réseau a donc été réalisée avec **Wireshark** et **`tcpdump`**.

---

## 8. Architecture cible sécurisée (IT / DMZ / OT / IoT)

```mermaid
flowchart TB
    IT["Zone IT\nPostes d'administration & supervision"]
    DMZ["DMZ Industrielle\nPare-feu · Bastion · Broker MQTT TLS (8883) · Collecte logs/IDS"]
    OT["Zone OT (isolée)\nOpenPLC (Modbus :502 filtré) · Supervision locale"]
    IOT["Zone IoT\nCapteurs niveau/température (LoRaWAN AES-128)"]

    IT -->|"HTTPS / SSH via Bastion"| DMZ
    DMZ -->|"Flux strictement filtrés\n(liste blanche IP/ports)"| OT
    IOT -->|"Passerelle LoRaWAN → TLS"| DMZ
```

### Justification du choix LoRaWAN (vs NB-IoT / Wi-SUN)

- **LoRaWAN** : idéal pour des capteurs de cuve autonomes sur site industriel — **très faible consommation**, **longue portée**, **chiffrement natif AES-128** (`NwkSKey` / `AppSKey`), réseau **privé maîtrisé** sans dépendance opérateur télécom.
- **NB-IoT** : couverture cellulaire étendue mais dépendance à un opérateur tiers, coûts d'abonnement récurrents et moindre maîtrise de la surface réseau.
- **Wi-SUN** : performant en réseau maillé (*mesh*) haute densité (smart grid), mais plus complexe et surdimensionné pour un petit nombre de capteurs industriels isolés.

### Synthèse avant / après

| Critère | Avant (labo initial) | Après (architecture cible) |
| :--- | :--- | :--- |
| Réseau | Plat (`192.168.56.0/24`), accès direct | Segmenté **IT / DMZ / OT / IoT** avec pare-feu |
| Modbus (`:502`) | Ouvert à tout le sous-réseau | Liste blanche stricte, services inutiles (`enip`, `Snap7`) coupés |
| MQTT | Port `1883` en clair, anonyme | Port `8883` **TLS**, authentification et **ACL** |
| Capteurs distants | Simulés sur la même VM | Réseau **LoRaWAN** chiffré AES-128 relié à la DMZ |
| Supervision | Node-RED HTTP local | Accès authentifié via DMZ / bastion et journalisation centralisée |

---

## 9. Avertissement académique

> **Usage éducatif uniquement — Laboratoire virtuel isolé.**  
> Ce dépôt a été réalisé dans le cadre d'un projet académique à **ENSA El Jadida** (2026–2027).  
> Le script `scenario_b_modbus.py` et l'ensemble des tests ont été exécutés exclusivement entre deux machines virtuelles isolées appartenant à l'étudiante. Toute utilisation sur des équipements industriels ou réseaux sans autorisation préalable est strictement interdite.
