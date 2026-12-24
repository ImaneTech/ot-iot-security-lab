(* Programme OpenPLC de régulation de la cuve industrielle — Imane ZOUINE *)
PROGRAM Cuve_Industrielle
  VAR
    Niveau AT %MW0 : INT;           (* Registre Modbus 1024 : niveau en % *)
    Temp AT %MW1 : INT;             (* Registre Modbus 1025 : température en °C *)
    Pompe AT %QX0.0 : BOOL;         (* Sortie pompe de remplissage *)
    Vanne_Vidange AT %QX0.1 : BOOL; (* Sortie vanne de vidange *)
    Alarme_Temp AT %QX0.2 : BOOL;   (* Sortie alarme température *)
    Seuil_Temp : INT := 60;         (* Seuil d'alarme fixé à 60 °C *)
  END_VAR

  (* Régulation de la pompe par hystérésis (30 % / 90 %) *)
  IF Niveau < 30 THEN
    Pompe := TRUE;
  ELSIF Niveau > 90 THEN
    Pompe := FALSE;
  END_IF;

  (* Alarme active si la température dépasse 60 °C *)
  IF Temp > Seuil_Temp THEN
    Alarme_Temp := TRUE;
  ELSE
    Alarme_Temp := FALSE;
  END_IF;

  (* Ouverture de la vanne si niveau critique (>= 95 %) *)
  IF Niveau >= 95 THEN
    Vanne_Vidange := TRUE;
  ELSIF Niveau <= 70 THEN
    Vanne_Vidange := FALSE;
  END_IF;
END_PROGRAM

CONFIGURATION Config0
  RESOURCE Res0 ON PLC
    (* Cycle automate exécuté toutes les 20 ms *)
    TASK task0(INTERVAL := T#20ms, PRIORITY := 0);
    PROGRAM instance0 WITH task0 : Cuve_Industrielle;
  END_RESOURCE
END_CONFIGURATION
