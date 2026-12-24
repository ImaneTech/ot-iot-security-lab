from pymodbus.client import ModbusTcpClient

TARGET_IP = "192.168.56.10"
PORT = 502

client = ModbusTcpClient(TARGET_IP, port=PORT)
if client.connect():
    print(f"[SCENARIO B] Connecte au PLC {TARGET_IP}:{PORT} depuis ZOUINE-TEST")
    res = client.read_holding_registers(address=1024, count=2)
    print("Registres lus (%MW0 Niveau, %MW1 Temp) :", res.registers)
    client.close()
else:
    print("Echec de connexion au PLC")
