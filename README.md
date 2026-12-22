# Projet OT/IoT Cybersecurity Lab — Cuve Industrielle Simulée

> **Auteur :** `[PRÉNOM] ZOUINE`  
> **Établissement :** ENSA El Jadida  
> **Année / Date :** `[DATE / ANNÉE ACADÉMIQUE]`  
> **Type de projet :** Projet académique individuel  
> **Dépôt :** Privé (laboratoire isolé uniquement)

---

## 1. Aperçu du projet (Overview)

Ce projet met en place un **environnement industriel simulé (OT/IoT)** dans un **laboratoire virtuel totalement isolé**. Il reproduit le fonctionnement d'une cuve industrielle équipée de :

- Capteurs simulés : **niveau** (`%`) et **température** (`°C`)
- Automate programmable simulé : **OpenPLC**
- Actionneurs simulés : **pompe** et **vanne de vidange**
- Supervision et interface : **Node-RED**
- Messagerie IoT : **Mosquitto (MQTT)**
- Protocole industriel : **Modbus TCP**
- Analyse réseau et détection : **Wireshark** et **Snort** *(optionnel)*

### Logique de contrôle simulée

- **Pompe ON** si `niveau < 30 %`
- **Pompe OFF** si `niveau > 90 %`
- **Alarme active** si `température > [X] °C`

### Scénario étudié

- **Accès Modbus TCP non autorisé** depuis la VM de test `ZOUINE-TEST` vers la VM cible `ZOUINE-OT`, dans le réseau isolé du laboratoire.

---

## 2. Diagramme d'architecture

```mermaid
flowchart LR
    subgraph ISO["Réseau Virtuel Isolé (Host-Only / Internal)"]
        direction LR

        subgraph OT["VM ZOUINE-OT (Ubuntu) — 192.168.56.10/24"]
            direction TB
            TANK["Cuve simulée (Niveau, Température, Pompe, Vanne)"]
            PLC["OpenPLC (Logique de contrôle)"]
            MQTT["Mosquitto (Broker MQTT)"]
            NR["Node-RED (Supervision / Dashboard)"]
            IDS["Snort (Optionnel — Détection IDS)"]

            TANK <-->|"Capteurs / Actionneurs"| PLC
            PLC <-->|"Modbus TCP ([PORT_MODBUS])"| NR
            NR <-->|"MQTT ([PORT_MQTT])"| MQTT
            IDS -.->|"Écoute passive"| PLC
        end

        subgraph TEST["VM ZOUINE-TEST (Ubuntu) — 192.168.56.20/24"]
            direction TB
            WS["Wireshark (Capture & Analyse)"]
            CLIENT["Client de test Modbus (Scénario isolé)"]
        end

        CLIENT -.->|"Accès Modbus non autorisé (scénario)"| PLC
        WS -.->|"Capture trafic (baseline / scénario)"| OT
    end
```

> *Schéma à adapter selon votre topologie finale dans [`docs/architecture.md`](docs/architecture.md).*

---

## 3. Prérequis (Requirements)

### Matériel & Virtualisation
- Hyperviseur : `[VirtualBox / VMware / autre]`
- Mémoire RAM recommandée : `[X Go]`
- Espace disque libre : `[X Go]`

### Machines virtuelles (Ubuntu)
| VM | Rôle | Système | Adresse IP (réseau isolé) |
| :--- | :--- | :--- | :--- |
| `ZOUINE-OT` | Cible OT/IoT (OpenPLC, Node-RED, Mosquitto, Snort optionnel) | Ubuntu `[VERSION]` | `192.168.56.10/24` (`ens34`) |
| `ZOUINE-TEST` | Machine de test et d'analyse (Wireshark, client Modbus) | Ubuntu `[VERSION]` | `192.168.56.20/24` (`ens34`) |

### Logiciels et outils
- **OpenPLC** `[VERSION]`
- **Node-RED** `[VERSION]`
- **Mosquitto (MQTT)** `[VERSION]`
- **Wireshark** `[VERSION]`
- **Snort** `[VERSION]` *(optionnel)*
- **Client Modbus TCP de test** `[NOM_OUTIL / VERSION]`

---

## 4. Installation

> *À compléter avec les étapes réellement suivies dans votre laboratoire.*

1. **Créer le réseau virtuel isolé** dans votre hyperviseur (sans accès Internet direct / mode réseau interne ou Host-Only).
2. **Configurer la VM `[LASTNAME]-OT`** : voir [`vm-ot/README.md`](vm-ot/README.md).
3. **Configurer la VM `[LASTNAME]-TEST`** : voir [`vm-test/README.md`](vm-test/README.md).
4. **Installer et préparer les services** sur `[LASTNAME]-OT` :
   - OpenPLC : `[LIEN / COMMANDE / NOTES]` — voir [`openplc/`](openplc/)
   - Node-RED : `[LIEN / COMMANDE / NOTES]` — voir [`node-red/`](node-red/)
   - Mosquitto : `[LIEN / COMMANDE / NOTES]` — voir [`mosquitto/`](mosquitto/)
   - Snort *(optionnel)* : `[LIEN / COMMANDE / NOTES]` — voir [`snort/`](snort/)
5. **Installer Wireshark** (et l'outil de test Modbus) sur `[LASTNAME]-TEST`.

---

## 5. Utilisation (How to Run)

> *À compléter avec vos commandes et vérifications exactes.*

1. **Démarrer le laboratoire isolé** (`[LASTNAME]-OT` et `[LASTNAME]-TEST`).
2. **Vérifier les services sur `[LASTNAME]-OT`** :
   - OpenPLC actif sur le port `[PORT_MODBUS]`
   - Mosquitto actif sur le port `[PORT_MQTT]`
   - Node-RED accessible sur `[URL_NODERED / PORT_NODERED]`
   - Snort *(si activé)* : `[COMMANDE_SNORT]`
3. **Observer le fonctionnement normal (baseline)** :
   - Vérifier la logique : pompe ON si niveau `< 30 %`, OFF si `> 90 %`, alarme si température `> [X] °C`.
   - Enregistrer une capture réseau dans `captures/baseline/`.
   - Ajouter les captures d'écran dans `screenshots/normal-operation/`.
4. **Exécuter le scénario (accès Modbus non autorisé)** :
   - Décrire la procédure exacte dans [`docs/scenario-unauthorized-modbus.md`](docs/scenario-unauthorized-modbus.md).
   - Enregistrer la capture dans `captures/attack-scenario/`.
   - Ajouter les preuves visuelles dans `screenshots/attack-scenario/`.

---

## 6. Résultats (Results)

> *Section volontairement vierge — à compléter après vos propres tests. Ne jamais inventer de résultats.*

| Scénario | Observation attendue | Résultat observé | Preuve (capture / screenshot) |
| :--- | :--- | :--- | :--- |
| Fonctionnement normal | `[À compléter]` | `[À compléter]` | `[LIEN_VERS_CAPTURE / IMAGE]` |
| Accès Modbus non autorisé | `[À compléter]` | `[À compléter]` | `[LIEN_VERS_CAPTURE / IMAGE]` |
| Détection / Mitigation | `[À compléter]` | `[À compléter]` | `[LIEN_VERS_CAPTURE / IMAGE]` |

---

## 7. Mesures de sécurité (Security Measures)

> *À détailler dans [`docs/security-measures.md`](docs/security-measures.md) après votre analyse.*

Exemples d'axes à évaluer et documenter :
- **Segmentation réseau** (isoler le réseau OT/Modbus)
- **Filtrage / Pare-feu** (restreindre l'accès au port `[PORT_MODBUS]` aux seules sources autorisées)
- **Authentification et chiffrement MQTT** (ne pas laisser le broker ouvert sans contrôle)
- **Surveillance et détection (IDS)** (règles Snort pour détecter les accès Modbus anormaux)
- **Durcissement des VMs** (mises à jour, comptes à moindre privilège, désactivation des services inutiles)

---

## 8. Structure du dépôt

```text
ot-iot-security-lab/
├── README.md
├── .gitignore
├── docs/          # Architecture, topologie, scénario, mesures de sécurité
├── vm-ot/         # Documentation de la VM [LASTNAME]-OT
├── vm-test/       # Documentation de la VM [LASTNAME]-TEST
├── openplc/       # Programmes et configs OpenPLC
├── node-red/      # Flows Node-RED (export JSON)
├── mosquitto/     # Exemple de configuration Mosquitto
├── snort/         # Règles et logs anonymisés Snort (optionnel)
├── captures/      # Captures Wireshark (baseline / attack-scenario)
├── screenshots/   # Captures d'écran classées par étape
└── report/        # Rapport académique final
```

---

## 9. Avertissement (Disclaimer)

> **Usage éducatif uniquement — Laboratoire isolé.**  
> Ce dépôt a été créé exclusivement dans le cadre d'un projet académique à **ENSA El Jadida**.  
> Tous les tests décrits doivent être réalisés **uniquement** dans un **environnement virtuel isolé**, sur des machines vous appartenant ou explicitement autorisées.  
> Toute utilisation contre des systèmes industriels, réseaux ou équipements sans autorisation préalable est **strictement interdite et illégale**.
