# Captures d'écran — Projet OT/IoT (`ZOUINE`)

Toutes les captures validées permettent d'identifier l'environnement personnel de l'étudiante (`ZOUINE-OT`, `ZOUINE-TEST`, `zouine-ot`, `zouine-test`, `Cuve_ZOUINE`, `Supervision Cuve — Imane ZOUINE`, `cuve/zouine/...`).

## 1. Captures principales validées (`01_`–`15_`)

| # | Fichier | VM / Source | Description |
| :---: | :--- | :--- | :--- |
| 01 | [`01_vm_ot_hostnamectl_ip.png`](01_vm_ot_hostnamectl_ip.png) | `ZOUINE-OT` | `hostnamectl && ip -br a` — Ubuntu 26.04.1 LTS (VMware), `ens34` `192.168.56.10/24`. |
| 02 | [`02_vm_test_hostnamectl_ip.png`](02_vm_test_hostnamectl_ip.png) | `ZOUINE-TEST` | `hostnamectl && ip -br a` — Ubuntu 26.04.1 LTS (VMware), `ens34` `192.168.56.20/24`. |
| 03 | [`03_vm_ot_netplan_config.png`](03_vm_ot_netplan_config.png) | `ZOUINE-OT` | Netplan `/etc/netplan/01-ot-lab.yaml` (`ens34`, `192.168.56.10/24`, `dhcp4: no`). |
| 04 | [`04_vm_test_netplan_config.png`](04_vm_test_netplan_config.png) | `ZOUINE-TEST` | Netplan `/etc/netplan/01-ot-lab.yaml` (`ens34`, `192.168.56.20/24`, `dhcp4: no`). |
| 05 | [`05_ping_ot_vers_test.png`](05_ping_ot_vers_test.png) | `ZOUINE-OT` | `ping -c 4 192.168.56.20` — 4/4 reçus, `0 %` perte, RTT moy. `0.764 ms`. |
| 06 | [`06_ping_test_vers_ot.png`](06_ping_test_vers_ot.png) | `ZOUINE-TEST` | `ping -c 4 192.168.56.10` — 4/4 reçus, `0 %` perte, RTT moy. `0.703 ms`. |
| 07 | [`07_services_mosquitto_nodered_actifs.png`](07_services_mosquitto_nodered_actifs.png) | `ZOUINE-OT` | Statut `active (running)` de `mosquitto.service` et `nodered.service`. |
| 08 | [`08_openplc_dashboard_running.png`](08_openplc_dashboard_running.png) | OpenPLC v3 | Tableau de bord `Running: Cuve_ZOUINE` et logs Modbus TCP port `502`. |
| 09 | [`09_openplc_monitoring_cuve_live.png`](09_openplc_monitoring_cuve_live.png) | OpenPLC v3 | Monitoring temps réel : `Niveau (%MW0) = 55`, `Temp (%MW1) = 29`, coils `%QX0.0..2`. |
| 10 | [`10_nodered_flow_cuve_zouine.png`](10_nodered_flow_cuve_zouine.png) | Node-RED | Flux complet : simulation 2 s, MQTT Pub/Sub, Modbus Write `1024`/`1025`, Read Coils `%QX0.0..2`. |
| 11 | [`11_nodered_dashboard_supervision_zouine.png`](11_nodered_dashboard_supervision_zouine.png) | Node-RED UI | Tableau de bord `Supervision Cuve — Imane ZOUINE` (jauges, états actionneurs, courbe). |
| 12 | [`12_wireshark_trafic_normal_mqtt_modbus.png`](12_wireshark_trafic_normal_mqtt_modbus.png) | Wireshark (`lo`) | Trafic normal filtré (`tcp.port == 1883 \|\| tcp.port == 502`) : MQTT + Modbus FC6/FC3/FC1. |
| 13 | [`13_wireshark_detail_modbus_fc3_1024.png`](13_wireshark_detail_modbus_fc3_1024.png) | Wireshark (`lo`) | Détail trame Modbus/TCP Frame 13 : FC3 (`Read Holding Registers`), réf. `1024`, longueur `1`. |
| 14 | [`14_wireshark_stats_trafic_normal.png`](14_wireshark_stats_trafic_normal.png) | Wireshark (`lo`) | Hiérarchie protocolaire `trafic_normal.pcapng` : **919 paquets** (60 MQTT, 670 Modbus/TCP, 189 TCP). |
| 15 | [`15_scenario_b_execution_lecture_modbus.png`](15_scenario_b_execution_lecture_modbus.png) | `ZOUINE-TEST` | Exécution `scenario_b_modbus.py` vers `192.168.56.10:502` → registres lus **`[47, 61]`**. |

## 2. Captures complémentaires (`annexes/`)

| Fichier | Étape / Description |
| :--- | :--- |
| `annexe_01_nodered_install_en_cours.png` | Installation Node-RED en cours sur `ZOUINE-OT`. |
| `annexe_02_nodered_install_terminee.png` | Fin d'installation Node-RED (`settings.js`). |
| `annexe_03_openplc_compilation_reussie.png` | Compilation réussie d'OpenPLC v3. |
| `annexe_04_openplc_service_active.png` | Service `openplc.service` actif (`active (running)`). |
| `annexe_05_openplc_logs_https_8443.png` | Logs `openplc.service` (serveur Flask HTTPS `:8443`). |
| `annexe_06_nodered_service_detail.png` | Détail du statut `nodered.service`. |
| `annexe_07_mosquitto_service_detail.png` | Détail du statut `mosquitto.service`. |
| `annexe_08_openplc_page_programs.png` | Page `Programs` d'OpenPLC v3 avant import. |
| `annexe_09_openplc_upload_cuve_zouine_st.png` | Sélection du fichier `cuve_zouine.st` (822 octets). |
| `annexe_10_openplc_dashboard_stopped.png` | OpenPLC v3 `Stopped: Cuve_ZOUINE` avant lancement. |
| `annexe_11_openplc_runtime_logs_port_502.png` | Runtime Logs OpenPLC (port Modbus `502`, Snap7, ENIP `44818`). |
| `annexe_12_openplc_monitoring_initial_zero.png` | Monitoring OpenPLC à l'état initial (`0` / `0`). |
| `annexe_13_nodered_npm_install_dashboard_modbus.png` | Installation `node-red-dashboard` et `node-red-contrib-modbus`. |
| `annexe_14_openplc_sidebar_running_crop.png` | Capture recadrée du menu latéral OpenPLC (`Status: Running`). |
| `annexe_15_nodered_menu_import.png` | Menu `Import` de Node-RED. |
| `annexe_16_nodered_import_flows_zouine_json.png` | Sélection du fichier `flows_zouine.json` (9,0 Ko). |
| `annexe_17_wireshark_erreur_permissions_note.png` | Message de permissions Wireshark (note de dépannage). |
| `annexe_18_wireshark_stats_trafic_normal_complet.png` | Tableau complet des statistiques Wireshark (colonnes PDUs / End Bytes). |
| `annexe_19_scenario_b_tcpdump_ecoute_ens34.png` | Démarrage de `tcpdump -i ens34 tcp port 502`. |
| `annexe_20_scenario_b_tcpdump_10_paquets.png` | Fin de capture `tcpdump` : **10 paquets capturés, 0 perdu**. |
| `annexe_21_export_remise_ot_etape1.png` | Préparation de `~/remise_ot` (première passe). |
| `annexe_22_export_remise_test_etape1.png` | Préparation de `~/remise_test` (première passe). |
| `annexe_23_wireshark_ouvrir_scenario_b_pcapng.png` | Boîte d'ouverture de `scenario_b_modbus.pcapng` dans Wireshark. |
| `annexe_24_export_remise_ot_final.png` | Dossier `~/remise_ot` complet avec `01-ot-lab.yaml` et `trafic_normal.pcapng`. |
| `annexe_25_export_remise_test_final.png` | Dossier `~/remise_test` complet avec `01-ot-lab.yaml`. |
| `annexe_26_transfert_http_remise_test_zip.png` | Log transfert local HTTP de `remise_test_ZOUINE.zip`. |
| `annexe_27_transfert_http_remise_ot_zip.png` | Log transfert local HTTP de `remise_ot_ZOUINE.zip`. |

## 3. Détection IDS — Snort 3 (`mitigation/`)

| Fichier | VM / Utilisateur | Description |
| :--- | :--- | :--- |
| [`mitigation/snort3_version_3_13_3_0.jpg`](mitigation/snort3_version_3_13_3_0.jpg) | `zouine-test@ZOUINE-TEST` | Vérification de la version installée : `Snort++ 3.13.3.0` (`DAQ 3.0.29.0`, `libpcap 1.10.6`). |
| [`mitigation/snort3_alerte_scenario_b.png`](mitigation/snort3_alerte_scenario_b.png) | `zouine-test@ZOUINE-TEST` | Détection en direct du Scénario B sur `ens34` : 3 alertes `[1:1000001:1]` (`192.168.56.20:56814 -> 192.168.56.10:502`), 11 paquets analysés (`743` octets). |
