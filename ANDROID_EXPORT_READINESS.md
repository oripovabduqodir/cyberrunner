# ANDROID_EXPORT_READINESS.md — 9.7 Release APK Build & Android Tayyorlik Auditi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Bosqich:** `9.7 — Professional Release APK Build (Yakunlangan & Verifikatsiyalangan Release APK)` *(Real telefonda Release APK sinovi = `PENDING`; Google Play AAB = `NOT BUILT` [`10-bosqich`])*

---

## 1. Yakuniy Tayyorgarlik Qarorlari (5 Mustaqil Holat)

| Yo‘nalish | Qaror / Holat | Asosiy Sabab va Dalillar |
|---|---|---|
| **Android Toolchain & Identity (`9.1–9.3`)** | **PASS (`READY`)** | `Godot 4.7.2` Standard + OpenJDK `17.0.21.1+2` + Android SDK + Export Templates (`4.7.2.stable`) + Original Cyborg Helmet & Boot Splash |
| **Debug APKs (`v1.0.0`, `v1.0.1` `code=2`)** | **PASS (`BUILT & RETAINED`)** | `CYBER_RUNNER_v1.0.0_arm64_debug.apk` & `CYBER_RUNNER_v1.0.1_arm64_debug.apk` (`38,869,336 B`, `debug.keystore`), `9.6.1` da foydalanuvchi amaliy Redmi Note 11 sinovi tasdiqlangan |
| **Release ARM64 APK (`9.7`, `v1.0.1` `code=3`)** | **PASS (`BUILT & VERIFIED`)** | `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.1_arm64_release.apk` (**`37,058,425 B` / `37.06 MB` / `35.34 MiB`**, `SHA-256: 002AC77D...`, `746` yozuv, `crc_fail=0`), `RSA 4096` Release Keystore (`v2+v3` `6e0b563a...`), `debuggable` yo‘q (`false`), `minSdk=24`, `targetSdk=36`, `0` permission, `zipalign -P 16` + `16 KB` ELF `PT_LOAD`, `41/41` `971` + `32/32` regressiya (`33/33` jami) `PASS` ([PROFESSIONAL_RELEASE_APK_REPORT.md](PROFESSIONAL_RELEASE_APK_REPORT.md), [RELEASE_APK_VERIFICATION_REPORT.md](RELEASE_APK_VERIFICATION_REPORT.md)) |
| **Real Release Device Test & Google Play (`AAB`)** | **`PENDING` / `NOT BUILT`** | `adb devices -l` = `NO_DEVICE_CONNECTED`; instrumental `v1.0.1` FPS/PSS/thermal o‘lchovlari & Release APK telefonda sinovi `PENDING`; `AAB` & Play Store `10-bosqich`da |
| **Public GitHub Source / Private Repo** | **`NOT READY` / `READY`** | **CraftPix Free License** xom PNG larni public repoda tarqatishga ruxsat bermaydi (`8.2.5–8.2.7 DEFERRED`) |

---

## 2. Dvigatel va Toolchain Auditi (Haqiqiy Muhit Tekshiruvi)

| Tekshiruv Bandi | O‘lchangan Holat | Izoh va 9-Bosqich Tavsiyasi |
|---|---|---|
| **Godot Executable (Android Toolchain)** | **`D:\DevelopmentTools\Godot\4.7.2-standard\Godot_v4.7.2-stable_win64_console.exe` (`4.7.2.stable.official.ed1daf0bf`)** | Standard build o‘rnatildi (`0` `.NET` xato); mavjud Mono (`D:\Tizim\Gadot\...`) ham saqlangan |
| **Loyihadagi C# / .NET Fayllar** | **`.cs = 0`, `.csproj = 0`, `.sln = 0`** (`46` GDScript-only) | [project.godot](project.godot) dan keraksiz `[dotnet] project/assembly_name="cyberrunner"` olib tashlandi; `"C#"` feature yo‘q |
| **Mono vs Standard Moslik** | **`PASS` (Godot 4.7.2 Standard tanlandi)** | Standard build ostida `29/29` skript, `35/35` sahna va standalone `.pck` (`33/33`) muvaffaqiyatli o‘tdi ([GODOT_STANDARD_COMPATIBILITY_REPORT.md](GODOT_STANDARD_COMPATIBILITY_REPORT.md)) |
| **Export Templates (`4.7.2.stable` Standard)** | **`35` ta fayl (`1,976.25 MiB`)** (`%APPDATA%\Godot\export_templates\4.7.2.stable\`) | `android_debug.apk` (`129`), `android_release.apk` (`121`), `android_source.zip` (`161`) mavjud va SHA-512 tasdiqlangan |
| **Android SDK (`ANDROID_HOME` / `ANDROID_SDK_ROOT`)** | **`D:\DevelopmentTools\Android\Sdk` (`2,625.36 MiB`)** | `cmdline-tools;22.0`, `platform-tools` (`37.0.3`), `build-tools;35.0.1`, `platforms;android-35`, `cmake;3.10.2.4988404`, `ndk;28.1.13356709` |
| **JDK (`JAVA_HOME` / `java` / `javac` / `keytool`)** | **`D:\DevelopmentTools\Java\jdk-17.0.21.1+2` (`Temurin-17.0.21.1+2`)** | `java`/`javac 17.0.21.1` & `keytool.exe` yangi shell va `editor_settings-4.7.tres` da tasdiqlangan |
| **ADB (`adb`)** | **`D:\DevelopmentTools\Android\Sdk\platform-tools\adb.exe` (`37.0.3`)** | `adb devices -l` ishlaydi (`NO_DEVICE_CONNECTED`) |
| **`export_presets.cfg` & `debug.keystore`** | **`PASS` (`Android Debug ARM64`, `com.oripov.cyberrunner`)** | BOM-siz UTF-8 preset + repo tashqarisidagi `debug.keystore` (`2,666 B`) tasdiqlandi; output `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.0_arm64_debug.apk` |

---

## 3. Dvigatel, Grafika, UI va Lifecycle Mosligi (`project.godot`)

- **Renderer:** `rendering/renderer/rendering_method="gl_compatibility"` va `renderer/rendering_method.mobile="gl_compatibility"` — OpenGL ES 3.0 darajasidagi mobil GPU lar uchun mos tanlov.
- **Shaderlar:** Yagona `1` ta custom fragment shader ([omega_x_cyber.gdshader](shaders/omega_x_cyber.gdshader), `39` qator) — branchsiz, `canvas_item` darajasida yengil. `GPUParticles2D = 0`, barchasi `CPUParticles2D`.
- **Ekran va Masshtablash:** `1280×720`, `stretch/mode="canvas_items"`, `stretch/aspect="expand"`, `default_texture_filter=0` (`Nearest`), `window/handheld/orientation=4` (`Sensor Landscape`).
- **Fizika:** `physics_ticks_per_second = 60` (`LOW 30 FPS`, `MEDIUM 60 FPS`, `HIGH 60 FPS`, `CUSTOM` profillarining barchasida saqlangan).
- **Lifecycle:** `AppLifecycleState` (`FOREGROUND_ACTIVE`, `FOREGROUND_PAUSED`, `BACKGROUND_SUSPENDED`, `TRANSITIONING`, `SHUTTING_DOWN`), `set_quit_on_go_back(false)`, avto-pauza, Manual Resume, Audio suspend va atomik `.tmp` saqlash joriy etilgan.
- **Tarmoq va Ruxsatlar:** 100% **Offline gameplay**. Onlayn SDK/reklama/telemetriya yo‘q — Android da minimal standart ruxsatlardan tashqari qo‘shimcha maxsus ruxsat talab qilinmaydi.

---

## 4. 9-Bosqich Android Eksport Sozlamalari Uchun Tavsiyalar

1. **Package Identifier:** Masalan `com.cyberrunner.lastresistance` (yoki rasmiy developer domeni asosida noyob reverse-DNS ID).
2. **Version Name / Version Code:** `version/name = "0.8.4"` (yoki `"1.0.0-rc1"`), `version/code = 1` (har test/relizda qat’iy oshirib boriladigan butun son).
3. **ABI / Arxitektura:** **`arm64-v8a`** majburiy (Google Play 64-bit talabi); agar eski 32-bit Android telefonlarda sinov zarur bo‘lsa `armeabi-v7a` qo‘shimcha sifatida yoqilishi mumkin.
4. **Release Eksport Filtratsiyasi (`exclude_filter` / Tozalash):**
   - Test/diagnostika skriptlari (`verify_*.gd`, `probe_*.gd`) `res://` dan tashqarida (`scratch/`) saqlangan ([DEVELOPMENT_TEST_INVENTORY.md](DEVELOPMENT_TEST_INVENTORY.md)); hujjatlar (`*.md`) va `.gitkeep` uchun `8.5.4` eksport filtrlash ro‘yxati tayyorlandi ([PRE_EXPORT_EXCLUSION_CANDIDATES.md](PRE_EXPORT_EXCLUSION_CANDIDATES.md)).
   - `30` ta `CONFIRMED_UNUSED` PNG (`21` eski placeholder + `9` unused `neon_city/` atlas manbasi) va `.png.import` sidecarlari **Stage `8.5.1` da** (`CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657`), git-tracked `8192`-baytli terminal matn fayli (`sional Graphics and OMEGA-X Boss AIgit push origin main`) hamda `169` ta eskirgan scratch log fayli esa **Stage `8.5.2` da** (`CYBER_RUNNER_REMOVED_FILES_852_20261204_212905`) tashqi arxivga ko‘chirildi.
   - `CYBER_RUNNER_Graphics_Reference/` va `CYBER_RUNNER_Audio_Reference/` tashqi `.gitignore` bilan ajratilgan; eksportga qo‘shilmasligi kerak.

---

## 5. Litsenziya va Repository Gigiyena Auditi

| Element | Joriy Holat | Release / Git Push Ta’siri |
|---|---|---|
| **Kenney Audio (`78` ta WAV — barcha SFX)** | **CC0 1.0 Public Domain** | Stage `8.5.3` da oxirgi `7` ta Plasma WAV ham CC0 Kenney ga almashtirildi (`2,434,292` B); ochiq GitHub & tijoriy APK/AAB uchun 100% ruxsatli ([THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)) |
| **DavidKBD Soundtrack (`3` ta OGG) & Frost Guardian (`chierit`)** | **CC BY 4.0** | Muallif ko‘rsatilgan (`ASSET_CREDITS.md` & `CreditsMenu`); tijoriy va repo tarqatish mos |
| **Warped City (`Ansimuz`) & CraftPix (`67` PNG)** | **CC0 / CraftPix Free License** | Android APK/AAB tarkibida va **Private** GitHub repoda ruxsatli; **Public** GitHub source da xom CraftPix PNG tarqatish taqiqlanadi ([ASSET_LICENSE_MANIFEST.md](ASSET_LICENSE_MANIFEST.md)) |
| **Snake (`F8 Studios`, `7` WAV)** | **ARXIVLANDI & ALMASHTIRILDI (`8.5.3`)** | Runtime dan to‘liq olib tashlandi (`CYBER_RUNNER_REPLACED_AUDIO_853_20261204_215543`) va CC0 Kenney bilan almashtirildi ([AUDIO_REPLACEMENT_REPORT.md](AUDIO_REPLACEMENT_REPORT.md)) |
| **Nested Git & `8192`-baytlik fayl / `30` PNG** | **Hal qilindi (`8.5.1`–`8.5.3`)** | Tashqi `.git` arxivlandi (`CYBER_RUNNER_OUTER_GIT_ARCHIVE_853_20261204_215908`); `cyberrunner/` kanonik Git root ([GIT_REPOSITORY_AUDIT.md](GIT_REPOSITORY_AUDIT.md)) |
| **`.gitignore` & `.godot/`** | **Kengaytirildi (`8.5.3`)** | `.godot/`, `/android/`, `*.apk`, `*.aab`, `*.keystore`, `*.jks`, `export_credentials.cfg`, `*.log`, `*.tmp` chiqarilgan (`git commit`/`push` bajarilmagan) |
