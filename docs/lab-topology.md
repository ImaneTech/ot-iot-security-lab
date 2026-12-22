# Topologie du laboratoire isolé

> **Rappel obligatoire :** Le nom de famille (`ZOUINE`) apparaît dans le nom des VMs, leurs hostnames, les utilisateurs et le dashboard Node-RED.

## 1. Machines virtuelles

| Nom de la VM | Hostname | Utilisateur | OS | Rôle | Interface | Adresse IP (isolée) | Réseau |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `ZOUINE-OT` | `ZOUINE-OT` | `zouine-ot` | Ubuntu `[VERSION]` | Système industriel (OpenPLC, Node-RED, Mosquitto, Snort optionnel) | `ens34` | `192.168.56.10/24` | `192.168.56.0/24` |
| `ZOUINE-TEST` | `ZOUINE-TEST` | `zouine-test` | Ubuntu `[VERSION]` | Analyse Wireshark & scénario de test Modbus | `ens34` | `192.168.56.20/24` | `192.168.56.0/24` |

## 2. Mode réseau de l'hyperviseur

- **Hyperviseur utilisé :** `[VirtualBox / VMware / autre]`
- **Configuration IP sur Ubuntu :** Netplan (`/etc/netplan/01-ot-lab.yaml`, `renderer: NetworkManager`, `dhcp4: no`, `chmod 600`)
- **Type de réseau isolé :** `[Host-Only / Réseau interne]`
- **Accès Internet :** `[Désactivé / Temporaire pour installation uniquement]`

## 3. Vérification de connectivité (ICMP)

| Source | Destination | Résultat | RTT (min / avg / max) | Preuve |
| :--- | :--- | :--- | :--- | :--- |
| `ZOUINE-OT` (`192.168.56.10`) | `ZOUINE-TEST` (`192.168.56.20`) | 4 envoyés, 4 reçus (`0%` perte) | `0.406 / 0.764 / 1.115 ms` | [`zouine-ot-ping-test.png`](../screenshots/architecture/zouine-ot-ping-test.png) |
| `ZOUINE-TEST` (`192.168.56.20`) | `ZOUINE-OT` (`192.168.56.10`) | 4 envoyés, 4 reçus (`0%` perte) | `0.545 / 0.703 / 0.887 ms` | [`zouine-test-ping-ot.png`](../screenshots/architecture/zouine-test-ping-ot.png) |

## 4. Preuves de configuration Netplan

- **`ZOUINE-OT` :** [`zouine-ot-netplan-config.png`](../screenshots/architecture/zouine-ot-netplan-config.png)
- **`ZOUINE-TEST` :** [`zouine-test-netplan-config.png`](../screenshots/architecture/zouine-test-netplan-config.png)

## 5. Services et ports observés

| VM | Service | Protocole | Port | Rôle |
| :--- | :--- | :--- | :--- | :--- |
| `ZOUINE-OT` | OpenPLC | Modbus TCP | `[PORT_MODBUS]` | Échange automate / supervision |
| `ZOUINE-OT` | Mosquitto | MQTT | `[PORT_MQTT]` | Transport télémétrie IoT |
| `ZOUINE-OT` | Node-RED | HTTP | `[PORT_NODERED]` | Tableau de bord de supervision |
