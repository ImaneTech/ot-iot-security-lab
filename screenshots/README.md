# Captures d'écran

> **Exigence de l'énoncé :** toutes les captures d'écran du rapport doivent permettre d'identifier clairement votre environnement (`ZOUINE` visible dans les noms de VM, hostnames, utilisateurs ou dashboard Node-RED).

- **`architecture/` :** topologie, configuration réseau Netplan et tests de connectivité entre `ZOUINE-OT` et `ZOUINE-TEST`.
- **`normal-operation/` :** dashboard Node-RED, logique OpenPLC, flux Wireshark normaux.
- **`attack-scenario/` :** exécution du scénario d'accès Modbus non autorisé et preuve Wireshark.
- **`mitigation/` :** alertes Snort *(si réalisé)* et vérifications après sécurisation.

## Index des captures disponibles

### `architecture/`

| Fichier | VM / Utilisateur | Description |
| :--- | :--- | :--- |
| [`zouine-ot-netplan-config.png`](architecture/zouine-ot-netplan-config.png) | `zouine-ot@ZOUINE-OT` | Configuration Netplan (`/etc/netplan/01-ot-lab.yaml`) : `ens34`, IP statique `192.168.56.10/24`, `dhcp4: no`, `chmod 600` et `netplan apply`. |
| [`zouine-test-netplan-config.png`](architecture/zouine-test-netplan-config.png) | `zouine-test@ZOUINE-TEST` | Configuration Netplan (`/etc/netplan/01-ot-lab.yaml`) : `ens34`, IP statique `192.168.56.20/24`, `dhcp4: no`, `chmod 600` et `netplan apply`. |
| [`zouine-ot-ping-test.png`](architecture/zouine-ot-ping-test.png) | `zouine-ot@ZOUINE-OT` | Test `ping -c 4 192.168.56.20` réussi : 4/4 paquets reçus, `0%` perte, RTT moy. `0.764 ms`. |
| [`zouine-test-ping-ot.png`](architecture/zouine-test-ping-ot.png) | `zouine-test@ZOUINE-TEST` | Test `ping -c 4 192.168.56.10` réussi : 4/4 paquets reçus, `0%` perte, RTT moy. `0.703 ms`. |
