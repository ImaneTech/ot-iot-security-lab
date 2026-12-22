# Topologie du laboratoire isolé

> **Rappel obligatoire :** Le nom de famille (`[LASTNAME]`) doit apparaître dans le nom des VMs, leurs hostnames et le dashboard Node-RED.

## 1. Machines virtuelles

| Nom de la VM | Hostname | OS | Rôle | Adresse IP (isolée) | Masque / Réseau |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `[LASTNAME]-OT` | `[hostname-ot]` | Ubuntu `[VERSION]` | Système industriel (OpenPLC, Node-RED, Mosquitto, Snort optionnel) | `[IP_VM_OT]` | `[MASQUE / CIDR]` |
| `[LASTNAME]-TEST` | `[hostname-test]` | Ubuntu `[VERSION]` | Analyse Wireshark & scénario de test Modbus | `[IP_VM_TEST]` | `[MASQUE / CIDR]` |

## 2. Mode réseau de l'hyperviseur

- **Hyperviseur utilisé :** `[VirtualBox / VMware / autre]`
- **Type de réseau isolé :** `[Host-Only / Réseau interne]`
- **Nom du réseau virtuel :** `[NOM_RESEAU]`
- **Accès Internet :** `[Désactivé / Temporaire pour installation uniquement]`

## 3. Services et ports observés

| VM | Service | Protocole | Port | Rôle |
| :--- | :--- | :--- | :--- | :--- |
| `[LASTNAME]-OT` | OpenPLC | Modbus TCP | `[PORT_MODBUS]` | Échange automate / supervision |
| `[LASTNAME]-OT` | Mosquitto | MQTT | `[PORT_MQTT]` | Transport télémétrie IoT |
| `[LASTNAME]-OT` | Node-RED | HTTP | `[PORT_NODERED]` | Tableau de bord de supervision |
