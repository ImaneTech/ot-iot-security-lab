# Analyse réseau, vulnérabilités et scénario suspect

## 1. Analyse du trafic normal (Wireshark — Étape 2)

Documentez au moins **deux échanges** capturés en fonctionnement normal (`captures/baseline/`).

| # | IP Source | IP Destination | Protocole | Port | Rôle de l'échange |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `127.0.0.1` | `127.0.0.1` | `Modbus TCP` | `502` | Échange supervision Node-RED / OpenPLC (`lo`) |
| 2 | `127.0.0.1` | `127.0.0.1` | `MQTT` | `1883` | Publication/souscription mesures cuve (`lo`) |

## 2. Vulnérabilités identifiées (Étape 3 — minimum 4)

| # | Vulnérabilité / Faiblesse | Impact potentiel | Preuve / Observation |
| :--- | :--- | :--- | :--- |
| 1 | `[À compléter]` | `[À compléter]` | `[À compléter]` |
| 2 | `[À compléter]` | `[À compléter]` | `[À compléter]` |
| 3 | `[À compléter]` | `[À compléter]` | `[À compléter]` |
| 4 | `[À compléter]` | `[À compléter]` | `[À compléter]` |

## 3. Scénario B — Accès Modbus non autorisé (Étape 4)

> **Cadre strict :** Ce scénario est exécuté uniquement entre `ZOUINE-TEST` et `ZOUINE-OT` dans un laboratoire isolé.

- **Source du test :** `ZOUINE-TEST` (`192.168.56.20`)
- **Cible :** `ZOUINE-OT` (`192.168.56.10`), port `502`
- **Principe / outil utilisé :** script Python `pymodbus` (`scenario_b_modbus.py`) lisant `%MW0` et `%MW1` via FC3
- **Ce qui a été observé dans Wireshark :** connexion TCP et échange Modbus TCP depuis une source non prévue (`192.168.56.20` → `192.168.56.10:502`)
- **Capture associée :** `remise_ot/scenario_b_modbus.pcapng`

## 4. Détection avec Snort 3 (Étape 5 — réalisée)

Détection réalisée avec **`Snort++ 3.13.3.0`** sur `ZOUINE-TEST` (interface `ens34`) :

1. **Quel trafic est détecté ?**  
   Une connexion TCP établie entre **`ZOUINE-TEST` (`192.168.56.20:56814`)** et le serveur **Modbus TCP** d'OpenPLC sur **`ZOUINE-OT` (`192.168.56.10:502`)**.
2. **Pourquoi est-il suspect ?**  
   En fonctionnement normal, seul le flux interne de supervision (**`127.0.0.1` → `127.0.0.1:502`** sur `lo`) accède à l'automate. Toute requête provenant d'une autre machine (`192.168.56.20`) sur `ens34` vers le port `502` est un accès non autorisé.
3. **Quelle règle le détecte ?**  
   La règle personnalisée [`../snort/rules/ot_zouine.rules`](../snort/rules/ot_zouine.rules) (`sid:1000001`, `rev:1`) :
   ```snort
   alert tcp 192.168.56.20 any -> 192.168.56.10 502 ( msg:"ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST"; flow:to_server,established; sid:1000001; rev:1; )
   ```
4. **Quelle alerte obtient-on ?**  
   **`3` alertes `[1:1000001:1]`** (`Priority: 0`) : `"ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST"` pour `{TCP} 192.168.56.20:56814 -> 192.168.56.10:502` (`11` paquets analysés, `743` octets).

- **Preuves visuelles :** [`snort3_version_3_13_3_0.jpg`](../screenshots/mitigation/snort3_version_3_13_3_0.jpg) et [`snort3_alerte_scenario_b.png`](../screenshots/mitigation/snort3_alerte_scenario_b.png)
