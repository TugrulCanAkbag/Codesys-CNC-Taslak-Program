( ==================================================================== )
( test_single_block.nc - Single Block (Mod 1 Auto) Dogrulama Programi  )
( ==================================================================== )
( On kosul: RetainGVL.stWorkOffset[1] G54 = X:100, Y:100, Z:-50        )
(           veya X:0, Y:0, Z:0; Z<=0 tum limitlerde guvenlidir         )
(           HMI.SelectAuxMode_SingleBlock = TRUE                       )
( ==================================================================== )
( Adim 1 - Start #1: G54 + G0 X0 Y0 Z0 -> MCS (100,100,-50) -> DUR     )
G54 G90 G17 G40 G49
G0 X0 Y0 Z0
( Adim 2 - Start #2: M03 S12000 -> SpeedReach -> hareket oncesi DUR    )
M03 S12000
( Adim 3 - Start #3: G1 Z-10 -> MCS Z=-60 -> DUR                       )
G1 Z-10 F1200
( Adim 4 - Start #4: Ayni dogrultuda 1. G1 X30 -> X=30'da tam DUR      )
G1 X30 Y0 F1800
( Adim 5 - Start #5: Ayni dogrultuda 2. G1 X60 -> X=60'ta tam DUR      )
G1 X60 Y0 F1800
( Adim 6 - Start #6: Kose donusu G1 Y30 -> (60,30)'da DUR              )
G1 X60 Y30 F1800
( Adim 7 - Start #7: Yay hareketi G02 -> (30,30)'da DUR                )
G02 X30 Y30 I-15 J0 F1800
( Adim 8 - Start #8: M00 Program Stop -> tek Start ile sonraki bloga   )
M00
( Adim 9 - Start #9: M00 sonrasi cift tiklamadan direkt G0 Z0 -> DUR   )
G0 Z0
( Adim 10 - Start #10: G0 X0 Y0 -> (0,0,0)'da DUR                      )
G0 X0 Y0
( Adim 11 - Start #11: M05 Spindle Stop -> ZeroSpeed -> M30 oncesi DUR )
M05
( Adim 12 - Start #12: M30 Program Sonu -> bDone=TRUE, temiz kapanis   )
M30
