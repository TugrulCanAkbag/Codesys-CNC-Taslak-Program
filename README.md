# Codesys-CNC-Taslak-Program

CODESYS V3.5 SoftMotion (`SM3_Basic`) tabanlı 5 eksenli (`X`, `Y`, `Z`, `Slave`, `VirtualMaster`) CNC taslak kontrol programı.

## Proje Yapısı

- `docs/Gantry_Gereksinimler.txt`: Gantry sistemi için kullanıcı gereksinimleri ve mimari kararlar.
- `plcopen/FB_Gantry_PLCopenXML.xml`: Gantry kuplaj ve güvenlik paketi (`E_GantryState`, `ST_GantryConfig`, `FB_Gantry`).
- `plcopen/AxisControlFB_PLCopenXML.xml`: Tek eksen kontrol paketi (`ST_AxisConfig`, `AxisControlFB`).
- `plcopen/FB_GantryTraceTest_PLCopenXML.xml`: 5 senaryoyu tek tetikle (~10 sn) çalıştıran otomatik CODESYS Trace test bloğu (`FB_GantryTraceTest`).
- `plcopen/Gantry_Trace.export`: DIADesigner-AX 2.2 için doğrudan `Project → Import...` ile eklenebilen hazır 4 diyagramlı Trace objesi (`Gantry_Trace`).

## Mevcut Modüller

### 1. `FB_Gantry` (`plcopen/FB_Gantry_PLCopenXML.xml`)
- **Topoloji:** Sanal Master (`io_VirtualMaster`) üzerinden `io_Master` (`X` veya `Y`) ve `io_Slave` eksenlerinin `1:1` `MC_GearIn` kuplajı.
- **Durum Makinesi:** `E_GantryState` (`CASE` tabanlı, minimum `ENUM` kullanımı), First-Out hata kilitleme (`o_udiErrorID`) ve okunabilir metin çıkışı (`out_ErrorString`).
- **Home ve Güvenlik Davranışı (Otomatik Hareket Yok):**
  - `i_bHomed = TRUE`: Otomatik fiziksel Slave toplama hareketi yapılmaz. Mevcut sapma `lrMaxSkew` üstündeyse kuplaj engellenir (`102` hatası); limit içindeyse sadece `VirtualMaster` Master'a eşitlenip Gantry aktif edilir.
  - `i_bHomed = FALSE`: Fiziksel hareket olmadan `VirtualMaster` ve `Slave` yazılımsal pozisyon eşitleme (`MC_SetPosition`) ile Gantry aktif edilir.
- **Acil Duruş ve `NcReset`:** Sürekli Skew izleme, arıza anında akıllı senkron / bağımsız QuickStop (`GANTRY_FAULT_STOP`), tek tetikle otomatik retry'lı `MC_Reset` ve `i_bEnable` aktifse (Skew limit içindeyken) otomatik yeniden kuplaj.

### 2. `AxisControlFB` (`plcopen/AxisControlFB_PLCopenXML.xml`)
- **Amaç:** 5 eksenin her biri (`X`, `Y`, `Z`, `Slave`, `VirtualMaster`) için sade, düz `CASE` durum makinesiyle (`o_iState: 0..90`, ek `ENUM` yok) tek eksen yönetimi.
- **Desteklenen Fonksiyonlar:** `MC_Power`, `MC_Reset`, `MC_Stop` (normal & QuickStop), `MC_Jog`, `MC_MoveAbsolute`, `MC_MoveRelative`, `MC_SetPosition`.
- **Gantry Uyumu:** Eksen harici olarak `synchronized_motion` durumuna geçtiğinde otomatik `25 (IN_SYNC)` adımına geçer ve kazara verilen bağımsız hareket komutlarını `104` kodu + `out_ErrorString` ile engelleyerek Gantry kuplajını korur.
- **Hata Takibi:** Tüm 15 hata/uyarı durumu `CASE o_udiErrorID OF` üzerinden `out_ErrorString` metnine ve `o_dwAxisErrorID` çıkışına aktarılır.

### 3. `FB_GantryTraceTest` & `Gantry_Trace.export`
- Tek bir `i_bStart` tetiğiyle sırasıyla şu 5 senaryoyu çalıştırır:
  1. `i_bHomed = FALSE` yazılımsal eşitleme + 1:1 senkron hareket
  2. `i_bHomed = TRUE` ve Skew > limit iken otomatik hareket olmadan `102` koruması + manuel hizalama + 1:1 senkron hareket
  3. `205` Skew hatası + Akıllı Senkron QuickStop + tek `NcReset` ile otomatik kurulum
  4. `204` Tek eksen enerji kaybı + Bağımsız QuickStop + tek `NcReset` ile yeniden kurulum
  5. `IN_SYNC (25)` koruma testi (`104`) + güvenli `GantryOFF`