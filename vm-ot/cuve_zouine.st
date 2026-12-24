PROGRAM Cuve_Industrielle
  VAR
    Seuil_Temp : INT := 60;
  END_VAR
  VAR
    Niveau AT %MW0 : INT;
    Temp AT %MW1 : INT;
    Pompe AT %QX0.0 : BOOL;
    Vanne_Vidange AT %QX0.1 : BOOL;
    Alarme_Temp AT %QX0.2 : BOOL;
  END_VAR

  (* Hystérésis pompe *)
  IF Niveau < 30 THEN
    Pompe := TRUE;
  ELSIF Niveau > 90 THEN
    Pompe := FALSE;
  END_IF;

  (* Alarme température *)
  IF Temp > Seuil_Temp THEN
    Alarme_Temp := TRUE;
  ELSE
    Alarme_Temp := FALSE;
  END_IF;

  (* Vanne de vidange si niveau critique *)
  IF Niveau >= 95 THEN
    Vanne_Vidange := TRUE;
  ELSIF Niveau <= 70 THEN
    Vanne_Vidange := FALSE;
  END_IF;
END_PROGRAM

CONFIGURATION Config0
  RESOURCE Res0 ON PLC
    TASK task0(INTERVAL := T#20ms, PRIORITY := 0);
    PROGRAM instance0 WITH task0 : Cuve_Industrielle;
  END_RESOURCE
END_CONFIGURATION
