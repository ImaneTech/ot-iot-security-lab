# Captures réseau (Wireshark)

- **`baseline/` :** captures du fonctionnement normal (flux MQTT et Modbus TCP).
- **`attack-scenario/` :** captures du scénario **accès Modbus non autorisé**.

## Filtres Wireshark utiles
- `modbus` ou `tcp.port == 502`
- `mqtt` ou `tcp.port == 1883`

## Index des captures (à compléter)

| Fichier | Dossier | Scénario | Durée / Notes |
| :--- | :--- | :--- | :--- |
| `[nom-capture-1.pcapng]` | `baseline/` | Fonctionnement normal | `[À compléter]` |
| `[nom-capture-2.pcapng]` | `attack-scenario/` | Accès Modbus non autorisé | `[À compléter]` |
