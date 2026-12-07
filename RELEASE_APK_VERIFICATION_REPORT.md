# RELEASE_APK_VERIFICATION_REPORT.md — CYBER RUNNER Release APK Verifikatsiya Hisoboti

**Tekshirilgan APK:** `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.1_arm64_release.apk`  
**Verifikatsiya Skripti:** `verify_release_apk_971.ps1` (**`41/41 PASS`, `0 fail`**)  
**Regressiya Suite:** **`32/32` Godot skript `PASS`** (`33/33` jami)

---

## 1. Imzo (`apksigner verify --verbose --print-certs`)

- **Exit Code:** `0` (`Verifies`)
- **APK Signature Scheme:** `v2 = true`, `v3 = true` (`v1 = false`)
- **Signer #1 DN:** `CN=Abduqodir, OU=CYBER RUNNER, O=Abduqodir, L=Tashkent, C=UZ` (`RSA 4096-bit`)
- **Signer #1 Certificate SHA-256:** `6e0b563a89ebada0dd8645ca19b97ed9446718156a8225c5eaf2b40057e7694b`
- **Debug Sertifikatdan Ajratilganligi:** `True` (`debug.keystore` `cf316e0c...` ishlatilmagan; APK ichida private key/keystore fayllari `0` ta)

---

## 2. Android Manifest (`aapt2 dump badging / xmltree / permissions`)

| Tekshiruv | Natija | Izoh |
|---|---|---|
| **Package ID** | `com.oripov.cyberrunner` | Debug bilan bir xil |
| **Application Label** | `CYBER RUNNER` | Saqlangan (`app_icon` mipmaplar bilan) |
| **Version Name / Code** | `1.0.1` / `3` | Debug `v1.0.1` (`code=2`) dan ajratilgan |
| **`android:debuggable`** | **Mavjud emas (`false`)** | `application-debuggable` yo‘q (`dbg_badg=0`) |
| **`<profileable>` Holati** | `android:enabled=true`, `android:shell=true` | Godot 4.7.2 prebuilt `android_release.apk` shablonidan (Play-safe profil/Perfetto ruxsati; `run-as` & xususiy data ochilmaydi) |
| **Remote Debugging / Backup** | `allowBackup=false`, `uses-permission=0` | `ProfileInstallReceiver` faqat `android.permission.DUMP` himoyasiga ega |
| **Native ABI & OpenGL** | `arm64-v8a` | `uses-gl-es: 0x30000` (OpenGL ES 3.0) |
| **Min / Target SDK** | `minSdkVersion='24'` | `targetSdkVersion='36'` (`compileSdkVersion=36`) |
| **Orientation** | `screenOrientation=11` (`sensorLandscape`) | Landscape Left/Right saqlangan |

---

## 3. ZIP, Alignment (`16 KB`), Resurs va Lokalizatsiya Parity

- **ZIP Integrity:** `746` entry, `crc_fail = 0`, `SHA-256 = 002AC77D92E78523D5CA57F6BFECD62B0C71AF0F166897A28BA84BF45CF91004`.
- **`zipalign -c -P 16 -v 4`:** `EXIT=0` (`PASS`).
- **NDK `llvm-readelf` (`lib/arm64-v8a/*.so`):**
  - `libc++_shared.so` (`1,374,336 B`): `PT_LOAD` `0x4000, 0x4000` (**`16 KB PASS`**)
  - `libgodot_android.so` (`71,114,944 B`): `PT_LOAD` `0x4000, 0x4000` (**`16 KB PASS`**)
- **Resurs Parity (`missing_in_release = 0`):** `148` gameplay PNG `.ctex` + `1` `icon.svg` `.ctex` + `5` branding `.ctex` (`app_icon`, `adaptive_*`, `boot_splash`), `78` `.sample` WAV, `3` `.oggvorbisstr`, `35` `.scn`, `46` `.gdc`, `7` `.tres/.res`, `1` `.gdshader`, `25` mipmap icon entry.
- **Litsenziyalar (APK vs Disk SHA-256 = `True`):**
  - `GODOT_LICENSE.txt` (`1,149 B`, `B0435E3B...`)
  - `CC_BY_4_0.txt` (`14,262 B`, `C26DB556...`)
  - `THIRD_PARTY_NOTICES.txt` (`93,664 B`, `DE2B7D34...`)
- **Exclusions (`unwanted = 0`):** `.md`, `.csv`, `.ps1`, `.py`, `.translation`, `scripts/debug/`, `screenshots/`, `app_icon_master.svg`, `*.jks`, `*.keystore`, `*.dpapi`, `export_credentials.cfg`, `settings.cfg`, `progress.cfg`, Snake/F8 fayllari APK ga kirmagan.
- **O‘zbekcha UI & Mobil UX (APK `.scn` + `42/42` UX tekshiruvi):** Eksport qilingan `.scn` fayllar ichida `O‘YNASH`, `SOZLAMALAR`, `DARAJANI TANLASH`, `MUALLIFLAR`, `OTISH`, `SAKRA`, `TEZLAN`, `KESISH`, `QAYTA`, `PAUZA`, `NEON SHAHAR`, `MAXFIY LABORATORIYA`, `SO‘NGGI JANG`, `1-FAZA`, `G‘ALABA`, `O‘YIN TUGADI`, `OMEGA-X` va `188` (`188×188` joystick) tasdiqlandi; `SettingsManager` default `touch_scale = 1.15` (`115%`) saqlangan.
- **Real Qurilma Holati:** `adb devices -l` ulanmagan; Release APK ni haqiqiy telefonda o‘rnatish va sinovdan o‘tkazish = **`PENDING`**.
