(G41 / G42 / G40 Takim Yaricap Telafisi + CncStatusFB Dogrulama Testi)
(Dosya: _cnc/test_g41_g42_comp.nc)
(Onerilen RetainGVL test degerleri [soft limitler: X 0..500, Y 0..700, Z -970..0.1]:)
(  stWorkOffset[1] G54 = X100 Y100 Z-50 [veya X50 Y40 Z-150])
(  alrToolDiameter[1] = 10.0 [R=5.0 mm], alrToolDiameter[2] = 16.0 [R=8.0 mm])
(  bFeedMmPerMin = TRUE)
N10 G54 G90 G17 G40 G49
N20 G0 X0.000 Y0.000 Z0.000
N30 G04 P300
(--- 1. G41 D1 [Sol telafi, R=5.0 mm] : dis saat yonu kare + G2 yay ---)
(    Beklenen WCS kenarlar: X=15.0, Y=65.0, G2 R=15.0, X=65.0, Y=15.0)
(    HMI.stStatus: bDActive=TRUE, sActiveDMode='G41', iActiveDNo=1, lrActiveDValue=5.0)
N40 G41 D1 G1 X20.000 Y20.000 F1200
N50 G1 X20.000 Y60.000
N60 G1 X50.000 Y60.000
N70 G2 X60.000 Y50.000 I0.000 J-10.000
N80 G1 X60.000 Y20.000
N90 G1 X20.000 Y20.000
(--- G40 ayni satirda ramp-out : tam X0 Y0'a donus + M9300 -> G40 ---)
N100 G40 G1 X0.000 Y0.000
N110 G04 P300
(--- 2. G42 D2 [Sag telafi, R=8.0 mm] : alternatif Fanuc sirasi G1 G42 X.. Y.. D2 ---)
(    Beklenen WCS kenarlar: Y=12.0, X=68.0, Y=68.0, X=12.0)
(    HMI.stStatus: bDActive=TRUE, sActiveDMode='G42', iActiveDNo=2, lrActiveDValue=8.0)
N120 G1 G42 X20.000 Y20.000 D2 F1200
N130 G1 X60.000 Y20.000
N140 G1 X60.000 Y60.000
N150 G1 X20.000 Y60.000
N160 G1 X20.000 Y20.000
(--- Tek basina G40 + sonraki satirda ramp-out -> X0 Y0 sonrasi M9300 ---)
N170 G40
N180 G1 X0.000 Y0.000
N190 G04 P300
(--- 3. G41 D0 [R=0.0 mm] : telafisiz tam WCS X=20.0 Y=20.0, sActiveDMode='G40' ---)
N200 G41 D0 G1 X20.000 Y20.000 F1200
N210 G04 P300
N220 G40 G1 X0.000 Y0.000
N230 G53 G0 Z0.000
N240 M30
