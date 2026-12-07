# FINAL_APK_SIZE_REPORT.md — 9.7 Release vs Debug APK Haqiqiy Hajm Tahlili

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`com.oripov.cyberrunner`, ARM64-v8a)  
**O‘lchangan Sana:** `2026-12-07`

---

## 1. Umumiy Taqqoslash (Debug vs Release `v1.0.1`)

| Ko‘rsatkich | Debug APK (`v1.0.1`, `code=2`) | Release APK (`v1.0.1`, `code=3`) | Farq (`Debug -> Release`) |
|---|---|---|---|
| **Fayl** | `CYBER_RUNNER_v1.0.1_arm64_debug.apk` | `CYBER_RUNNER_v1.0.1_arm64_release.apk` | — |
| **Bayt** | `38,869,336 B` | **`37,058,425 B`** | **`-1,810,911 B`** |
| **MB (SI, `10^6`)** | `38.87 MB` | **`37.06 MB`** | **`-1.81 MB`** |
| **MiB (Binary, `2^20`)** | `37.07 MiB` | **`35.34 MiB`** | **`-1.73 MiB` (`-4.66%`)** |
| **ZIP Entries / CRC** | `755` / `0 fail` | **`746` / `0 fail`** | `-9` (12 ta debug `.dex` kamaydi) |

---

## 2. Bo‘limlar Bo‘yicha Aniq Hajm Taqsimoti (Compressed inside ZIP)

| Kategoriya | Debug (`v1.0.1`) Compressed | Release (`v1.0.1`) Compressed | Release Uncompressed | Farq (Bayt) | Izoh |
|---|---|---|---|---|---|
| **Native kutubxonalar (`lib/arm64-v8a/*.so`)** | `25,920,129 B` (`2` fayl) | **`24,478,799 B`** (`2` fayl) | `72,489,280 B` | **`-1,441,330 B`** | `libgodot_android.so` (`76.18 MB -> 71.11 MB` stripped release), `libc++_shared.so` (`1.37 MB`) |
| **Audio resurslari (`78` `.sample` + `3` `.oggvorbisstr`)** | `8,958,614 B` (`162` fayl) | **`8,958,614 B`** (`162` fayl) | `9,269,726 B` | `0 B` | 100% sifat saqlangan (`3` DavidKBD OGG `8.29 MB` + `78` Kenney CC0 WAV) |
| **Android DEX (`classes.dex`)** | `2,159,373 B` (`13` DEX) | **`1,785,557 B`** (`1` DEX) | `5,135,696 B` | **`-373,816 B`** | Debug ko‘p-dex (`13`) Release da yagona R8/D8 optimallashtirilgan `classes.dex` ga qisqargan |
| **Android resurslari (`res/`, `resources.arsc`, `AndroidManifest.xml`)** | `434,072 B` (`71` fayl) | **`434,068 B`** (`71` fayl) | `452,286 B` | `-4 B` | Adaptive + monochrome icon mipmaplar va Android resurslari |
| **Brending (`boot_splash`, `app_icon`, `adaptive_*`)** | `390,982 B` (`12` fayl) | **`390,982 B`** (`12` fayl) | `391,166 B` | `0 B` | `5` branding PNG va ularning `.ctex`/`.import` yozuvlari |
| **Gameplay skriptlari (`46` `.gdc`)** | `316,437 B` (`46` fayl) | **`316,437 B`** (`46` fayl) | `318,465 B` | `0 B` | Barcha `46` GDScript bytecode saqlangan |
| **Grafika (`148` gameplay PNG + `icon.svg` `.ctex`/`.import`)** | `180,989 B` (`297` fayl) | **`180,989 B`** (`297` fayl) | `186,178 B` | `0 B` | 2D piksel-art `Lossless` (sifat pasaytirilmagan) |
| **Sahnalar, shader, tema & `assets.sparsepck`** | `238,515 B` (`146` fayl) | **`240,123 B`** (`149` fayl) | `315,839 B` | `+1,608 B` | `35` `.scn`, `7` `.tres/.res`, `1` `.gdshader`, `sparsepck` (`64,648 B`) |
| **Imzo & Manifest (`META-INF/*`)** | `78,409 B` (`3` fayl) | **`78,599 B`** (`3` fayl) | `201,990 B` | `+190 B` | `CYBER_RU.SF`, `CYBER_RU.RSA`, `MANIFEST.MF` (v2/v3 APK imzo) |
| **Runtime litsenziyalar (`3` `licenses/*.txt`)** | `34,642 B` (`3` fayl) | **`34,642 B`** (`3` fayl) | `109,075 B` | `0 B` | `GODOT_LICENSE.txt`, `CC_BY_4_0.txt`, `THIRD_PARTY_NOTICES.txt` |

*(Eslatma: jadvalda ZIP entry compressed hajmlari yig‘indisi ~`36.90 MB`, qolgan ~`160 KB` ZIP markaziy katalog/headers, v2/v3 signing block va 16 KB alignment paddingga to‘g‘ri keladi.)*

---

## 3. Taxmin (`33–34.5 MiB` / `9.4: 34.1–35.7 MiB`) Bilan Farq Sababi

- `9.4` bosqichida `CYBER_RUNNER_v1.0.0_arm64_debug.apk` asosida **Release APK `34.1–35.7 MiB`** deb taxmin qilingan edi; haqiqiy o‘lchangan **`35.34 MiB` (`37.06 MB`)** aynan shu `9.4` diapazoni ichida chiqdi.
- Eski ~`33–34.5 MiB` umumiy taxmindan biroz yuqoriroq bo‘lishining sabablari:
  1. **Godot `4.7.2` Prebuilt `android_release.apk` (`libgodot_android.so`):** `24.48 MB` siqilgan ARM64 dvigatel kutubxonasi (`24.02 MB` `libgodot_android.so` + `0.45 MB` `libc++_shared.so`). Debug dan bor-yo‘g‘i `-1.44 MB` yengilroq, chunki prebuilt standart template barcha Godot modullarini saqlaydi (`custom build` qilinmagan).
  2. **Audio & Grafik Sifati 100% Saqlangan:** `3` ta DavidKBD OGG (`8.29 MB`) va `78` ta CC0 WAV + `148` ta Lossless PNG (`5` branding PNG bilan) sifati pasaytirilmadi.
  3. **`9.6` UX/Lokalizatsiya:** O‘zbekcha UTF-8 matnlar va kengaytirilgan mobil UI (`+1.6 KB`).
- **`29 MB` chegarasiga sun’iy siqilmagan:** Faol audio/grafika olib tashlanmagan; Play Store tarqatishida kelajakdagi `AAB` (`9.8`/10-bosqich) va xohishga ko‘ra custom Godot module strip orqali yuklab olish hajmini yanada kamaytirish mumkin.
