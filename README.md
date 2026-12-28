# Codesys-CNC-Taslak-Program

CODESYS V3.5 SoftMotion (`SM3_Basic` + `SM3_CNC`) tabanlı 5 eksenli (`X`, `Y`, `Z`, `Slave`, `VirtualMaster`) CNC taslak kontrol programı.

## Proje Yapısı

- `docs/Gantry_Gereksinimler.txt`: Gantry sistemi için kullanıcı gereksinimleri ve mimari kararlar.
- `export/CodesysCNC.export`: DIADesigner-AX proje yedeği (`1_GVL`: `Gantry`, `GVL`, `HMI`, `IO`, `MPG`, `RetainGVL`; `2_FB`: tüm FB ve DUT'lar; `3_PRG`: `Motion_PRG` + `AutoPath_PRG`).
- `plcopen/FB_Gantry_PLCopenXML.xml`: Gantry kuplaj ve güvenlik paketi (`E_GantryState`, `ST_GantryConfig`, `fbGantry`).
- `plcopen/AxisControlFB_PLCopenXML.xml`: Tek eksen kontrol paketi (`ST_AxisConfig`, `fbAxisControl`).
- `plcopen/ModeControlFB_PLCopenXML.xml`: Çalışma modu ve yardımcı mod yönetim bloğu (`fbModeControl`).
- `plcopen/HomeFB_PLCopenXML.xml`: Z öncelikli ana Home bloğu (`fbHome`), ayrı Gantry Home bloğu (`fbGantryHome`) ve ortak ayar yapısı (`ST_HomeConfig`).
- `plcopen/MpgFB_PLCopenXML.xml`: 5 eksen destekli El Çarkı (MPG) paketi (`fbMPG`, yardımcı sıfır-aşımlı rampa bloğu `fbMpgRamp` ve ayar yapısı `ST_MpgConfig`; ekstra enkoder ekseni olmadan doğrudan `i_diEncoderPos` + `SMC_FollowPositionVelocity` / `MC_Stop`).
- `plcopen/AutoFB_PLCopenXML.xml`: 3 eksen (`X`, `Y`, `Z`) + Gantry uyumlu Otomatik (G-Code) çalışma paketi (`ST_AutoConfig`, düşük öncelikli `FileReadTask` için `fbFileRead`, hızlı `EtherCAT_Task` için `fbIpo`).
- `plcopen/RetainGVL_PLCopenXML.xml`: Tüm kalıcı makine, eksen, Gantry, Home, MPG ve Auto ayarlarını tek merkezde toplayan `VAR_GLOBAL PERSISTENT RETAIN` listesi (`RetainGVL`).
- `plcopen/Gantry_Trace.export`: DIADesigner-AX 2.2 için doğrudan `Project → Import...` ile eklenebilen hazır 4 diyagramlı Trace objesi (`Gantry_Trace`).

## Mevcut Modüller

### 1. `RetainGVL` (`plcopen/RetainGVL_PLCopenXML.xml`)
- **Merkezi Kalıcı Parametreler (`VAR_GLOBAL PERSISTENT RETAIN`):** `ST_AxisConfig`, `ST_GantryConfig`, `ST_HomeConfig`, `ST_MpgConfig` ve `ST_AutoConfig` struct tipleri sabit değer gömülü olmayan saf şablonlar olarak tanımlıdır; tüm değiştirilebilir ilk/kalıcı değerler `RetainGVL` içinde tutulur (`{attribute 'qualified_only'}`).
- **İçerik:** `RetainGVL.iGantryMode`, `RetainGVL.lrInchDist`, `RetainGVL.stAxisCfg`, `RetainGVL.stGantryCfg`, `RetainGVL.stHomeCfgZ`, `RetainGVL.stHomeCfgX`, `RetainGVL.stHomeCfgY`, `RetainGVL.stMpgCfg`, `RetainGVL.stAutoCfg` (`sProgramDir := '_cnc/'`), `RetainGVL.lrAutoOverride`.

### 2. `fbGantry` (`plcopen/FB_Gantry_PLCopenXML.xml`)
- **Topoloji:** Sanal Master (`io_VirtualMaster`) üzerinden `io_Master` (`X` veya `Y`) ve `io_Slave` eksenlerinin `1:1` `MC_GearIn` kuplajı.
- **Durum Makinesi:** `E_GantryState` (`CASE` tabanlı, minimum `ENUM` kullanımı), First-Out hata kilitleme (`o_udiErrorID`) ve okunabilir metin çıkışı (`out_ErrorString`).
- **Home ve Güvenlik Davranışı (Otomatik Hareket Yok):**
  - `i_bHomed = TRUE`: Otomatik fiziksel Slave toplama hareketi yapılmaz. Mevcut sapma `lrMaxSkew` üstündeyse kuplaj engellenir (`102` hatası); limit içindeyse sadece `VirtualMaster` Master'a eşitlenip Gantry aktif edilir.
  - `i_bHomed = FALSE`: Fiziksel hareket olmadan `VirtualMaster` ve `Slave` yazılımsal pozisyon eşitleme (`MC_SetPosition`) ile Gantry aktif edilir.
- **Acil Duruş ve `NcReset`:** Sürekli Skew izleme, arıza anında akıllı senkron / bağımsız QuickStop (`GANTRY_FAULT_STOP`), tek tetikle otomatik retry'lı `MC_Reset` ve `i_bEnable` aktifse (Skew limit içindeyken) otomatik yeniden kuplaj.

### 3. `fbAxisControl` (`plcopen/AxisControlFB_PLCopenXML.xml`)
- **Amaç:** 5 eksenin her biri (`X`, `Y`, `Z`, `Slave`, `VirtualMaster`) için sade, düz `CASE` durum makinesiyle (`o_iState: 0..90`, ek `ENUM` yok) tek eksen yönetimi.
- **Desteklenen Fonksiyonlar:** `MC_Power`, `MC_Reset`, `MC_Stop` (normal & QuickStop), `MC_Jog`, `SMC_Inch` (`IncJog`), `MC_MoveAbsolute`, `MC_MoveRelative`, `MC_SetPosition`.
- **Mod Bazlı Jog / IncJog:** Aynı `i_bJogPos` / `i_bJogNeg` bitleri `i_iMode` girişine göre `2=Jog` modunda `MC_Jog` (`30`), `3=IncJog` modunda `SMC_Inch` (`35`, adım mesafesi `i_lrInchDist`) çalıştırır; diğer modlarda `106` uyarısı ile engellenir.
- **Gantry Uyumu:** Eksen harici olarak `synchronized_motion` durumuna geçtiğinde otomatik `25 (IN_SYNC)` adımına geçer ve kazara verilen bağımsız hareket komutlarını `104` kodu + `out_ErrorString` ile engelleyerek Gantry kuplajını korur.
- **Reset / Hata Jog Koruması:** `i_bReset` (`NcReset`) aktifken veya blok `ERROR (90)` / `RESETTING (80)` / `STOPPING (70)` adımlarındayken tüm Jog ve hareket bitleri (`i_bJogPos`, `i_bJogNeg`, `i_bMoveAbs`, `i_bMoveRel`, `i_bSetPos`) otomatik olarak `FALSE` yapılır. Harici bir değişken `TRUE` kalmışsa `_bJogLockout` kilidi devreye girer, bit bırakılana kadar yeniden hareket engellenir (`105` uyarısı).
- **Hata Takibi:** Tüm 19 hata/uyarı durumu `CASE o_udiErrorID OF` üzerinden `out_ErrorString` metnine ve `o_dwAxisErrorID` çıkışına aktarılır.

### 4. `fbModeControl` (`plcopen/ModeControlFB_PLCopenXML.xml`)
- **Ana Çalışma Modları (`o_iActiveMode`):** `1=AUTO`, `2=JOG`, `3=INCJOG`, `4=MPG`, `5=HOME` *(varsayılan açılış modu)*, `6=MDI`. Seçim bitleri (`i_bSelAuto..i_bSelMDI`) trigger (`R_TRIG`) mantığıyla çalışır; geçiş tamamlansa da alarm üretse de otomatik `FALSE`'a döner.
- **Yardımcı Çalışma Modları (`Auto`/`MDI` içinde aktif):** `MPG Sim` (`o_bMpgSim`) ve `SingleBlock` (`o_bSingleBlock`).
- **Home ve Mod Değişim Kilitleri:** `i_bAllHomed = FALSE` iken yalnızca `JOG`, `INCJOG`, `MPG`, `HOME` açılabilir; `AUTO`/`MDI` seçimi `108` uyarısı ile engellenir ve `AUTO`/`MDI` içindeyken Home kaybolursa otomatik `JOG` moduna geçer. Eksen hareketliyken (`102`), `Auto` (`103`), `MDI` (`104`), `Home` (`105`) veya harici kilit (`106`) aktifken ya da birden fazla mod aynı anda tetiklendiğinde (`101`) mod geçişini, `Auto`/`MDI` çalışırken `MPG Sim` değişimini (`107`) engeller; tüm sebepleri `out_ErrorString` ile bildirir.

### 5. `fbHome` ve `fbGantryHome` (`plcopen/HomeFB_PLCopenXML.xml`)
- **`fbHome` (Z Öncelikli Ana Home Bloğu):** Yalnızca `HOME (5)` modunda çalışır. `i_bHomeAll` (`VAR_IN_OUT`) tetiklendiğinde her zaman önce `Axis_Z` (`SMC_Homing`), ardından `i_iGantryMode` (`0=Yok`, `1=X+Slave`, `2=Y+Slave`) seçimine göre diğer eksenler (ve Gantry varsa `o_bStartGantryHome` üzerinden `fbGantryHome`) eşzamanlı Home alır. Tek eksen `i_bHomeX`/`i_bHomeY` komutları da `Z` Home olmadan engellenir (`102`).
- **`fbGantryHome` (Ayrı Gantry Home Bloğu):** `X+Slave` veya `Y+Slave` Gantry çiftini `fbGantry` kuplajını bozmadan `Axis_VirtualMaster` üzerinden senkron `SMC_Homing` ile Home'lar, ardından `Master` ve `Slave` pozisyonlarını aynı çevrimde `MC_SetPosition` ile eşitler. Tek sensör (`i_bMasterSensor`) veya çift sensör (`i_bUseDualSensor`) destekler; her iki blok da tüm hataları `out_ErrorString` ile bildirir.
- **Kalıcı Home ve `i_HomedReset`:** Sistemde bir kez Home alındıktan sonra eksen alarmları, enerji kesintisi veya Gantry kopması sonucunda `o_bHomed*` / `o_bAllHomed` sıfırlanmaz. Home bilgilerini temizlemek için yalnızca `i_HomedReset` tetiği kullanılır (`fbHome.i_HomedReset` tetiklendiğinde `fbHome.o_bResetGantryHome` darbesi üzerinden `fbGantryHome.i_HomedReset` de otomatik sıfırlanır).

### 6. `fbMPG` ve `fbMpgRamp` (`plcopen/MpgFB_PLCopenXML.xml`)
- **5 Eksen Seçimi ve Çarpan (`INT`):** `i_iAxisSelect` (`0=OFF, 1=X, 2=Y, 3=Z, 4=Slave, 5=VirtualMaster`) ve `i_iMultSelect` (`1=x1, 2=x10, 3=x100`). Yalnızca `MPG (4)` modunda ve zorunlu Deadman (`i_bEnable = TRUE`) basılıyken çalışır.
- **Gantry Uyumu ve Test Esnekliği:** Gantry aktifken (`i_bGantryActive = TRUE`) Master eksen seçildiğinde (`iGantryMode=1` için `X`, `iGantryMode=2` için `Y`) hareket otomatik `Axis_VirtualMaster` üzerinden senkron sürülür ve bağımsız `Slave (4)` seçimi `106` uyarısıyla engellenir. Gantry pasifken (`GantryOFF`) tüm 5 eksen ayrı ayrı test edilebilir.
- **Ekstra Eksensiz Yumuşak İvmeli Takip (`i_diEncoderPos` + `fbMpgRamp` + `SMC_FollowPositionVelocity`):** Donanım modülünden gelen sayısal enkoder sayacı (`i_diEncoderPos : DINT`, 1 tık = 1 pulse) doğrudan okunur (`SMC_FreeEncoder` / `SM_Drive_Logical` gerekmez). Seçili çarpana (`x1 = 0.01`, `x10 = 0.1`, `x100 = 1.0` mm/pulse) göre yardımcı `fbMpgRamp` sıfır aşımlı hız/ivme rampa üreteci (`lrMaxVel`, `lrAcc`, `lrDec`) her çevrimde yumuşak `fSetPosition` + `fSetVelocity` üretip `ARRAY[1..5]` dizisindeki `SMC_FollowPositionVelocity` ile eksene uygular (`MC_MoveAbsolute` ve `SMC_TrackSetValues` kullanılmadığı için `SM3_Basic 4.16.0.0` `SM-5203` hatasından tamamen bağımsızdır). Tek çevrimlik değişkenler `VAR_TEMP`'e taşındığı için `fbMPG` `VAR` listesi yalnızca 15 kalıcı değişkenden oluşur. Sıçramasız başlangıç; varsayılan `bCancelOnStop = FALSE` ile tüm pulse'lar hedefe tamamlanır; Deadman bırakıldığında önce `lrStopDec` ile sıfır hıza inilip `MC_Stop` ile `standstill`'e dönülür; tüm 16 hata/uyarı kodu `out_ErrorString` üzerinden bildirilir.

### 7. `fbFileRead` ve `fbIpo` (`plcopen/AutoFB_PLCopenXML.xml`)
- **İki Görevli (2-Task) Temiz Mimari (`SM3_CNC 4.16.0.0`):**
  - **`fbFileRead` (`FileReadTask`, `15 ms`, Öncelik `5`, `AutoPath_PRG`):** Süre ve iterasyon bütçeli (`tPathBudget`, `uiPathMaxIter`) `WHILE` döngüsüyle `SMC_ReadNcFile2 → SMC_NcInterpreter → (otomatik G38/G51 işaretleme) → SMC_SmoothMerge → SMC_SmoothPath → SMC_LimitDynamics (3 eksen: wAxis = 16#0007) → SMC_CheckVelocities` boru hattını besler. G-Code dosyasında `G51` / `G38` yazmasa bile köşe yumuşatma ve segment birleştirme **daima aktif** olduğundan ardışık `G1` satırları bekleme / duraklama olmadan akıcı işlenir.
  - **`fbIpo` (`EtherCAT_Task`, `6000 µs`, Öncelik `0`, `Motion_PRG` → `P6_Auto`):** Yalnızca `AUTO (1)` modunda ve `i_bAllHomed = TRUE` iken çalışır. Kuyruk dolduktan sonra `SMC_Interpolator` (görev çevrim süresi `io_AxisZ.fTaskCycle` üzerinden otomatik okunur) ve `ARRAY[1..4] OF SMC_ControlAxisByPos` ile `X`, `Y`, `Z` eksenlerini sıçramasız sürer; `i_iGantryMode` (`0=Yok`, `1=X+Slave → VirtualMaster`, `2=Y+Slave → VirtualMaster`) seçimine göre Gantry eksenini otomatik yönlendirir.
- **Temel Kontrol ve Güvenli Kapatma (Faz 1):** `Cycle Start` (`i_bStart`), `Feed Hold` / duraklat-devam (`i_bHold`), `Cycle Stop` (`i_bStop`) ve `Feed Override` (`RetainGVL.lrAutoOverride`, `0.0..1.5`). Durdurma veya hata anında önce interpolatör ve eksen kontrol blokları `standstill`'e bırakılır, ancak ondan sonra `fbFileRead` 2 aşamalı (`70 ABORT → 75 RELEASE`) güvenli sıfırlanır. Her iki blok da tüm hataları `out_ErrorString`, `o_wSmcErrorID` ve `o_diErrorLine` üzerinden raporlar.

### 8. `Gantry_Trace.export` (`plcopen/Gantry_Trace.export`)
- DIADesigner-AX 2.2 (`EtherCAT_Task`) için doğrudan `PLC_PRG` içindeki `fbGantry`, `fbAxisVirtual`, `fbAxisX` ve `fbAxisSlave` çıkışlarını 4 ayrı diyagramda (`Pozisyonlar`, `Hizlar`, `Sapma_Skew`, `Durum_ve_Hatalar`) kaydeden hazır Trace objesi.