# ANDROID_APK_SIZE_ESTIMATION.md — 9.3 ARM64 APK Hajmi Tahlili & Taxmini

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Dvigatel:** `Godot Engine v4.7.2.stable` Standard (`android_debug.apk` / `android_release.apk`)  
**Eslatma:** **Haqiqiy APK hali qurilmagan (`PENDING 9.4`)** — quyidagi hisob-kitob shablon ZIP baytlari va `9.3` brending bilan o‘lchangan `10,558,800 B` (`10.07 MiB`) PCK o‘lchoviga asoslangan real muhandislik taxminidir.

---

## 1. Template ZIP Komponentlari (Read-Only O‘lchangan Hajmlar)

| Komponent | Debug Template (`android_debug.apk`) | Release Template (`android_release.apk`) | ARM64-only APK ga Kiritilishi |
|---|---:|---:|---|
| **Jami Template ZIP (4 ABI)** | `127,260,725 B` (`121.37 MiB`) | `104,803,333 B` (`99.95 MiB`) | Faqat ARM64 olinadi |
| **`lib/arm64-v8a/` (siqilgan / xom)** | **`28,340,126 B` (`27.03 MiB`)** / `77,555,944 B` | **`24,478,799 B` (`23.34 MiB`)** / `72,489,280 B` | **HA (`arm64-v8a=true`)** |
| **`lib/armeabi-v7a/` (siqilgan / xom)** | `32,411,086 B` / `83,414,452 B` | `25,912,730 B` / `75,901,372 B` | **YO‘Q (`false`, `-30.9 / -24.7 MiB`)** |
| **`lib/x86/` (siqilgan / xom)** | `32,226,848 B` / `92,156,384 B` | `26,639,298 B` / `85,567,984 B` | **YO‘Q (`false`, `-30.7 / -25.4 MiB`)** |
| **`lib/x86_64/` (siqilgan / xom)** | `31,735,164 B` / `82,524,296 B` | `25,835,633 B` / `75,398,760 B` | **YO‘Q (`false`, `-30.3 / -24.6 MiB`)** |
| **`*.dex` (siqilgan / xom)** | **`2,397,174 B` (`2.29 MiB`)** / `6,173,480 B` | **`1,785,557 B` (`1.70 MiB`)** / `5,135,696 B` | **HA** |
| **Android `res/` & `manifest` (siqilgan)** | **`130,380 B` (`0.12 MiB`)** | **`132,029 B` (`0.13 MiB`)** | **HA** |

---

## 2. O‘yin Resurslari (`PCK` = `10,558,800 B` / `10.07 MiB`) & APK Overhead
- `9.2` (`10,167,036 B`) ga nisbatan `+391,764 B` (`+0.37 MiB`) o‘sish `5` ta original brending PNG (`app_icon.png`, `boot_splash.png` va adaptive qatlamlar) lossless sifatida qo‘shilgani hisobiga to‘g‘ri keladi (`app_icon_master.svg` PCK dan chiqarilgan).
- `Android` eksportida Godot resurslarni APK ichidagi `assets/` ga joylaydi (ZIP siqish WAV/GDScript/SCN/TXT larni biroz kichraytiradi, oldindan siqilgan `.ctex`/OGG lar esa deyarli xom hajmda saqlanadi -> taxminan `~8.8–10.2 MiB` + mipmap ikonka resurslari).
- ZIP alignment (`zipalign`) va APK v2/v3 imzo (`apksigner`) overheadi: **`~0.1–0.3 MiB`**.

---

## 3. Taxminiy ARM64-Only APK Hajmi Diapazoni

| Variant | Kutubxonalar + DEX + Res | O‘yin Aktivlari + Overhead | Asoslangan Taxminiy Diapazon | Izoh |
|---|---:|---:|---:|---|
| **ARM64 Debug APK (`9.4`)** | `29.44 MiB` (`30.87 MB`) | `~8.9–10.5 MiB` | **`~38.3 – 40.0 MiB` (`~40.2 – 41.9 MB`)** | Debug symbol/profileable bor; SDK/JDK/backuplar APK ga kirmaydi |
| **ARM64 Release APK (`9.7`)** | `25.17 MiB` (`26.39 MB`) | `~8.9–10.5 MiB` | **`~34.1 – 35.7 MiB` (`~35.8 – 37.4 MB`)** | `4` ABI umumiy (~`115–137 MiB`) APK dan ~`70%` ixcham |

> **Texnik Izoh (`~29 MB` Haqida):** Rasmiy Godot `4.7.2` Standard prebuilt `libgodot_android.so` (ARM64) + `DEX` ning o‘zi Release rejimda `25.17 MiB` (`Debug` da `29.44 MiB`) ni egallaydi; o‘yin grafika (`148` gameplay + `5` branding PNG), audio (`78` WAV, `3` OGG) va kod sifati saqlangani sababli sun’iy `<= 29 MB` cheklovi uchun resurs sifati tushirilmadi va custom engine build boshlanmadi.
