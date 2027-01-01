(Makro Alt Program ve Takim Yonetimi Dogrulama Testi)
(Klasorler: _cnc/test_macro_main.nc ve _cnc/Macros/o9100.cnc, o9101.cnc, o9150.cnc, o9151.cnc)
(G54: X100 Y100 Z-50 | G55: X200 Y150 Z-80 | Limitler: X500 Y700 Z-970..0.1)
(M6 T<n> -> CommandToolNo:=<n> + O9150 + CommandToolNo:=-1 | M7 T<n> -> O9151)
N10 G54 G90 G17 G49
N20 G0 X0.000 Y0.000 Z20.000
N30 G100
N40 G55
N50 G0 X10.000 Y10.000 Z20.000
N60 M6 T7
N70 G1 X30.000 Y10.000 F600
N80 M7 T2
N90 G0 Z20.000 T3 M6
N95 M6 T3
N100 G53 G0 Z0.000
N110 M5
N120 M30
