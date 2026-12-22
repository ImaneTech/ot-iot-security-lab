# VM `ZOUINE-TEST`

- **Rôle :** Machine virtuelle dédiée à l'analyse du trafic réseau et au scénario de test (accès Modbus non autorisé).
- **Système :** Ubuntu `[VERSION]`
- **Hostname :** `ZOUINE-TEST`
- **Utilisateur :** `zouine-test`
- **Adresse IP (réseau isolé) :** `192.168.56.20/24` (interface `ens34`)
- **Ressources :** `[X vCPU]` / `[X Go RAM]` / `[X Go Disque]`

## Outils installés
- Wireshark
- Client Modbus TCP de test : `[NOM_OUTIL / VERSION]`
- Snort *(si exécuté depuis cette VM)*

## Preuves de configuration réseau
- Configuration Netplan : [`../screenshots/architecture/zouine-test-netplan-config.png`](../screenshots/architecture/zouine-test-netplan-config.png)
- Test `ping` vers `ZOUINE-OT` (`192.168.56.10`) : [`../screenshots/architecture/zouine-test-ping-ot.png`](../screenshots/architecture/zouine-test-ping-ot.png) (4 paquets envoyés / 4 reçus, `0%` perte, RTT moy. `0.703 ms`)

> Ne placez **aucune** image de VM (`.vdi`, `.vmdk`, `.ova`) ni mot de passe dans ce dossier.
