# ANDROID_TOOLCHAIN_VERIFICATION.md — 9.1 22-Komponentli Verifikatsiya Matritsasi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Dvigatel:** `Godot Engine v4.7.2.stable.official.ed1daf0bf` (Standard)  
**Test Skripti:** `verify_android_toolchain_911.gd` (`5/5` guruh, `47/47` PASS, `0` orphan) + `run_all_911.ps1` (`29/29` PASS)

---

## 1. 22 Komponent Uchun Yakuniy PASS / FAIL / PENDING Jadvali

| # | Komponent | Holat | Haqiqiy Tekshiruv Dalili / Versiya |
|---|---|---|---|
| 1 | **Godot Standard executable** | **`PASS`** | `D:\DevelopmentTools\Godot\4.7.2-standard\Godot_v4.7.2-stable_win64.exe` & `_console.exe` (`172.67 MiB`, `SHA-512` mos; Mono versiyasi saqlangan) |
| 2 | **Godot engine version** | **`PASS`** | `--version` -> `4.7.2.stable.official.ed1daf0bf`, `Engine.get_version_info()` = `4.7.2-stable (official)` |
| 3 | **GDScript compatibility** | **`PASS`** | `.cs = 0`, `.csproj = 0`, `.sln = 0`, `46` GDScript, `35` `.tscn`, `5` autoload, `0` parse/script error (`29/29` skript `PASS`) |
| 4 | **OpenJDK 17** | **`PASS`** | `D:\DevelopmentTools\Java\jdk-17.0.21.1+2` (`Temurin-17.0.21.1+2`, `SHA-256` mos), `java -version`: `17.0.21.1` |
| 5 | **Java compiler** | **`PASS`** | `javac -version` -> `javac 17.0.21.1` (`JAVA_HOME` & fresh shell `PATH` orqali) |
| 6 | **Keytool** | **`PASS`** | `D:\DevelopmentTools\Java\jdk-17.0.21.1+2\bin\keytool.exe` (`keytool -help` `EXIT=0`; release keystore `9.2` ga qoldirildi) |
| 7 | **Android SDK** | **`PASS`** | `D:\DevelopmentTools\Android\Sdk` (`2,625.36 MiB`), `ANDROID_HOME` va `ANDROID_SDK_ROOT` o‘rnatilgan |
| 8 | **SDK Manager** | **`PASS`** | `D:\DevelopmentTools\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat` (`Pkg.Revision=22.0`, `LICENSES_EXIT=0`, nested papka yo‘q) |
| 9 | **Android Platform 35** | **`PASS`** | `sdkmanager --list_installed`: `platforms;android-35` (`2`), `platforms\android-35\android.jar` mavjud *(9.2 Gradle uchun `config.gradle` dagi `36` eslatmasi qayd etildi)* |
| 10 | **Build Tools 35.0.1** | **`PASS`** | `build-tools;35.0.1` (`apksigner 0.9`, `aapt2 2.19-12874835`) |
| 11 | **Platform Tools** | **`PASS`** | `platform-tools` (`37.0.3`, `D:\DevelopmentTools\Android\Sdk\platform-tools\adb.exe`) |
| 12 | **ADB** | **`PASS`** *(Toolchain)* / **`NO_DEVICE_CONNECTED`** | `adb version` = `1.0.41` (`37.0.3-16887417`), `adb devices -l` ishlaydi (`daemon started`, ulangan telefon hozir yo‘q — toolchain xatosi emas) |
| 13 | **Android NDK** | **`PASS`** | `ndk;28.1.13356709` (`28.1.13356709`, `Sdk\ndk\28.1.13356709` mavjud) |
| 14 | **CMake** | **`PASS`** | `cmake;3.10.2.4988404` (`3.10.2`, `Sdk\cmake\3.10.2.4988404` mavjud) |
| 15 | **Android Debug Template** | **`PASS`** | `C:\Users\Abduqodir\AppData\Roaming\Godot\export_templates\4.7.2.stable\android_debug.apk` (`129` yozuv, `arm64-v8a/armeabi-v7a/x86/x86_64`, `0` Mono DLL) |
| 16 | **Android Release Template** | **`PASS`** | `C:\Users\Abduqodir\AppData\Roaming\Godot\export_templates\4.7.2.stable\android_release.apk` (`121` yozuv, `arm64-v8a/armeabi-v7a/x86/x86_64`, `0` Mono DLL) |
| 17 | **Godot Java SDK Path** | **`PASS`** | `%APPDATA%\Godot\editor_settings-4.7.tres`: `export/android/java_sdk_path = "D:/DevelopmentTools/Java/jdk-17.0.21.1+2"` |
| 18 | **Godot Android SDK Path** | **`PASS`** | `%APPDATA%\Godot\editor_settings-4.7.tres`: `export/android/android_sdk_path = "D:/DevelopmentTools/Android/Sdk"` |
| 19 | **Standard fresh import** | **`PASS`** | Izolyatsiyalangan `CYBER_RUNNER_STD_STAGE_911_20261206_151926`: `--import` `EXIT=0`, `0` warning/error, `461` `.imported` |
| 20 | **Full regression suite** | **`PASS`** | Godot Standard ostida **`29/29` skript `PASS`** (`911: 47/47`, `855: 186/186`, `854: 699/699` ...), **`35/35` sahna**, **`24/24` benchmark**, **`50/50` + `300/300` UI**, `0` orphan |
| 21 | **License compatibility** | **`PASS`** | `102` engine komponenti (`MISSING_IN_NOTICES=0`) + `AndroidX`/`Kotlin 2.1.21` Android template notices ([THIRD_PARTY_NOTICES.txt](licenses/THIRD_PARTY_NOTICES.txt)); `78/78` WAV CC0; Public GitHub Source = `NOT READY` |
| 22 | **Export resource filter readiness** | **`PASS`** | Staging Android preset `--export-pack "Android"` `stage_911.pck` (`10,165,276 B`, `STANDALONE_STD_PCK_EXIT=0`, `33/33`, `sfx=60`); production `export_presets.cfg = False` |

> **Eksport Eslatmasi (`PENDING 9.2`):** Stage `9.1` da **APK/AAB build hali bajarilmagan**, **production `export_presets.cfg` va release keystore yaratilmagan**, real Android qurilma ulanmagan (`NO_DEVICE_CONNECTED` / `PENDING DEVICE TEST`).
