# PROFESSIONAL_RELEASE_APK_REPORT.md — 9.7 Professional Release APK Build Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Bosqich:** `9.7 — Professional Release APK Build`  
**Dvigatel & Toolchain:** `Godot Engine v4.7.2.stable.official.ed1daf0bf` Standard | OpenJDK `17.0.21.1+2` | Android SDK (`build-tools;35.0.1`, `platforms;android-35`, `ndk;28.1.13356709`)  
**Holat:** **`PASS` (Imzolangan ARM64 Release APK qurildi va verifikatsiyadan o‘tdi; Real qurilmada Release APK sinovi = `PENDING`; AAB / Play Store = `NOT BUILT` [`10-bosqich`])**

---

## 1. Asosiy Build Natijalari

| Parametr | O‘lchangan Qiymat |
|---|---|
| **Yakuniy Release APK Manzili** | `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.1_arm64_release.apk` |
| **Fayl Hajmi** | **`37,058,425 B`** / **`37.06 MB`** / **`35.34 MiB`** |
| **Debug (`v1.0.1`) ga Nisbatan Farq** | **`-1,810,911 B`** (`-1.81 MB` / `-1.73 MiB`, **`-4.66%`**) |
| **SHA-256** | `002AC77D92E78523D5CA57F6BFECD62B0C71AF0F166897A28BA84BF45CF91004` |
| **Build Komandasi & Holati** | `--export-release "Android Release ARM64"` -> **`BUILD_EXIT=0`**, **`11 s`** (`2026-12-07 20:37:43`) |
| **Package ID / App Label** | `com.oripov.cyberrunner` / `CYBER RUNNER` |
| **Version Name / Version Code** | **`1.0.1`** / **`3`** |
| **Arxitektura & Min/Target SDK** | `arm64-v8a` only | `minSdk=24` | `targetSdk=36` | OpenGL ES `3.0` (`gl_compatibility`) |
| **Debugging Holati** | `android:debuggable` yo‘q (`false`); `1` optimallashtirilgan `classes.dex` |
| **Release Imzo (`apksigner`)** | `EXIT=0` (`APK Signature Scheme v2 + v3`), `CN=Abduqodir, OU=CYBER RUNNER, O=Abduqodir, L=Tashkent, C=UZ` (`SHA-256: 6e0b563a89ebada0dd8645ca19b97ed9446718156a8225c5eaf2b40057e7694b`) |

---

## 2. Xavfsizlik, Keystore va Backup Tartibi

- **Incremental Backup:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_INCREMENTAL_971_20261207_202943` (`7` fayl, `92,820 B`). Oldingi `851`–`962` backuplar, `CYBER_RUNNER_v1.0.0_arm64_debug.apk` va `CYBER_RUNNER_v1.0.1_arm64_debug.apk` (`38,869,336 B`) saqlandi.
- **Release Keystore (`cyber_runner_release.jks`):** Git repodan tashqarida (`D:\DevelopmentTools\SigningKeys\CYBER_RUNNER\cyber_runner_release.jks`, `4,436 B`) foydalanuvchi kiritgan maxfiy maskalangan parol orqali yaratildi (`PKCS12`, `RSA 4096-bit`, `SHA256withRSA`, `50 yil`).
- **Maxfiy Ma’lumot Himoyasi:** [export_presets.cfg](export_presets.cfg) da `keystore/release_password=""` bo‘sh qoldirildi; parol kodga, logga, hisobotga yoki Git ga yozilmadi. Build paytida faqat joriy Windows foydalanuvchisi DPAPI tokenidan (`release_signing.dpapi`) xotiradagi `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` o‘zgaruvchisiga vaqtincha uzatildi va `finally` blokida tozalandi ([RELEASE_SIGNING_RECOVERY_GUIDE.md](RELEASE_SIGNING_RECOVERY_GUIDE.md)).

---

## 3. Regressiya, Sifat va Tarqatish Holati

- **Release APK Audit (`verify_release_apk_971.ps1`):** **`41/41 PASS`** (`0 fail`).
- **Godot Regressiya Suite:** **`32/32` skript `PASS`** (shu jumladan `42/42` `9.6` UX/lokalizatsiya, `106/106` `921`, `114/114` `931`, `809/809` `848`, `709/709` `854`, `186/186` `855`), jami **`33/33` skript `PASS`**.
- **Sahnalar & UI & Benchmark:** **`35/35` sahna `PASS`** (`0` orphan), **`24/24` mobil benchmark `PASS`**, **`50/50` Responsive + `300/300` Safe Area `PASS`**, `6/6` OpenGL `20:9` (`1600×720`) vizual preview **`EXIT=0`**.
- **Tarqatish Holatlari:**
  - Android Release APK Sideload: **`READY`** (real telefonda Release APK sinovi = `PENDING`)
  - Private GitHub Repository: **`READY`** (`git commit`/`push` bajarilmagan)
  - Public GitHub Source Redistribution: **`NOT READY`** (**CraftPix Free License** xom PNG cheklovi)
  - Google Play (`AAB` / Play Console): **`NOT BUILT / 10-BOSQICH`** (`8.2.5–8.2.7` audio vazifalari `DEFERRED`)
