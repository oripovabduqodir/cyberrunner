# FINAL_EXPORT_RESOURCE_VALIDATION.md — Stage 8.5.5 Yakuniy Eksport Filtrlari & PCK Validatsiya Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)

---

## 1. Haqiqiy To‘liq-Source Filtr Sinovi (`CYBER_RUNNER_FILTER_TEST_855_20261205_000919`)
Oldingi `8.5.4` dan farqli ravishda, bu sinovda **barcha `42` ta `.md`, `19` ta `.gitkeep`, `EXPORT_RESOURCE_MANIFEST.csv`, `EXPORT_*.txt` hamda `5` ta zararsiz dummy fayl (`test_dummy.log`, `.tmp`, `.bak`, `dummy.keystore`, `export_credentials.cfg`) oldindan o‘chirilmasdan** to‘liq nusxada `--import` va `--export-pack` bajarildi:
- **Aniqlangan & Tuzatilgan Regressiya (`LOW-855-1`):** Dastlabki testda `EXPORT_RESOURCE_MANIFEST.csv` ni Godot CSV tarjima importeri `9` ta `.translation` (`+919,096 B`, `653` entry) ga aylantirib, `exclude_filter="*.csv"` dan o‘tib ketgani aniqlandi. [ANDROID_EXPORT_FILTER_BLUEPRINT.md](ANDROID_EXPORT_FILTER_BLUEPRINT.md) va [PRE_EXPORT_EXCLUSION_CANDIDATES.md](PRE_EXPORT_EXCLUSION_CANDIDATES.md) ga **`*.translation, EXPORT_*`** qo‘shildi.
- **Tuzatishdan Keyingi Yakuniy PCK Natijasi (`final_855.pck`):**
  - `FILTER_STAGE_IMPORT_EXIT = 0`.
  - **`FILTER_PCK_PASS`: `10,165,276 B` (`9.69 MiB` — `8.5.4` bilan baytma-bayt teng!), `644` yozuv (`entries`)**.
  - **Kiritilgan:** `149` `.ctex` (`148` PNG + `icon.svg`), `78` `.sample`, `3` `.oggvorbisstr`, `46` `.gd`, `35` `.tscn`, `7` `.tres`, `1` `.gdshader`, **`3` `licenses/*.txt` (`GODOT_LICENSE.txt`, `CC_BY_4_0.txt`, `THIRD_PARTY_NOTICES.txt`)**.
  - **Chiqarib Tashlangan (`0` leak):** `md=0`, `csv=0`, **`trans=0`**, `exp_txt=0`, `bad_dummy_git_temp=0`, `user_cfg=0`, `Snake=0`.
  - *(Qayd: bu PCK natijasi Godot Android APK/AAB hajmi emas — APK uchun `9.2` zarur).*

---

## 2. Mustaqil Packed Runtime Testi (`CYBER_RUNNER_PCK_STANDALONE_855_20261205_000919`)
Source papkasi umuman mavjud bo‘lmagan (`STANDALONE_LOOSE_SOURCE_FILES=1` — faqat `final_855.pck`) izolyatsiyalangan katalogdan `Godot --headless --main-pack final_855.pck -s verify_pck_standalone_855.gd` ishga tushirildi:
- **`STANDALONE_PCK_RUNTIME_EXIT = 0`** (`PCK_STANDALONE_RUNTIME pass=33 sfx_resolved=60 fail=0 orphans=0`).
- Barcha `5` autoload, `7` ta asosiy UI/daraja sahnasi, `60` ta faol `AudioRegistry` SFX ID (`78` WAV), `3` ta soundtrack OGG hamda `res://licenses/*.txt` fayllari bevosita `.pck` arxivdan yuklandi; chiqarib tashlangan `AGENTS.md`, `ROADMAP.md`, `EXPORT_*`, `*.dummy`, `export_credentials.cfg` va `.gitkeep` esa `res://` ichida **`0`** topildi.
