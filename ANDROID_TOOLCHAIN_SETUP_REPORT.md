# ANDROID_TOOLCHAIN_SETUP_REPORT.md — 9.1 Android Toolchain O‘rnatish Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Bosqich:** `9.1-BOSQICH: Professional Android Toolchain Setup`  
**Holat:** **TEXNIK JIHATDAN YAKUNLANDI (`PASS` — production `export_presets.cfg` va APK/AAB yaratilmadi; `9.2` boshlanmadi)**

---

## 1. Dastlabki Backup va Muhit Himoyasi
- **Pre-Toolchain Snapshot:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209`
  - **`cyberrunner/`:** `1,973` fayl / `30,074,101 B` (`SHA256_MANIFEST.csv`: **`MISMATCH=0`**, **`MISSING=0`**).
  - **Editor Settings & User Data:** `editor_settings-4.7.tres`, `projects.cfg`, `recent_dirs`, real `%APPDATA%\Godot\app_userdata\CYBER RUNNER\progress.cfg` (`65 B`, `SHA-256: 4F99E602D47BC4F38D107980311CF2E86C41FDD8A4B0BFD0F768DFCF28D4B862`) va `env_vars_before_911.json` saqlandi.
- **Disk Bo‘sh Joyi (O‘rnatishdan keyin):** `C:` = `23.98 GB` (`28.83 GB` edi), `D:` = `204.02 GB` (`206.82 GB` edi).

---

## 2. Rasmiy Yuklash Manbalari, Hashlar va Disk Hajmlari

| Komponent | Rasmiy Manba | O‘rnatish Manzili | Yuklangan Hajm / Hash | Diskdagi Hajm |
|---|---|---|---|---|
| **Godot `4.7.2-stable` Standard** | `https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_win64.exe.zip` | `D:\DevelopmentTools\Godot\4.7.2-standard\` | `86,013,866 B` (`SHA-512 MATCH: 83decd58...`) | `2` fayl / `181,057,040 B` (`172.67 MiB`) |
| **Godot `4.7.2-stable` Export Templates** | `https://downloads.godotengine.org/?version=4.7.2&flavor=stable&slug=export_templates.tpz&platform=templates` (`godot-releases.nbg1.your-objectstorage.com`) | `C:\Users\Abduqodir\AppData\Roaming\Godot\export_templates\4.7.2.stable\` | `1,281,349,702 B` (`SHA-512 MATCH: ca4d71c4...`) | `35` fayl / `2,072,248,588 B` (`1,976.25 MiB`) |
| **Eclipse Adoptium OpenJDK 17 LTS** | `https://api.adoptium.net/v3/assets/latest/17/hotspot?os=windows&architecture=x64&image_type=jdk&vendor=eclipse` (`jdk-17.0.21.1+2`) | `D:\DevelopmentTools\Java\jdk-17.0.21.1+2\` | `191,150,540 B` (`SHA-256 MATCH: EAFBA094...`) | `492` fayl / `318,072,479 B` (`303.34 MiB`) |
| **Android Command-line Tools (`22.0`)** | `https://dl.google.com/android/repository/commandlinetools-win-15859902_latest.zip` | `D:\DevelopmentTools\Android\Sdk\cmdline-tools\latest\` | `155,655,386 B` (`SHA-256: 90AE805D...`) | Android SDK tarkibida |
| **Android SDK Paketlari** | `sdkmanager.bat` (Google Android Repository) | `D:\DevelopmentTools\Android\Sdk\` | Paketlar onlayn o‘rnatildi (`PACKAGES_INSTALL_EXIT=0`) | `21,486` fayl / `2,752,887,917 B` (`2,625.36 MiB`) |
| **Yuklash Kesh Arxivlari** | `_downloads/` | `D:\DevelopmentTools\_downloads\` | `7` ta rasmiy fayl (`SHA512-SUMS`, JSON, HTML, `.zip/.tpz`) | `1,714,722,505 B` (`1,635.29 MiB`) |

> Mavjud `Godot v4.7.2-stable_mono_win64` (`D:\Tizim\Gadot\Godot_v4.7.2-stable_mono_win64\`) o‘chirilmadi va saqlandi.

---

## 3. O‘rnatilgan SDK Paketlari & Litsenziyalar
Foydalanuvchi roziligi (`LICENSES_EXIT=0` — Google Android SDK License Agreement) bilan quyidagilar o‘rnatildi:
- `cmdline-tools;22.0` (`D:\DevelopmentTools\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat` — ichma-ich `cmdline-tools/cmdline-tools` regressiyasisiz)
- `platform-tools` (`37.0.3` — `adb 1.0.41` / `37.0.3-16887417`)
- `build-tools;35.0.1` (`35.0.1` — `apksigner 0.9`, `aapt2 2.19-12874835`)
- `platforms;android-35` (`2` — `android.jar` mavjud)
- `cmake;3.10.2.4988404` (`3.10.2`)
- `ndk;28.1.13356709` (`28.1.13356709`)

> **9.2 Gradle/AAB Muhim Qaydi (`android_source.zip/config.gradle`):** Godot `4.7.2-stable` Android shablonining `config.gradle` faylida `androidGradlePlugin: '8.6.1'`, `minSdk: 24`, `javaVersion: VERSION_17`, shuningdek custom Gradle build (`use_gradle_build=true` / AAB) uchun `compileSdk: 36`, `targetSdk: 36`, `buildTools: '36.1.0'`, `ndkVersion: '29.0.14206865'` ko‘rsatilgan. Legacy prebuilt APK (`use_gradle_build=false`) hozirgi paketlar bilan ishlaydi; agar 9.2 da Gradle/AAB ishlatilsa, 36/29 paketlarni qo‘shish yoki versiya parametrlash kerak bo‘ladi.

---

## 4. Environment Variables & Godot Editor Settings
- **User Environment Variables (mavjud `User PATH` saqlanib oxiriga qo‘shildi; `Machine PATH` o‘zgartirilmadi):**
  - `JAVA_HOME = D:\DevelopmentTools\Java\jdk-17.0.21.1+2`
  - `ANDROID_HOME = D:\DevelopmentTools\Android\Sdk`
  - `ANDROID_SDK_ROOT = D:\DevelopmentTools\Android\Sdk`
  - `User PATH` ga qo‘shilgan kataloglar:
    - `D:\DevelopmentTools\Java\jdk-17.0.21.1+2\bin`
    - `D:\DevelopmentTools\Android\Sdk\platform-tools`
    - `D:\DevelopmentTools\Android\Sdk\cmdline-tools\latest\bin`
    - `D:\DevelopmentTools\Android\Sdk\build-tools\35.0.1`
- **Godot Editor Settings (`%APPDATA%\Godot\editor_settings-4.7.tres`):**
  - `export/android/java_sdk_path = "D:/DevelopmentTools/Java/jdk-17.0.21.1+2"`
  - `export/android/android_sdk_path = "D:/DevelopmentTools/Android/Sdk"`
  - `export/android/debug_keystore = "C:/Users/Abduqodir/AppData/Roaming/Godot/keystores/debug.keystore"` (`DEBUG_KEYSTORE_EXISTS=False` — `9.2` ga qoldirildi; release keystore yaratilmadi).
  - Editor sozlamalarini tahrirlash vaqtida ochiq Godot Mono jarayoni yo‘q edi (`GODOT_PROCS=0`).

---

## 5. Aniqlangan Muammolar va Yechimlar
1. **`System32\curl.exe` TLS & `WebClient` Timeout:** `System32\curl.exe` `SEC_E_UNTRUSTED_ROOT` xatosi berdi va GitHub CDN single-stream tezligi sekinlashdi -> `.NET HttpWebRequest` + `downloads.godotengine.org` rasmiy mirrorda `8` oqimli `Range` yuklovchiga o‘tkazildi (`SHA-512`/`SHA-256` 100% tasdiqlandi).
2. **`sdkmanager` o‘z-o‘zini (`cmdline-tools;latest`) qayta yozish xatosi:** `cmdline-tools\latest` allaqachon o‘rnatilgan katalogdan ishga tushirilganda `latest-2` xatosi chiqdi (`PACKAGES_INSTALL_EXIT=1`) -> qolgan 5 paket alohida o‘rnatilib `PACKAGES_INSTALL_EXIT=0` va `cmdline-tools;22.0` (`source.properties`) saqlandi.
3. **Izolyatsiyalangan `export_presets.cfg` UTF-8 BOM (`LOW-911-1`):** PowerShell `[Text.Encoding]::UTF8` BOM yozgani uchun Godot staging `--export-pack "Android"` da preseti tanimadi -> UTF-8 no-BOM bilan qayta yozilganda `stage_911.pck` (`10,165,276 B`, `STANDALONE_STD_PCK_EXIT=0`) muvaffaqiyatli o‘tdi. **`9.2` da `export_presets.cfg` albatta BOM-siz UTF-8 da yozilishi shart.**
