# VM `ZOUINE-OT`

- **Rôle :** Machine virtuelle cible hébergeant le système industriel simulé et les communications OT/IoT.
- **Système :** Ubuntu `[VERSION]`
- **Hostname :** `ZOUINE-OT`
- **Utilisateur :** `zouine-ot`
- **Adresse IP (réseau isolé) :** `192.168.56.10/24` (interface `ens34`)
- **Ressources :** `[X vCPU]` / `[X Go RAM]` / `[X Go Disque]`

## Services hébergés
- OpenPLC (`openplc/`)
- Node-RED (`node-red/`)
- Mosquitto MQTT (`mosquitto/`)
- Snort *(optionnel)* (`snort/`)

## Preuves de configuration réseau
- Configuration Netplan : [`../screenshots/architecture/zouine-ot-netplan-config.png`](../screenshots/architecture/zouine-ot-netplan-config.png)
- Test `ping` vers `ZOUINE-TEST` (`192.168.56.20`) : [`../screenshots/architecture/zouine-ot-ping-test.png`](../screenshots/architecture/zouine-ot-ping-test.png) (4 paquets envoyés / 4 reçus, `0%` perte, RTT moy. `0.764 ms`)

> Ne placez **aucune** image de VM (`.vdi`, `.vmdk`, `.ova`) ni mot de passe dans ce dossier.
