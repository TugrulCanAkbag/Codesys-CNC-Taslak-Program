O9151 (ORNEK M7 TAKIM MAKROSU - $CommandToolNo$, $ActToolNo$, $SetToolNo$)
N10 G20 L70 K{$CommandToolNo$ = $ActToolNo$}
N20 G04 P200
N30 M7
N40 G75
N50 G36 O$SetToolNo$ D$CommandToolNo$
N60 G04 P200
N70 G75
N80 M99
