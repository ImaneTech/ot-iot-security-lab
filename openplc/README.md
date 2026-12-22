# OpenPLC

Ce dossier contient les fichiers de l'automate programmable simulé (**OpenPLC**).

- **Sous-dossier `programs/` :** programme de contrôle (ex. fichier `.st` ou export OpenPLC).
- **Sous-dossier `config/` :** fichiers de configuration ou table d'adressage Modbus (sans mots de passe).

## Logique de la cuve à implémenter
- Niveau `< 30 %` → pompe **ON**
- Niveau `> 90 %` → pompe **OFF**
- Température `> [X] °C` → **alarme**

## Table d'adressage Modbus (à compléter)

| Variable | Type (Coil / Register) | Adresse | Rôle |
| :--- | :--- | :--- | :--- |
| Niveau | `[À compléter]` | `[ADDR]` | Mesure niveau cuve |
| Température | `[À compléter]` | `[ADDR]` | Mesure température |
| Pompe | `[À compléter]` | `[ADDR]` | Commande pompe |
| Vanne | `[À compléter]` | `[ADDR]` | Commande vidange |
| Alarme | `[À compléter]` | `[ADDR]` | État alarme température |
