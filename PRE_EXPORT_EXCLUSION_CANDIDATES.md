# PRE_EXPORT_EXCLUSION_CANDIDATES.md — 8.5.4 Android Eksport Resurs Filtrlash Nomzodlari

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Maqsad:** `Stage 8.5.4 (Export Resource Filtering)` va `9-BOSQICH` da `export_presets.cfg` yaratishdan oldin APK/AAB tarkibiga kiritilmasligi kerak bo‘lgan nomzodlarni va **majburiy saqlanadigan runtime resurslarni** aniq belgilash.  
*Holat: `8.5.4 Export Resource Filtering` yakunlandi ([ANDROID_EXPORT_FILTER_BLUEPRINT.md](ANDROID_EXPORT_FILTER_BLUEPRINT.md)); haqiqiy `export_presets.cfg` **9.2-bosqichda** yaratiladi.*

---

## 1. Eksportdan Chiqarish Tavsiya Etiladigan Nomzodlar (`8.5.4` Yakuniy Blueprint)

| Kategoriya | Path / Pattern (`res://`) | Joriy Holat | 8.5.4 Yakuniy Qaror (`exclude_filter` / `include_filter`) | Sabab |
|---|---|---|---|---|
| **Hujjatlar & Manifestlar** | `*.md`, `*.csv`, `*.translation`, `EXPORT_*` | `42+` ta `.md`, `1` `.csv`, `4` `EXPORT_*.txt` | **`EXCLUDE` (`*.md, *.csv, *.translation, EXPORT_*`)** *(litsenziya matnlari `licenses/*.txt` + `CreditsMenu` da saqlanadi)* | O‘yin runtime da `.md`/`.csv` fayllarni o‘qimaydi; `*.translation` CSV manifest keshga kirishini ham bloklaydi |
| **Runtime Litsenziyalar** | `licenses/*.txt` (`3` ta fayl, `107,280 B`) | `GODOT_LICENSE.txt`, `CC_BY_4_0.txt`, `THIRD_PARTY_NOTICES.txt` | **`INCLUDE` (`include_filter="licenses/*.txt"`)** | Binary distribution (`MIT` & `CC BY 4.0`) majburiyati |
| **Audio Bo‘sh `.gitkeep`** | `assets/audio/**/.gitkeep` (`19` ta `0`-bayt fayl) | Git bo‘sh papka ushlagichi | **`EXCLUDE` (`**/.gitkeep`)** | Runtime da keraksiz |
| **Debug/Test Skriptlari (agar qo‘shilsa)** | `scratch/` tashqi katalog; agar kelgusida `scripts/debug/**` qo‘shilsa | Hozir `res://` tashqarisida (`0` fayl `res://` ichida) | **`EXCLUDE` (`scripts/debug/**`)** | Production kod testlardan toza saqlanadi |
| **Editor / Git Meta** | `.git/`, `.godot/`, `.editorconfig`, `.gitattributes`, `.gitignore` | Godot eksport avtomatik e’tiborsiz qoldiradi | **AUTO-EXCLUDED** | VCS/editor metadata |
| **Tashqi Reference Papkalari** | `../CYBER_RUNNER_Graphics_Reference/`, `../CYBER_RUNNER_Audio_Reference/` | `res://` tashqarisida | **OUTSIDE PROJECT** | Manba/xom assetlar APK ga kirmaydi |
| **`.cs` / `.csproj` (Mono vs Standard)** | `[dotnet] project/assembly_name="cyberrunner"` (`0` `.cs` fayl) | `project.godot` da qolgan | **`8.5.4 / 9-bosqich` qarori** | Standard APK tanlansa `[dotnet]` tekshiruvi zarur |

---

## 2. Majburiy Saqlanadigan Runtime Resurslari (`DO NOT EXCLUDE`)
APK/AAB eksportda **hech qanday filtr bilan chiqarilmasligi shart**:
- `project.godot`, `default_bus_layout.tres`, `icon.svg`
- **`scripts/**/*.gd`** — barcha `46` production skript (`5` autoload bilan)
- **`scenes/**/*.tscn`** — barcha `35` sahna
- **`resources/*.tres`** — barcha `6` resurs (`player_sprite_frames`, `omega_x_sprite_frames`, `neon_city_tileset`, `lab_tileset`, `tower_tileset`, `cyberpunk_theme`) + `default_bus_layout.tres`
- **`shaders/omega_x_cyber.gdshader`** (`1` shader)
- **`assets/**/*.png`** — barcha `148` faol PNG (`392,299` B) + `.import`
- **`assets/audio/**/*.wav`** va **`assets/audio/**/*.ogg`** — barcha `78` WAV (`100%` **Kenney CC0 1.0**) + `3` OGG (`100%` **DavidKBD CC BY 4.0**) *(Stage `8.5.3` da `7` ta Snake WAV CC0 Kenney hosilalari bilan to‘liq almashtirildi)*
