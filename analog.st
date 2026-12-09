(* Analog loopback: AO_00 follows AI_00 in raw counts while the Micro820
   is online. Offline, the last value is held (and nothing is written). *)
PROGRAM AnalogLoop
VAR_EXTERNAL
    M820__Online : BOOL;
    M820_AI_00 : UINT;
    M820_AO_00 : UINT;
END_VAR
IF M820__Online THEN
    M820_AO_00 := M820_AI_00;
END_IF;
END_PROGRAM
