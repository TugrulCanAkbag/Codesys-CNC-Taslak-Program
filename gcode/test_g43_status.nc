(G43 / G44 / G49 Takim Boy Telafisi + CncStatusFB Dogrulama Testi)
(Dosya: _cnc/test_g43_status.nc | Makrolar: _cnc/Macros/o9100.cnc, o9101.cnc, o9150.cnc)
(Onerilen RetainGVL test degerleri [soft limitler: X 0..500, Y 0..700, Z -970..0.1]:)
(  stWorkOffset[1] G54 = X50 Y40 Z-150  | stWorkOffset[2] G55 = X100 Y80 Z-200)
(  alrToolLength[1] = 50.0, [2] = 80.0, [3] = 30.0)
(  alrToolDiameter[1] = 10.0, [2] = 16.0, [3] = 6.0)
(  stToolPos[1] = X100 Y50 Z-30 | stToolPos[2] = X150 Y50 Z-30)
(  bFeedMmPerMin = TRUE, ActToolNo = 1 [veya 0])
N10 G54 G90 G17 G49
N20 G0 X0.000 Y0.000 Z0.000
N30 G04 P300
(--- G43 H1 [+50.0 mm] : MCS Z=-80, WCS Z=20 -> MCS Z=-100, WCS Z=0 ---)
N40 G43 H1 G0 Z20.000
N50 G1 X20.000 Y10.000 Z0.000 F1200
N60 G04 P300
(--- G55 gecisi H1 korunarak : MCS X=100 Y=80 Z=-140, WCS X=0 Y=0 Z=10 ---)
N70 G55 G0 X0.000 Y0.000 Z10.000
N80 G04 P300
(--- Alternatif Fanuc sirasi G0 G43 Z.. H2 [+80.0 mm] : MCS Z=-110, WCS Z=10 ---)
N90 G0 G43 Z10.000 H2
N100 G04 P300
(--- Non-modal G53 : MCS Z=0, WCS Z=+120 -> sonraki satirda G55+H2 geri yuklenir ---)
N110 G53 G0 Z0.000
N120 G04 P300
N130 G0 Z0.000
N140 G04 P300
(--- G44 H3 [-30.0 mm] : MCS Z=-210, WCS Z=20 ---)
N150 G44 H3 G0 Z20.000
N160 G04 P300
(--- Ic ice subprogram izleme : o9100.cnc -> o9101.cnc -> o9100.cnc -> ana dosya ---)
N170 G100
(--- M6 T2 : o9150.cnc calisir, ActToolNo=2, Len=80, Radius=8, G55+H3 korunur ---)
N180 M6 T2
(--- G49 iptal : H=0, MCS Z=-200, WCS Z=0 ---)
N190 G49 G0 Z0.000
N200 G04 P300
(--- Ayni satirda G53 + G49 : MCS Z=0, H=0, WCS Z=+200 ---)
N210 G43 H2 G0 Z0.000
N220 G53 G49 G0 Z0.000
N230 M30
