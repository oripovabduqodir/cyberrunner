# EXPORT_SIZE_ESTIMATION.md — Stage 8.5.4 Eksport Resurs Hajmi Baholashi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Metodologiya:** `build_manifest_854.ps1` orqali barcha fayl kategoriyalari va `.godot/imported/` cache baytlari bevosita diskdan o‘lchandi.  
**Muhim Ogohlantirish:** Quyidagi raqamlar **faqat Godot o‘yin resurslari va PCK taxminiy yuklamasi** hisoblanadi; **haqiqiy Android APK/AAB hajmi** (Godot Android C++/.NET runtime, `arm64-v8a` `.so` kutubxonalari, DEX, Android Manifest, APK Zip/LZ4 siqilishi va signing overhead) **hali o‘lchanmagan (`PENDING 9-BOSQICH`)**.

---

## 1. Kategoriya Bo‘yicha Aniq Bayt Jadvali

| Kategoriya | Fayl Soni | Raw / Source Bayt (`B`) | MB (`MiB`) | Eksport Holati |
|---|---:|---:|---:|---|
| **Teksturalar (`.png` + `icon.svg`)** | `149` (`148` PNG + `1` SVG) | `393,294` | `0.38 MiB` | `EXPORT_REQUIRED` / `DYNAMIC` |
| **Audio SFX (`.wav` — Kenney CC0)** | `78` | `2,434,292` | `2.32 MiB` | `EXPORT_REQUIRED_DYNAMIC` |
| **Audio Musiqa (`.ogg` — DavidKBD CC BY 4.0)** | `3` | `8,304,332` | `7.92 MiB` | `EXPORT_REQUIRED_DYNAMIC` |
| **Sahnalar (`.tscn`)** | `35` | `153,635` | `0.15 MiB` | `EXPORT_REQUIRED` / `DYNAMIC` |
| **Skriptlar (`.gd`)** | `46` | `410,623` | `0.39 MiB` | `EXPORT_REQUIRED` |
| **Resurslar (`.tres`) & Shader (`.gdshader`)** | `8` (`7` + `1`) | `34,250` | `0.03 MiB` | `EXPORT_REQUIRED` |
| **Konfiguratsiya (`project.godot`)** | `1` | `6,185` | `0.01 MiB` | `EXPORT_REQUIRED` |
| **Runtime Litsenziyalar (`licenses/*.txt`)** | `3` | `107,280` | `0.10 MiB` | `EXPORT_REQUIRED_LICENSE` (`include_filter`) |
| **Metadata (`.import` + `.uid`)** | `277` (`230` + `47`) | `187,393` | `0.18 MiB` | Remap ma’lumoti (`sidecars`) |
| **Imported Texture Cache (`.godot/imported/*.ctex*`)** | `179` | `176,444` | `0.17 MiB` | `EXPORT_GENERATED_RESOURCE` (paketga kiradi) |
| **Imported Audio Cache (`.godot/imported/*.sample/.oggvorbisstr`)** | `81` | `9,257,931` | `8.83 MiB` | `EXPORT_GENERATED_RESOURCE` (paketga kiradi) |
| **Qolgan Editor Cache (`.godot/` `.md5` va kesh)** | `418` | `5,704,436` | `5.44 MiB` | `EXCLUDE_EDITOR_CACHE` (paketga kirmaydi) |
| **Developer Hujjatlar (`*.md`) — Manifest Oldi** | `38` | `404,625` | `0.39 MiB` | `EXCLUDE_DOCUMENTATION` |
| **`.git/` Metadata + VCS (`.gitignore`, `.gitkeep` va h.k.)** | `623` | `745,156` | `0.71 MiB` | `EXCLUDE_PRIVATE` / `DEV` |

---

## 2. Taxminiy Game Resource Pack (PCK) Byudjeti
Godot Android eksportda xom `.png`/`.wav`/`.ogg` o‘rniga **`.godot/imported/`** dagi optimallashtirilgan `.ctex` (`176,444 B`), `.sample` (`~0.66 MB` QOA) + `.oggvorbisstr` (`9,257,931 B` jami imported audio) + sahnalar (`153,635 B`) + skriptlar (`410,623 B`) + resurslar/shader/config (`40,435 B`) + `licenses/*.txt` (`107,280 B`) hamda kichik `.remap` yozuvlari joylanadi:
- **Source Assetlar (`148` PNG + `78` WAV + `3` OGG + `icon.svg`):** `11,131,918 B` (**`10.62 MiB`**).
- **Imported Texture + Audio + Code + Scenes + Licenses (Taxminiy Siqilmagan PCK Tarkibi):** **`~10.15 MiB` (`~10.64 MB`)** *(bunda `8.5.4` filtrlari tufayli `> 1.15 MB` `.md` + `.git` + manifest + `.gitkeep` va `5.44 MiB` editor `.md5` kesh chiqarib tashlanadi; runtime litsenziyalar esa atigi `0.10 MiB`)*
- **Haqiqiy APK / AAB Hajmi:** **Hali o‘lchanmagan (`PENDING 9-BOSQICH` — Android runtime + `arm64-v8a` ABI + Zip compression qo‘shiladi).**
