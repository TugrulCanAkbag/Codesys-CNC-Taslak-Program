# Codesys-CNC-Taslak-Program

CODESYS V3.5 SoftMotion (`SM3_Basic`) tabanlı 5 eksenli (`X`, `Y`, `Z`, `Slave`, `VirtualMaster`) CNC taslak kontrol programı.

## Proje Yapısı

- `docs/Gantry_Gereksinimler.txt`: Gantry sistemi için kullanıcı gereksinimleri ve mimari kararlar.
- `plcopen/FB_Gantry_PLCopenXML.xml`: CODESYS V3.5'e doğrudan import edilebilen PLCopenXML paketi (`E_GantryState`, `ST_GantryConfig`, `FB_Gantry`).

## Mevcut Modüller

### `FB_Gantry` (`plcopen/FB_Gantry_PLCopenXML.xml`)
- **Topoloji:** Sanal Master (`io_VirtualMaster`) üzerinden `io_Master` (`X` veya `Y`) ve `io_Slave` eksenlerinin `1:1` `MC_GearIn` kuplajı.
- **Durum Makinesi:** `E_GantryState` (`CASE` tabanlı, minimum `ENUM` kullanımı), First-Out hata kilitleme (`o_udiErrorID`) ve okunabilir metin çıkışı (`out_ErrorString`).
- **Home Davranışı:**
  - `i_bHomed = TRUE`: Fiziksel Slave toplama (`GANTRY_ALIGN_SLAVE`) + `VirtualMaster` pozisyon eşitleme.
  - `i_bHomed = FALSE`: Fiziksel hareket olmadan `VirtualMaster` ve `Slave` yazılımsal pozisyon eşitleme (`MC_SetPosition`).
- **Güvenlik ve `NcReset`:** Sürekli Skew izleme, arıza anında akıllı senkron / bağımsız QuickStop (`GANTRY_FAULT_STOP`), tek tetikle otomatik retry'lı `MC_Reset` ve `i_bEnable` aktifse otomatik yeniden kuplaj.

### Uygulanan SoftMotion Düzeltmeleri
- `SMC_AXIS_STATE.disabled` → `SMC_AXIS_STATE.power_off` (`SM3_Basic` enum uyumluluğu).
- Senkron duruşta 1 çevrim gecikmeyi önlemek için `_fbStopVirtual` çağrısı `_fbGearInMaster`/`_fbGearInSlave` öncesine alındı.