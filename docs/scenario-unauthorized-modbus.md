# Analyse réseau, vulnérabilités et scénario suspect

## 1. Analyse du trafic normal (Wireshark — Étape 2)

Documentez au moins **deux échanges** capturés en fonctionnement normal (`captures/baseline/`).

| # | IP Source | IP Destination | Protocole | Port | Rôle de l'échange |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `[IP_SOURCE_1]` | `[IP_DEST_1]` | `Modbus TCP` | `[PORT_MODBUS]` | `[À compléter]` |
| 2 | `[IP_SOURCE_2]` | `[IP_DEST_2]` | `MQTT` | `[PORT_MQTT]` | `[À compléter]` |

## 2. Vulnérabilités identifiées (Étape 3 — minimum 4)

| # | Vulnérabilité / Faiblesse | Impact potentiel | Preuve / Observation |
| :--- | :--- | :--- | :--- |
| 1 | `[À compléter]` | `[À compléter]` | `[À compléter]` |
| 2 | `[À compléter]` | `[À compléter]` | `[À compléter]` |
| 3 | `[À compléter]` | `[À compléter]` | `[À compléter]` |
| 4 | `[À compléter]` | `[À compléter]` | `[À compléter]` |

## 3. Scénario B — Accès Modbus non autorisé (Étape 4)

> **Cadre strict :** Ce scénario est exécuté uniquement entre `[LASTNAME]-TEST` et `[LASTNAME]-OT` dans un laboratoire isolé.

- **Source du test :** `[LASTNAME]-TEST` (`[IP_VM_TEST]`)
- **Cible :** `[LASTNAME]-OT` (`[IP_VM_OT]`), port `[PORT_MODBUS]`
- **Principe / outil utilisé :** `[À compléter]`
- **Ce qui a été observé dans Wireshark :** `[À compléter]`
- **Capture associée :** `captures/attack-scenario/[NOM_FICHIER].pcapng`
- **Captures d'écran associées :** `screenshots/attack-scenario/`

## 4. Détection avec Snort *(optionnel — Étape 5)*

Répondez aux 4 questions demandées :
1. **Quel trafic est détecté ?** `[À compléter]`
2. **Pourquoi est-il suspect ?** `[À compléter]`
3. **Quelle règle le détecte ?** `[À compléter — voir snort/rules/]`
4. **Quelle alerte obtient-on ?** `[À compléter]`
