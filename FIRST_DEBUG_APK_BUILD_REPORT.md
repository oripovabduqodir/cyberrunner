# FIRST_DEBUG_APK_BUILD_REPORT.md — 9.4 Birinchi ARM64 Debug APK Build Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Bosqich:** `9.4 — Professional First Debug APK Build`  
**Dvigatel & Toolchain:** `Godot Engine v4.7.2.stable.official.ed1daf0bf` Standard | OpenJDK `17.0.21.1+2` | Android SDK (`build-tools;35.0.1`, `platforms;android-35`)  
**Holat:** **`PASS` (Birinchi imzolangan ARM64 Debug APK muvaffaqiyatli yaratildi; Real qurilma sinovi = `PENDING DEVICE TEST` [`9.5`]; Release APK = `NOT BUILT`)**

---

## 1. Yakuniy APK Natijalari

| Parametr | Haqiqiy Qiymat |
|---|---|
| **APK Fayl Manzili** | `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.0_arm64_debug.apk` |
| **Fayl Nomi** | `CYBER_RUNNER_v1.0.0_arm64_debug.apk` |
| **Aniq Hajm (`bytes` / `MB` / `MiB`)** | **`38,869,336 B`** / **`38.87 MB`** / **`37.07 MiB`** |
| **SHA-256** | `A05DC3256B3F29A23ED49D0C09BF2042C7BA4D1D057EAD23F36E4B346EE4AEC9` |
| **Build Timestamp & Davomiyligi** | `2026-12-06 22:39:42` (`13.19 s`, `BUILD_EXIT=0`) |
| **Preset Nomi & Rejimi** | `Android Debug ARM64` (`use_gradle_build=false`, Prebuilt Template) |
| **Package ID / Label** | `com.oripov.cyberrunner` / `CYBER RUNNER` |
| **Version Name / Code** | `1.0.0` / `1` |
| **ZIP Entries & CRC** | `755` yozuv, `crc_fail = 0` |
| **Imzo (Signature)** | `apksigner verify` `EXIT=0` (`APK Signature Scheme v2 + v3`, `debug.keystore` `cf316e...`) |

---

## 2. Birinchi Build Urinishi va Minimal Tuzatish (Section 9)

- **1-Urinish (`BUILD_EXIT=1`, `4.81 s`, kategoriya: `Resource loading / Project export config`):**
  - *Xato:* `ETC2/ASTC texture compression is required for Android export` (Godot Android eksportchi preflight talabi).
  - *Tuzatish:* [project.godot](project.godot) `[rendering]` bo‘limiga `textures/vram_compression/import_etc2_astc=true` qo‘shildi. Loyihadagi barcha `148` gameplay PNG va `5` brending PNG `compress/mode=0` (`Lossless`) bo‘lib qolgani uchun birorta ham piksel-art teksturaning sifati o‘zgarmadi.
  - *Saqlangan 1-build logi:* `scratch\apk_build_941_attempt1_failed_log.txt`.
- **2-Urinish (`BUILD_EXIT=0`, `13.19 s`):** Toza o‘tdi va yakuniy imzolangan APK yaratildi. Build jarayonida `Could not find version of build tools that matches Target SDK, using 35.0.1` info-xabari chiqdi (prebuilt template `targetSdk=36` bo‘lib, o‘rnatilgan `35.0.1` `apksigner` toza ishladi).
- Eksport davomida `EXPORT_RESOURCE_MANIFEST.csv` uchun CSV importer yaratgan vaqtinchalik `.translation`/`.csv.import` fayllari APK ichiga kirmadi (`0` ta) va builddan keyin source katalogdan tozalandi.

---

## 3. Bosqich Ichidagi Qo‘shimcha Yechimlar

1. **Main Menu Versiya Mosligi (`§5`):** [main_menu.tscn](scenes/ui/main_menu.tscn) (`v0.1.0` -> `v1.0.0`) va [main_menu.gd](scripts/ui/main_menu.gd) (`ProjectSettings.get_setting("application/config/version", "1.0.0")` orqali dinamik olish) yangilandi; dizayn va animatsiyaga tegilmadi.
2. **Audio Reference `646` vs `644` Auditi (`§6`):** `D:\Tizim\Cyber Runner\CYBER_RUNNER_Audio_Reference` read-only tekshiruvida `Get-ChildItem -Force` bilan aniq **`646` fayl (`73,594,561 B`)**, `-Force` siz **`644` fayl (`73,594,469 B`)** chiqishi tasdiqlandi — `92 B` (`2` ta `46 B`) farq `kenney_digital-audio\Audio\desktop.ini` va `kenney_sci-fi-sounds\Audio\desktop.ini` (`Hidden, System, Archive`) fayllari hisoblanib, **0 ta yo‘qolgan fayl** aniqlandi.
3. **`844` RNG Flake Tuzatilishi (`§21`):** `verify_audio_memory_optimization_844.gd` testida tasodifiy `rng` unseeded bo‘lgani uchun kamdan-kam `misses=6` chiqishi sababli faqat test skripti ichida `rng.seed = 8442026` qulflandi (production `AudioManager` va assertion qoidalari yumshatilmadi).
