(G41/G42 D Hata 306 Dogrulama Testi - Gecersiz D31 > max 30)
(Beklenen: AutoPath_PRG.fbWorkOffset.o_udiErrorID = 306, hareket baslamaz)
(Diger hata 306 testleri: G41 G1 X20 Y20 | G41 D-1 G1 X20 Y20 | G41 G42 D1 G1 X20 Y20 | G41 G51 D1 G1 X20 Y20)
N10 G54 G90 G17 G40 G49
N20 G41 D31 G1 X20.000 Y20.000 F1200
N30 G40 G1 X0.000 Y0.000
N40 M30
