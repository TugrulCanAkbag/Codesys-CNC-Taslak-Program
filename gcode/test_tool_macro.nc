(Takim Tablosu [1..30] + Makro Alt Program Dogrulama Testi - Test A)
(Klasorler: _cnc/test_tool_macro.nc ve _cnc/Macros/o9100.cnc, o9101.cnc, o9150.cnc, o9151.cnc)
(Ornek RetainGVL.stToolPos degerleri [soft limitler: X 0..500, Y 0..700, Z -970..0]:)
(  stToolPos[2] = X100 Y50 Z-30 | stToolPos[3] = X150 Y50 Z-30)
(  stToolPos[5] = X200 Y50 Z-30 | stToolPos[7] = X250 Y50 Z-30)
(Baslangic onerisi: RetainGVL.ActToolNo := 0, G54 = X100 Y100 Z-50 veya X0 Y0 Z0)
(Beklenen ActToolNo sirasi: 0 -> 7 -> 2 -> 3 -> [3 atlanir] -> 0 -> 5)
N10 G54 G90 G17 G49
N20 G0 X0.000 Y0.000 Z-10.000
N30 G100
N40 M6 T7
N50 G0 X10.000 Y10.000 Z-10.000
N60 M7 T2
N70 G0 Z-10.000 T3 M6
N80 M6 T3
N90 M6 T0
N100 G04 P200
N110 G4 T0.2
N120 M6 T5
N130 G53 G0 Z0.000
N140 M5
N150 M30
