# EXPORT_RESOURCE_FILTERING_REPORT.md — Stage 8.5.4 Export Resource Filtering Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Kanonik Git Root:** `D:\Tizim\Cyber Runner\cyberrunner` (`HEAD: 37aa5e3`, `origin: https://github.com/oripovabduqodir/cyberrunner.git`)  
**Dvigatel / Nishon:** `Godot Engine v4.7.2.stable.mono` (`gl_compatibility`, `1280×720`, `Sensor Landscape = 4`, `60 Hz` Physics)  
**Holat:** **`8.5.4 YAKUNLANDI — `export_filter=0` (`all_resources`) + `include_filter="licenses/*.txt"` + to‘qnashuvsiz `exclude_filter` strategiyasi ishlab chiqildi; `licenses/` (`GODOT_LICENSE.txt`, `CC_BY_4_0.txt`, `THIRD_PARTY_NOTICES.txt`) tayyorlandi; `EXPORT_RESOURCE_MANIFEST.csv` va barcha ro‘yxatlar yaratildi; izolyatsiyalangan staging import (`460` `.imported`, `EXIT=0`) va vaqtinchalik staging `.pck` (`644` yozuv, `10,165,276` B, `lic=3`, `md=0`, `git_or_keep=0`) hamda `verify_export_resource_filtering_854.gd` (`16/16` guruh / `699/699` assert `PASS`) + `27/27` regressiya skripti + `35/35` sahna + `24`-kombo + `50/300` Safe Area `PASS`; haqiqiy Android APK/AAB (`9-bosqich`) boshlanmadi.`**

---

## 1. Pre-Filtering Snapshot & Xavfsizlik
- **Stage `8.5.4` Backup:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_FILTERING_854_20261204_234439` (`1,936` fayl, `28,212,596` B inside `cyberrunner/`, jami backup `2,151` fayl / `29,700,567` B; `SHA256_MANIFEST.csv` bilan `MISMATCH=0`, `MISSING=0`).
- **Real User Data:** Haqiqiy `%APPDATA%\Godot\app_userdata\CYBER RUNNER\progress.cfg` (`65` B, `SHA-256: 4F99E602D47BC4F38D107980311CF2E86C41FDD8A4B0BFD0F768DFCF28D4B862`) backup qilindi va izolyatsiyalangan `$env:APPDATA` orqali tegilmasdan saqlandi.
- **Oldingi Arxivlar:** `8.5.1`, `8.5.2`, `8.5.3` backup/arxivlari va tashqi `CYBER_RUNNER_Graphics_Reference/` (`1,396`), `CYBER_RUNNER_Audio_Reference/` (`646`) papkalari o‘zgarishsiz qoldi.

---

## 2. To‘liq Inventar, Bog‘liqlik Grafi & Eksport Strategiyasi
- **Loyiha Inventari (`1,939` ta dastlabki fayl, `28,319,876` B):** `35` `.tscn` (`153,635 B`), `46` `.gd` (`410,623 B`), `7` `.tres` (`32,390 B`), `1` `.gdshader` (`1,860 B`), `148` `.png` (`392,299 B`), `icon.svg` (`995 B`), `78` `.wav` (`2,434,292 B` — **100% Kenney CC0**), `3` `.ogg` (`8,304,332 B` — **DavidKBD CC BY 4.0**), `230` `.import` (`186,464 B`), `47` `.uid` (`929 B`), `4` config (`6,978 B`), `3` `licenses/*.txt` (`107,280 B`), `19` `.gitkeep` (`0 B`), `38` `*.md` (`404,625 B`), `678` `.godot/` (`15,138,811 B`), `601` `.git/` (`744,363 B`).
- **Dinamik Dependency Grafi (`analyze_export_854.gd`):**
  - Statik `ResourceLoader.get_dependencies()` + dinamik `res://` skan (`319` statik yopilish, `315` dinamik kalit), **`0` ta `.gd -> .md` o‘qish (`md_reads=0`)**.
  - Barcha `76` `AudioRegistry` sound ID / variant yo‘llari (`78` ta WAV + `3` OGG; `8.2.5–8.2.7 DEFERRED` bo‘sh slotlari o‘zgarishsiz), barcha `7` ta almashtirilgan Kenney CC0 Plasma WAV SHA-256 qiymatlari (`CC1706C4...`, `D00E04A0...`, `98058A52...`, `53F0F9C9...`, `F7F14FBF...`, `2BA83980...`, `F8270B07...`) `ASSET_LICENSE_MANIFEST.md` bilan 100% mos.
- **Tanlangan Strategiya ([ANDROID_EXPORT_FILTER_BLUEPRINT.md](ANDROID_EXPORT_FILTER_BLUEPRINT.md)):**
  - `export_filter=0` (`all_resources`) — dinamik `AudioRegistry` (`78` WAV / `3` OGG), `SceneTransition` va `26` `.gd` preload PNG ni kafolatlaydi.
  - `include_filter="licenses/*.txt"` — haqiqiy Godot `Engine.get_license_text()` (`1,149 B`), `CC_BY_4_0.txt` (`14,262 B`) va `102` komponentli `THIRD_PARTY_NOTICES.txt` (`91,869 B`) ni qo‘shadi.
  - `exclude_filter="*.md, *.csv, *.ps1, *.py, EXPORT_*.txt, **/.gitkeep, scripts/debug/*, screenshots/*, *.log, *.tmp, *.bak, *.old, *.orig, *.rej"` — `licenses/*.txt` bilan to‘qnashmaydi (`*.txt` ishlatilmagan).

---

## 3. Staging Import & Vaqtinchalik `.pck` Simulyatsiyasi
- **Staging Katalog:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_EXPORT_SIMULATION_854_20261204_235200` (`600` runtime fayl, `md=0`, `git=False`, `gitkeep=0`).
- **Fresh Import (`staging`):** `STAGING_IMPORT_EXIT=0`, `IMPORTED_ARTIFACTS=460`, `STAGING_RUNTIME_VERIFY` (`png=148`, `wav=78`, `ogg=3`, `tscn=35`, `lic=3`, `md=0`, `resolved_sfx=60`, `fail=0`).
- **Vaqtinchalik Staging `.pck` Tekshiruvi (Faqat staging ichida, production `export_presets.cfg` yaratilmasdan):**
  - `STAGING_PCK_TEST=PASS|EXIT=0|PCK_BYTES=10165276` (`9.69 MiB` `GDPC v4`, `644` yozuv).
  - PCK tarkibida: **`149` `.ctex` (`148` PNG + `icon.svg`)**, **`78` `.sample`**, **`3` `.oggvorbisstr`**, **`46` `.gd`**, **`35` `.tscn`**, **`7` `.tres`**, **`3` `licenses/*.txt`**, **`0` `*.md`/`*.csv`/`.git`/`.gitkeep`**.
  - *(Izoh: Bu PCK simulyatsiyasi haqiqiy Android APK/AAB runtime + `arm64-v8a` kutubxonalari o‘rnini bosmaydi — haqiqiy APK hajmi `9-bosqich`da o‘lchanadi; [EXPORT_SIZE_ESTIMATION.md](EXPORT_SIZE_ESTIMATION.md)).*

---

## 4. To‘liq Regressiya Suite (`run_all_854.ps1`)
- **`verify_export_resource_filtering_854.gd`:** **`16/16` guruh (`699/699` assert) `PASS`**, `0` fail, `0` orphan, `EXIT=0`.
- **`27/27` Regressiya Skriptlari (`per-script isolated APPDATA`):** **`27/27` `PASS` (`0` fail)** — jumladan `854 (699)`, `853 (433)`, `852 (191)`, `851 (1003)`, **`848 (804/804)`**, `847 (132)`, `846 (44)`, `845 (53)`, `844 (155)`, `843 (74)`, `842`–`822`, `omega_combat`, `omega_x`, `probe_wm_close`.
- **`35/35` Sahna:** `35/35` `PASS` (`0` xato).
- **`24`-kombo Mobil Benchmark:** `MOBILE24_854_EXIT=0` (`148` PNG / `392,299 B`, `78` WAV / `2,434,292 B` / `0.66 MB` QOA RAM, `3` OGG / `8,304,332 B`, `102 -> 443 -> 102` nodes, `80.82 -> 93.32 -> 80.95 MB`, `0` orphan).
- **`50/300` Responsive & Safe Area Matritsasi:** `PROBE_UI_854_EXIT=0` (`MATRIX_50 overlaps=0 oob=0`, `MATRIX_300 overlaps=0 vp_oob=0 safe_oob=0`).
