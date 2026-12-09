(* Micro820 Modbus TCP demo, discrete logic.
   nautilus polls the Micro820 at 192.168.1.2 (Modbus TCP server, unit 1).
   ProgMapModbus on the PLC passes the Modbus points straight to embedded
   I/O, so M820_DI_nn / M820_DO_nn are the physical terminals.
   Every output is gated on M820__Online. The analog loop is in analog.st. *)
PROGRAM Micro820Demo
VAR_EXTERNAL
    M820__Online : BOOL;
    M820_DI_00_EStop : BOOL;
    M820_DI_01_Stop : BOOL;
    M820_DI_02_GreenNO : BOOL;
    M820_DI_03_WhiteNO : BOOL;
    M820_DI_04_BlueNO : BOOL; 
    M820_DI_05_BlueNC : BOOL;
    M820_DI_06 : BOOL;
    M820_DI_07 : BOOL;
    M820_AI_00 : UINT;
    M820_DO_00_Alarm : BOOL;
    M820_DO_01_RedPL : BOOL;
    M820_DO_02_GreenPL : BOOL;
    M820_DO_03_WhitePL : BOOL;
    M820_DO_05_BluePL : BOOL;
    M820_DO_04_YellowPL : BOOL;
    M820_DO_06 : BOOL;
    HighLimit : UINT;
    MotorRun : BOOL;
    CommsFault : BOOL;
END_VAR
VAR
    BlinkOn : TON;
    BlinkOff : TON;
    Blink : BOOL;
END_VAR

LD
  RUNG comms (* Comms fault annunciator: true whenever the Micro820 is not answering *)
    /M820__Online ( CommsFault )

  RUNG blink_off (* On half of a 1 s on / 1 s off oscillator: latch Blink after 1 s off *)
    /Blink BlinkOff:TON(PT := T#1S) ( S Blink )

  RUNG blink_on (* Off half of the oscillator: unlatch Blink after 1 s on *)
    Blink BlinkOn:TON(PT := T#1S) ( R Blink )

  RUNG heartbeat (* Heartbeat lamp on DO_01 proves nautilus is writing *)
    M820__Online Blink ( M820_DO_01_RedPL )

  RUNG motor (* DI_02 starts the seal-in while Stop, EStop, and Online are true; Green PL on DO_02 shows MotorRun *)
    [ M820_DI_02_GreenNO | MotorRun ] M820_DI_01_Stop M820_DI_00_EStop M820__Online ( MotorRun ) ( M820_DO_02_GreenPL )


  RUNG white_echo (* White button DI_03 echoed to White PL DO_03 *)
    M820__Online M820_DI_03_WhiteNO ( M820_DO_03_WhitePL )

  RUNG loop5 (* Blue NC DI_05 echoed to Yellow PL DO_04 *)
    M820__Online M820_DI_05_BlueNC ( M820_DO_04_YellowPL )

  RUNG loop6 (* Blue NO DI_04 echoed to Blue PL DO_05 *)
    M820__Online M820_DI_04_BlueNO ( M820_DO_05_BluePL )

END_LD
END_PROGRAM
