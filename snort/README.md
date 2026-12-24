# Snort 3 *(Étape 5 — réalisée)*

Ce dossier contient la règle **Snort++ 3.13.3.0** utilisée sur **`ZOUINE-TEST`** (`192.168.56.20`) pour détecter le scénario d'accès Modbus TCP non autorisé vers **`ZOUINE-OT`** (`192.168.56.10:502`).

## Résumé de la détection

- **Version :** `Snort++ 3.13.3.0` (DAQ `3.0.29.0`, libpcap `1.10.6`, LuaJIT `2.1.1761786044`, OpenSSL `3.5.5`, PCRE2 `10.46`, ZLIB `1.3.1`)
- **Interface écoutée :** `ens34`
- **Fichier de règle :** [`rules/ot_zouine.rules`](rules/ot_zouine.rules) (déployé sur la VM dans `/usr/local/etc/snort/rules/ot_zouine.rules`)
- **SID :** `1000001` (`rev:1`)
- **Résultat :** `11` paquets analysés (`743` octets), `10` paquets IPv4/TCP, `1` ARP, **`3` alertes générées**

## Règle utilisée (`ot_zouine.rules`)

```snort
alert tcp 192.168.56.20 any -> 192.168.56.10 502 ( msg:"ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST"; flow:to_server,established; sid:1000001; rev:1; )
```

## Extrait des alertes obtenues

```text
12/24-17:36:27.507947 [**] [1:1000001:1] "ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST" [**] [Priority: 0] {TCP} 192.168.56.20:56814 -> 192.168.56.10:502
12/24-17:36:27.601558 [**] [1:1000001:1] "ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST" [**] [Priority: 0] {TCP} 192.168.56.20:56814 -> 192.168.56.10:502
12/24-17:36:27.602380 [**] [1:1000001:1] "ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST" [**] [Priority: 0] {TCP} 192.168.56.20:56814 -> 192.168.56.10:502
```

## Réponses aux 4 questions d'analyse

1. **Quel trafic est détecté ?**  
   Une connexion TCP établie entre `ZOUINE-TEST` (`192.168.56.20:56814`) et le serveur Modbus TCP d'OpenPLC sur `ZOUINE-OT` (`192.168.56.10:502`).
2. **Pourquoi est-il suspect ?**  
   En fonctionnement normal, seul le flux interne de supervision (`127.0.0.1` → `127.0.0.1:502` sur `lo`) accède à l'automate. Toute requête provenant d'une autre machine (`192.168.56.20`) sur l'interface réseau `ens34` vers le port `502` est un accès non autorisé.
3. **Quelle règle le détecte ?**  
   La règle personnalisée `ot_zouine.rules` (`sid:1000001`, `rev:1`) ci-dessus.
4. **Quelle alerte obtient-on ?**  
   `3` alertes `[1:1000001:1]` (`Priority: 0`) : `"ALERTE OT - Acces Modbus TCP non autorise depuis ZOUINE-TEST"` pour `{TCP} 192.168.56.20:56814 -> 192.168.56.10:502`.

## Preuves visuelles

- Version Snort++ (`snort -V`) : [`../screenshots/mitigation/snort3_version_3_13_3_0.jpg`](../screenshots/mitigation/snort3_version_3_13_3_0.jpg)
- Détection en direct et statistiques : [`../screenshots/mitigation/snort3_alerte_scenario_b.png`](../screenshots/mitigation/snort3_alerte_scenario_b.png)
