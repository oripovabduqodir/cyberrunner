# PRE_EXPORT_BACKUP_REPORT.md — Stage 8.5.5 Yakuniy Pre-Export Zaxira Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Yaratilgan Yakuniy Snapshot (`8.5.5`):** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_EXPORT_855_20261205_000645`

---

## 1. Stage `8.5.5` Backup Verifikatsiyasi
- **Production Loyiha (`cyberrunner/`):** `1,948` fayl / `29,119,482` bayt ko‘chirildi (tozalangan source, kanonik `.git/`, `.godot/`, `licenses/`, `EXPORT_*` manifestlar va hujjatlar).
- **SHA-256 Tekshiruvi (`SHA256_MANIFEST.csv`):** `SRC_COUNT=1948`, `DST_COUNT=1948`, `SRC_BYTES=29119482`, `DST_BYTES=29119482`, **`MISMATCH=0`**, **`MISSING=0`** (`VERIFICATION=PASS`).
- **Tashqi Testlar (`scratch_tests/`):** Barcha `verify_*`, `probe_*`, benchmark va diagnostika skriptlari birga saqlandi (`TOTAL_BACKUP_FILES=2184`, `TOTAL_BACKUP_BYTES=30871941`).
- **Real User Data (`userdata_snapshot/`):**
  - Haqiqiy `%APPDATA%\Godot\app_userdata\CYBER RUNNER\progress.cfg`: `65` bayt, `SHA-256: 4F99E602D47BC4F38D107980311CF2E86C41FDD8A4B0BFD0F768DFCF28D4B862` (saqlangan va barcha `8.5.5` testlarida tegilmagan).
  - `settings.cfg`: mavjud emas (`False`).

---

## 2. Oldingi Saqlangan Zaxira & Arxivlar (O‘zgarishsiz)
- `CYBER_RUNNER_PRE_CLEANUP_851_20261203_201656` & `CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657` (`60` fayl / `240,976 B`).
- `CYBER_RUNNER_PRE_CLEANUP_852_20261204_212313` & `CYBER_RUNNER_REMOVED_FILES_852_20261204_212905` (`170` fayl / `55,009 B`).
- `CYBER_RUNNER_PRE_CLEANUP_853_20261204_215308` (`outer_repo.bundle` & `cyberrunner_inner.bundle`), `CYBER_RUNNER_REPLACED_AUDIO_853_20261204_215543` (`7` WAV / `134,036 B`), `CYBER_RUNNER_OUTER_GIT_ARCHIVE_853_20261204_215908` (`28` fayl / `29,557 B`).
- `CYBER_RUNNER_PRE_FILTERING_854_20261204_234439` & `CYBER_RUNNER_EXPORT_SIMULATION_854_20261204_235200`.
