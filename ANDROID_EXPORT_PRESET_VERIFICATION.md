# ANDROID_EXPORT_PRESET_VERIFICATION.md — 9.2 Eksport Preset & Konfiguratsiya Tekshiruvi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Preset:** `Android Debug ARM64` ([export_presets.cfg](export_presets.cfg))  
**Test:** `verify_android_export_configuration_921.gd` (`14/14`, `105/105 PASS`, `0` orphan)

---

## 1. Tekshiruv Bandlari Jadvali (Section 17)

| # | Tekshiruv Bandi | Holat | Aniq Dalil |
|---|---|---|---|
| 1 | `export_presets.cfg` mavjud | **`PASS`** | `res://export_presets.cfg` saqlangan (`git` nazorati uchun tayyor, maxfiy kalitsiz) |
| 2 | UTF-8 BOM mavjud emas | **`PASS`** | Dastlabki 3 bayt = `5B 70 72` (`[pr`), `has_bom = false` |
| 3 | Android preset Godot tomonidan tanilgan | **`PASS`** | `ConfigFile.load() == OK` va `--export-pack "Android Debug ARM64"` `EXIT=0` (`0` ogohlantirish) |
| 4 | ARM64 enabled | **`PASS`** | `architectures/arm64-v8a=true` |
| 5 | ARMv7 / x86 / x86_64 disabled | **`PASS`** | `armeabi-v7a=false`, `x86=false`, `x86_64=false` |
| 6 | Prebuilt template mode | **`PASS`** | `gradle_build/use_gradle_build=false`, `gradle_build/export_format=0` (APK) |
| 7 | Android debug template mavjud | **`PASS`** | `%APPDATA%\Godot\export_templates\4.7.2.stable\android_debug.apk` (`127,260,725 B`) |
| 8 | Debug keystore valid | **`PASS`** | `C:\Users\Abduqodir\AppData\Roaming\Godot\keystores\debug.keystore` (`2,666 B`, `PKCS12`, `RSA 2048`, `2054` gacha) |
| 9 | Java SDK Path valid | **`PASS`** | `editor_settings-4.7.tres`: `D:/DevelopmentTools/Java/jdk-17.0.21.1+2` |
| 10 | Android SDK Path valid | **`PASS`** | `editor_settings-4.7.tres`: `D:/DevelopmentTools/Android/Sdk` |
| 11 | Resource filters valid | **`PASS`** | `export_filter=0`, `include_filter="licenses/*.txt"`, `*.translation, EXPORT_*, *.md, *.ps1, *.py` chiqarilgan |
| 12 | Runtime license files valid | **`PASS`** | Barcha 3 fayl `.pck` ichida `SHA-256` mos (`GODOT_LICENSE`, `CC_BY_4_0`, yangilangan `THIRD_PARTY_NOTICES`) |
| 13 | Package identifier valid | **`PASS`** | `package/unique_name="com.oripov.cyberrunner"`, `package/name="CYBER RUNNER"` *(9.3 da yakuniy tasdiqlanadi)* |
| 14 | Version code valid | **`PASS`** | `version/code=1`, `version/name="1.0.0"` |
| 15 | Export output path valid | **`PASS`** | `D:/Tizim/Cyber Runner_Builds/Android/CYBER_RUNNER_v1.0.0_arm64_debug.apk` (repo tashqarida) |
| 16 | Keraksiz permissionlar disabled | **`PASS`** | Barcha `19` permission kaliti `false`, `custom_permissions=[]` |
| 17 | To‘liq APK build & effektif manifest (`aapt2`) | **`PENDING_9.4`** | Stage `9.2` da haqiqiy APK yaratish taqiqlangan (`PCK-only PASS != APK PASS`) |
