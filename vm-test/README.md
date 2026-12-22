# VM `[LASTNAME]-TEST`

- **Rôle :** Machine virtuelle dédiée à l'analyse du trafic réseau et au scénario de test (accès Modbus non autorisé).
- **Système :** Ubuntu `[VERSION]`
- **Hostname :** `[hostname-test]` *(doit contenir `[LASTNAME]`)*
- **Ressources :** `[X vCPU]` / `[X Go RAM]` / `[X Go Disque]`

## Outils installés
- Wireshark
- Client Modbus TCP de test : `[NOM_OUTIL / VERSION]`
- Snort *(si exécuté depuis cette VM)*

> Ne placez **aucune** image de VM (`.vdi`, `.vmdk`, `.ova`) ni mot de passe dans ce dossier.
