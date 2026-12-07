# ACTUAL_APK_SIZE_REPORT.md — 9.4 Haqiqiy Debug APK Hajm Tahlili

**APK:** `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.0_arm64_debug.apk`  
**Haqiqiy Umumiy Hajm:** **`38,869,336 B`** = **`38.87 MB`** = **`37.07 MiB`** (`755` ZIP yozuvi)

---

## 1. Tarkibiy Qismlar Bo‘yicha Aniq O‘lchovlar (Compressed vs Uncompressed)

| Tarkibiy Qism | Fayllar Soni | Compressed APK Ichida | Uncompressed Hajm | APK Ulushi (%) |
|---|---:|---:|---:|---:|
| **ARM64 Native Libs (`lib/arm64-v8a/`)** | `2` | **`25,920,129 B` (`24.72 MiB`)** | `77,555,944 B` (`73.96 MiB`) | `66.69%` |
| **Gameplay Audio (`78` `.sample` + `3` `.oggvorbisstr`)** | `81` | **`8,947,090 B` (`8.53 MiB`)** | `9,256,587 B` (`8.83 MiB`) | `23.02%` |
| **Android DEX (`classes.dex`–`classes13.dex`)** | `13` | **`2,159,373 B` (`2.06 MiB`)** | `6,173,480 B` (`5.89 MiB`) | `5.56%` |
| **GDScript / Scenes / Tres / Shader / Meta** | `412` | **`577,809 B` (`0.55 MiB`)** | `640,298 B` (`0.61 MiB`) | `1.49%` |
| **Android `res/` & `AndroidManifest.xml`** | `71` | **`434,071 B` (`0.41 MiB`)** | `452,338 B` (`0.43 MiB`) | `1.12%` |
| **Branding Assets (`app_icon`, `boot_splash`, adaptive)** | `12` | **`390,982 B` (`0.37 MiB`)** | `391,166 B` (`0.37 MiB`) | `1.01%` |
| **ZIP Alignment + `apksigner` v2/v3 Signing Overhead** | — | **`158,153 B` (`0.15 MiB`)** | — | `0.41%` |
| **Gameplay `.ctex` (`148` PNG + `icon.svg`)** | `149` | **`156,768 B` (`0.15 MiB`)** | `156,768 B` (`0.15 MiB`) | `0.40%` |
| **Signing `META-INF/` (`ANDROIDD.*`, `MANIFEST.MF`)** | `3` | **`78,403 B` (`0.07 MiB`)** | `202,526 B` (`0.19 MiB`) | `0.20%` |
| **Runtime Licenses (`assets/licenses/*.txt`)** | `3` | **`34,642 B` (`0.03 MiB`)** | `109,075 B` (`0.10 MiB`) | `0.09%` |
| **Kotlin Builtins & `DebugProbesKt.bin`** | `9` | **`11,916 B` (`0.01 MiB`)** | `33,801 B` (`0.03 MiB`) | `0.03%` |
| **JAMI HAQIQIY DEBUG APK** | **`755`** | **`38,869,336 B` (`37.07 MiB`)** | **`94,971,983 B` (`90.57 MiB`)** | **`100%`** |

---

## 2. 9.3 Taxmini Bilan Taqqoslash & Release APK Taxmini

- **9.3 Debug Taxmini vs Haqiqiy Natija:** Taxmin **`~38.3 – 40.0 MiB`** edi; haqiqiy Debug APK **`37.07 MiB` (`38.87 MB`)** chiqdi (taxminning quyi chegarasidan `~1.23 MiB` ixcham).
  - *Sababi:* `android_debug.apk` shabloni ichida `lib/arm64-v8a/` (`27.03 MiB`) va `DEX` (`2.29 MiB`) siqilishi Godot `apksigner` qayta paketlashida kuchliroq Deflate bilan `24.72 MiB` + `2.06 MiB` (`-2.54 MiB`) gacha siqilgan.
- **Release APK Taxmini (`NOT BUILT YET — PENDING 9.7`):** Debug bilan bir xil Deflate nisbatida ARM64 Release shabloni (`lib` + `DEX` ~`22.8–23.5 MiB`) + o‘yin aktivlari (~`10.1 MiB`) bilan **`~33.0 – 34.5 MiB`** atrofida bo‘lishi kutiladi *(Release APK `9.4` da qurilmadi)*.
- Sifatni saqlash qoidasi tufayli sun’iy `29 MB` chegarasi uchun hech qanday audio/grafik pasaytirish qilinmadi.
