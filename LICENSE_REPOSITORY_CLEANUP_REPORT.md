# LICENSE_REPOSITORY_CLEANUP_REPORT.md — 8.5.3-BOSQICH License & Repository Cleanup Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Kanonik Git Repository:** `D:\Tizim\Cyber Runner\cyberrunner` (`HEAD: 37aa5e3`, `origin: https://github.com/oripovabduqodir/cyberrunner.git`)  
**Engine / Renderer:** `Godot Engine v4.7.2.stable.mono` (`gl_compatibility`, `1280×720`, `Sensor Landscape = 4`, `60 Hz` Physics)  
**Holat:** **`8.5.3 YAKUNLANDI — `7` ta Snake WAV CC0 Kenney bilan almashtirildi (`127,426` B, `0` clipping); tashqi nested `.git` arxivlandi; `.gitignore` kengaytirildi (`0` secret); `clean_clone_853` fresh import (`EXIT=0`, `460` imported) va `13/13` (`433/433` assert) `verify_license_repository_cleanup_853.gd` + `26/26` skript + `35/35` sahna + `24`-combo + `50/300` Safe Area PASS; Foydalanuvchi mustaqil tekshiruvi (`F5`) va `9-bosqich` (`PENDING DEVICE TEST`) kutilmoqda.`**

---

## 1. Pre-Cleanup Snapshot & Foydalanuvchi Ma’lumotlari
- **Stage `8.5.3` Snapshot & Git Bundlelar:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_853_20261204_215308` (`1,628` fayl, `40,534,595` B; `cyberrunner/` `1,252` fayl, `13,050,557` B; `git bundle verify` PASS: `outer_repo.bundle` & `cyberrunner_inner.bundle`; `HASH_MISMATCH=0`).
- **Tashqi Nested `.git` Arxivi:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_OUTER_GIT_ARCHIVE_853_20261204_215908\.git` (`28` fayl, `29,557` B, `HASH_MISMATCH=0`).
- **Original `7` ta Snake Audio Arxivi:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REPLACED_AUDIO_853_20261204_215543` (`7` WAV, `134,036` B, SHA-256 nazorati).
- **Real User Data (`user://`):** Haqiqiy `%APPDATA%\Godot\app_userdata\CYBER RUNNER\progress.cfg` (`65` B, `SHA-256: 4F99E602D47BC4F38D107980311CF2E86C41FDD8A4B0BFD0F768DFCF28D4B862`) testlar davomida izolyatsiyalangan `$env:APPDATA` orqali tegilmasdan saqlandi.

---

## 2. Audio CC0 Almashtirish & Grafik/Audio Litsenziya Auditi
- **`7` ta Plasma Pistol / Shared WAV (`Snake / F8 Studios` -> `Kenney CC0 1.0`):**
  - Barcha `7` ta fayl (`plasma_fire_01.wav`, `plasma_fire_02.wav`, `plasma_empty.wav`, `plasma_reload.wav`, `plasma_reload_complete.wav`, `plasma_equip.wav`, `plasma_impact.wav`) **Kenney** (*Sci-Fi Sounds*, *Impact Sounds*, *RPG Audio*, *Digital Audio*) CC0 manbalaridan `44.1 kHz`, mono, 16-bit PCM WAV ko‘rinishida qayta eksport qilindi (`134,036 -> 127,426` B, `-6,610` B; `clips=0`).
  - Jami loyiha audio inventari: **`78` WAV (`2,434,292` B diskda, `0.66 MB` QOA RAM, `100%` Kenney CC0 1.0)** + **`3` OGG (`8,304,332` B, `544.0 s`, DavidKBD CC BY 4.0)**.
  - Grafik inventar: **`148` PNG (`392,299` B diskda, `15.26 MiB` decoded RGBA8)** (`26` Ansimuz **CC0**, `53` chierit **CC BY 4.0**, `67` **CraftPix Free License**, `2` Loyiha originali).
  - [credits_menu.tscn](scenes/ui/credits_menu.tscn) va [ASSET_CREDITS.md](ASSET_CREDITS.md) yangilandi; [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md), [ASSET_LICENSE_MANIFEST.md](ASSET_LICENSE_MANIFEST.md) va [AUDIO_REPLACEMENT_REPORT.md](AUDIO_REPLACEMENT_REPORT.md) yaratildi.

---

## 3. Git Repository Konsolidatsiyasi, `.gitignore`, Clean-Clone & `848` Diagnostikasi
- **Nested Git Hal Qilindi (`Variant A`):** Masofaviy `origin/main` (`https://github.com/oripovabduqodir/cyberrunner.git`) `HEAD 37aa5e3` aynan `cyberrunner/` ichidagi repository ekani tasdiqlandi. Tashqi `D:\Tizim\Cyber Runner\.git` tashqi arxivga ko‘chirildi; endi `D:\Tizim\Cyber Runner\cyberrunner` yagona kanonik Git root (`0` yo‘qotish, `0` history rewrite, `0` commit/push).
- **`.gitignore` & Secrets/PII Scan:** `cyberrunner/.gitignore` kengaytirildi; ishchi katalog va Git tarixi (`HEAD` + `9e3e076`) bo‘ylab **`SECRET_HITS=0`**, **`HIST_SECRET_HITS=0`** (`[GIT_REPOSITORY_AUDIT.md](GIT_REPOSITORY_AUDIT.md)`, `[GIT_MIGRATION_RECOVERY_GUIDE.md](GIT_MIGRATION_RECOVERY_GUIDE.md)`).
- **Clean-Clone Readiness:** `.git`/`.godot`/`android` siz `clean_clone_853` nusxada host `--headless --import` **`EXIT=0` (`460` `.imported` fayl)** va `verify_final_gameplay_838.gd` **`EXIT=0` (`241/241 PASS`)** berdi.
- **`848` (`803/804 -> 804/804`) Flake Ildiz Sababi:** Oldingi test runlardan shared `$env:APPDATA` da qolib ketgan `settings.cfg` va `SettingsManager.load_settings()` fayl topilmaganda xotiradagi default qiymatlarni tiklamasligi (`err != OK: return`) oqibati ekani isbotlandi. Per-run izolyatsiyalangan `$env:APPDATA` bilan `3/3` martada **`VERIFY_848_RESULT groups=20 passed=804 failed=0 orphans=0`** chiqdi.

---

## 4. Verifikatsiya Natijalari (`run_all_853.ps1`)
| Tekshiruv | Natija | Izoh |
|---|---|---|
| **`verify_license_repository_cleanup_853.gd`** | **`13/13` guruh (`433/433` assert) PASS, `EXIT=0`** | `0` failed, `0` orphan node |
| **`26/26` Regressiya Skriptlari** | **`26/26` PASS (`0` fail)** | Jumladan `853 (433)`, `852 (191)`, `851 (1003)`, `848 (804)`, `847 (132)`, `846 (44)`, `845 (53)`, `844 (155)`, `843 (74)`, `838 (241)` |
| **`35/35` Sahna (`--quit-after 3`)** | **`35/35` PASS (`0` fail)** | `0` xato |
| **`probe_mobile_performance_841.gd` (`24`-kombo)** | **`EXIT=0`** | `148` PNG (`392,299 B`), `78` WAV (`2,434,292 B`), `102 -> 443 -> 102` nodes, `80.82 -> 93.31 -> 80.95 MB`, `0` orphan |
| **`probe_mobile_ui_846.gd` (`50/300` Safe Area)** | **`EXIT=0`** | `MATRIX_50 overlaps=0 oob=0`, `MATRIX_300 overlaps=0 vp_oob=0 safe_oob=0` |

## 5. Tarqatish Holati Ajratmasi (Qat'iy)
- **Public GitHub Source Repo:** **`NOT READY`** *(Audio `100% CLEAN`, biroq **CraftPix Free License** xom PNG sprite/tileset paketlarini public GitHub source repoda ochiq tarqatishga ruxsat bermaydi; shuningdek commit `37aa5e3` tarixida avvalgi fayllar saqlangan — **Private GitHub Repo** tavsiya etiladi).*
- **Android Binary Distribution (`APK/AAB`):** **`CONDITIONALLY READY`** *(9-bosqichda SDK/JDK/Templates va `export_presets.cfg` kutilmoqda).*
- **Real Qurilma Validation:** **`PENDING DEVICE TEST`**.
