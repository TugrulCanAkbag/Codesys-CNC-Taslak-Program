(Takim Yonetimi + Makro Alt Program Dogrulama Testi - Test A)
(Klasorler: _cnc/test_tool_macro.nc ve _cnc/Macros/o9100.cnc, o9101.cnc, o9150.cnc, o9151.cnc)
(Baslangic onerisi: RetainGVL.ActToolNo := 0, G54 = X100 Y100 Z-50 veya X0 Y0 Z0)
(Beklenen ActToolNo sirasi: 0 -> 7 -> 2 -> 3 -> [3 atlanir] -> 0 -> 5)
(Beklenen O9150 X MCS: T7=120, T3=80, T3=atla, T0=50, T5=100 | O9151 Y MCS: T2=40)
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
