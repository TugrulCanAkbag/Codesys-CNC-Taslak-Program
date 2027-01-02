(G90 / G91 Mutlak & Artimsal + G53 + G41/G40 Dogrulama Testi)
(Dosya: _cnc/test_g90_g91.nc)
(Onerilen RetainGVL test degerleri [soft limitler: X 0..500, Y 0..700, Z -970..0.1]:)
(  stWorkOffset[1] G54 = X100 Y100 Z-50 [veya X50 Y40 Z-150])
(  alrToolDiameter[1] = 10.0 [R=5.0 mm], bFeedMmPerMin = TRUE)
(--- 1. G90 Mutlak Baslangic ---)
N10 G54 G90 G17 G40 G49
N20 G0 X10.000 Y10.000 Z0.000
(CP1: WCS X=10.0 Y=10.0 Z=0.0, MCS Z=-50.0)
N30 G04 P300
(--- 2. G91 Artimsal: G1 + Modal G1 + Negatif + Z + G2 Yay [R=10.0] ---)
N40 G91
N50 G1 X20.000 Y10.000 F1200
N60 X15.000 Y-5.000
N70 G1 Z-10.000
N80 G2 X10.000 Y-10.000 I0.000 J-10.000
(CP2: WCS X=55.0 Y=5.0 Z=-10.0, MCS Z=-60.0)
N90 G04 P300
(--- 3. G91 Aktifken Non-Modal G53 -> Gecici G90 + Otomatik G54 & G91 Geri Yukleme ---)
N100 G53 G0 Z0.000
(CP3: MCS Z=0.000 [WCS Z=+50.0], WCS X=55.0 Y=5.0)
N110 G04 P300
N120 G1 X-35.000 Y15.000 Z-50.000 F1200
(CP4: G91+G54 geri yuklendi -> WCS X=20.0 Y=20.0 Z=0.0, MCS Z=-50.0)
N130 G04 P300
(--- 4. G91 + G41 D1 [R=5.0] + Ters Sira G40 G90 X0 Y0 ---)
(    Beklenen telafili kenarlar: WCS X=35.0, dis kose R=5.0, WCS Y=55.0)
N140 G41 D1 G91 X20.000 Y0.000
N150 G1 X0.000 Y30.000
N160 G1 X30.000 Y0.000
N170 G40 G90 X0.000 Y0.000
(CP5: G90+G40 ramp-out -> WCS X=0.0 Y=0.0 Z=0.0, bDActive=FALSE, iActiveDNo=0)
N180 G04 P300
(--- 5. G90 Kalicilik + Ters Sira G0 G91 + Acik G53 G90 ---)
N190 G1 X15.000 Y25.000
(CP6: G90 kalici -> WCS X=15.0 Y=25.0 Z=0.0)
N200 G04 P300
N210 G0 G91 X10.000 Y-5.000
(CP7: G0 G91 -> WCS X=25.0 Y=20.0 Z=0.0)
N220 G04 P300
N230 G53 G90 G0 Z0.000
N240 G0 X0.000 Y0.000
(CP8: G53 G90 kalici -> WCS X=0.0 Y=0.0, MCS Z=0.000)
N250 G04 P300
N260 M30
