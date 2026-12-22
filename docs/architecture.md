# Architecture du laboratoire OT / IoT

> **Étudiant :** `[FIRSTNAME LASTNAME]` — ENSA El Jadida (CCN – S5 | 2026–2027)  
> **Encadrante :** Pr. Nabila ZINE

## 1. Architecture initiale (avant sécurisation)

Décrivez ici les trois sous-parties de votre système :

- **Partie IoT :** Capteurs simulés / Node-RED → MQTT → Mosquitto Broker → Node-RED / Dashboard
- **Partie OT :** Procédé simulé (cuve) → OpenPLC → Modbus TCP → Supervision / Node-RED
- **Observation & détection :** Trafic OT / IoT → Wireshark (+ Snort optionnel)

```mermaid
flowchart LR
    TANK["Cuve simulée (Niveau, Température, Pompe, Vanne)"]
    PLC["OpenPLC ([LASTNAME]-OT)"]
    NR["Node-RED Dashboard ([LASTNAME])"]
    MQTT["Mosquitto Broker (MQTT)"]
    WS["Wireshark ([LASTNAME]-TEST)"]
    IDS["Snort (Optionnel)"]

    TANK <--> PLC
    PLC <-->|"Modbus TCP ([PORT_MODBUS])"| NR
    NR <-->|"MQTT ([PORT_MQTT])"| MQTT
    WS -.->|"Analyse trafic"| PLC
    IDS -.->|"Détection"| PLC
```

## 2. Logique du procédé de cuve

| Condition | Action attendue | Valeur / seuil choisi |
| :--- | :--- | :--- |
| Niveau `< 30 %` | Démarrer la pompe | `30 %` |
| Niveau `> 90 %` | Arrêter la pompe | `90 %` |
| Température `> seuil` | Déclencher une alarme | `[X] °C` |
| Vidange | Actionner la vanne | `[À compléter]` |

## 3. Comparaison Avant / Après

> *À compléter à l'étape 7 du projet.*

`Architecture initiale` → `Faiblesses identifiées` → `Trafic suspect (Scénario B)` → `Détection (Snort optionnel)` → `Architecture sécurisée`

| Élément | Avant (initial) | Après (sécurisé) |
| :--- | :--- | :--- |
| Segmentation réseau | `[À compléter]` | `[À compléter]` |
| Accès Modbus (port 502) | `[À compléter]` | `[À compléter]` |
| Communications MQTT | `[À compléter]` | `[À compléter]` |
| Détection / Journalisation | `[À compléter]` | `[À compléter]` |
