# Configuration réseau — `ZOUINE-TEST`

- **Fichier Netplan :** `/etc/netplan/01-ot-lab.yaml` (permissions `600`)
- **Renderer :** `NetworkManager`
- **Interface isolée :** `ens34`
- **DHCPv4 :** `no`
- **Adresse IP :** `192.168.56.20/24`
- **Passerelle :** aucune (réseau de laboratoire isolé)

## Contenu appliqué

```yaml
network:
  version: 2
  renderer: NetworkManager
  ethernets:
    ens34:
      dhcp4: no
      addresses:
        - 192.168.56.20/24
```

## Vérification

```bash
sudo chmod 600 /etc/netplan/01-ot-lab.yaml
sudo netplan apply
ping -c 4 192.168.56.10
```

Résultat observé : `4 packets transmitted, 4 received, 0% packet loss` (RTT min/avg/max/mdev = `0.545/0.703/0.887/0.151 ms`).
