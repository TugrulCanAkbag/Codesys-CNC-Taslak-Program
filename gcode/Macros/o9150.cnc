%
O9150 (ORNEK M6 TAKIM DEGISIM MAKROSU - 30'LUK TAKIM TABLOSU)
(Kullanilabilir degiskenler: $ActToolNo$, $CommandToolNo$, $SetToolNo$)
(Aktif takim : $ActToolPosX$, $ActToolPosY$, $ActToolPosZ$, $ActToolLen$, $ActToolDia$)
(Istenen takim: $CmdToolPosX$, $CmdToolPosY$, $CmdToolPosZ$, $CmdToolLen$, $CmdToolDia$)
N10 G20 L140 K{$CommandToolNo$ = $ActToolNo$}
N20 M5
N30 G53 G0 Z0.000
(--- 1. ADIM: MEVCUT TAKIMI CEBINE BIRAK - ActToolNo = 0 ise atla ---)
N40 G20 L80 K{$ActToolNo$ = 0}
N50 G53 G0 X$ActToolPosX$ Y$ActToolPosY$
N60 G53 G0 Z$ActToolPosZ$
N70 G04 P200
N75 G53 G0 Z0.000
(--- 2. ADIM: YENI TAKIMI CEBINDEN AL - CommandToolNo = 0 ise bos spindle ---)
N80 G20 L120 K{$CommandToolNo$ = 0}
N90 G53 G0 X$CmdToolPosX$ Y$CmdToolPosY$
N100 G53 G0 Z$CmdToolPosZ$
N110 G04 P200
N115 G53 G0 Z0.000
(--- 3. ADIM: M6 DONANIM ONAYI VE AKTIF TAKIM GUNCELLEME ---)
N120 M6
N125 G75
N130 G36 O$SetToolNo$ D$CommandToolNo$
N135 G04 P200
N140 G75
N150 M99
%
