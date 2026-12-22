# VM `[LASTNAME]-OT`

- **Rôle :** Machine virtuelle cible hébergeant le système industriel simulé et les communications OT/IoT.
- **Système :** Ubuntu `[VERSION]`
- **Hostname :** `[hostname-ot]` *(doit contenir `[LASTNAME]`)*
- **Ressources :** `[X vCPU]` / `[X Go RAM]` / `[X Go Disque]`

## Services hébergés
- OpenPLC (`openplc/`)
- Node-RED (`node-red/`)
- Mosquitto MQTT (`mosquitto/`)
- Snort *(optionnel)* (`snort/`)

> Ne placez **aucune** image de VM (`.vdi`, `.vmdk`, `.ova`) ni mot de passe dans ce dossier.
