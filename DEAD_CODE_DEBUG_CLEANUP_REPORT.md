# DEAD_CODE_DEBUG_CLEANUP_REPORT.md — 8.5.2-BOSQICH Dead Code & Debug Cleanup Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Git Repository Root:** `D:\Tizim\Cyber Runner` (ichki repo: `D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Renderer:** `Godot Engine v4.7.2.stable.mono` (`gl_compatibility`, `1280×720`, `canvas_items` / `expand`, `Nearest`, `Sensor Landscape = 4`, `60 Hz` Physics)  
**Holat:** **`8.5.2 YAKUNLANDI — `_last_back_msec` (`mobile_input_manager.gd`), git-tracked `8,192`-baytlik terminal fayli (`U+F022`) va `169` ta eskirgan `scratch/` konsol logi tashqi arxivga ko‘chirildi; `15/15` (`191/191`) `8.5.2` tekshiruvi, `25/25` regressiya skripti (`848` birinchi urinishdagi `803/804` dan keyin izolyatsiyada `804/804 EXIT=0`), `35/35` sahna, `24/24` benchmark, `50/50` + `300/300` Safe Area, `4` OpenGL ssenariy va `stress_852` (`0` orphan, `0` leak) muvaffaqiyatli o‘tdi; Foydalanuvchi `F5` tasdig‘i kutilmoqda.**

---

## 1. Pre-Cleanup Snapshot & Foydalanuvchi Ma’lumotlari
- **Yangi Backup (`8.5.2`):** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_852_20261204_212313` (`1,766` fayl, `39,842,643` B; `cyberrunner/` ichida `1,249` fayl, `13,034,997` B; **`VERIFICATION=PASS`**, `HASH_MISMATCH=0`, `MISSING_IN_BKP=0`, `CRITICAL_MISSING=0`).
- **Avvalgi `8.5.1` Backup & Arxiv:** Tegilmadi (`CYBER_RUNNER_PRE_CLEANUP_851_20261203_201656` va `CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657`).
- **Real User Data (`user://`):** Haqiqiy `%APPDATA%\Godot\app_userdata\CYBER RUNNER\progress.cfg` (`65` B, `SHA-256: 4F99E602D47BC4F38D107980311CF2E86C41FDD8A4B0BFD0F768DFCF28D4B862`) saqlandi; `settings.cfg` mavjud emas (`False`) va testlar tomonidan yaratilmadi.

---

## 2. Source Inventory, Dead Code, Warning & Debug Log Auditi (`46` GDScript)
- **`14` Quyi Tizim:** `Core Autoloads (5)`, `Player (1)`, `Weapons (2)`, `Projectiles (1)`, `Enemies (5)`, `Boss (1)`, `Levels (6)`, `Hazards (6)`, `Pickups (1)`, `UI (9)`, `Mobile Input (3)`, `Game Feel (1)`, `Audio (1)`, `Components (4)`.
- **Dead Code & O‘zgaruvchilar:**
  - `AUTOLOAD_SCRIPT_CHECK`: `46/46` skript Autoloadlar bilan xatosiz kompilyatsiya qilindi (`failed=0`). *(Eslatma: yakka `--check-only -s` Autoload singltonlarini yuklamagani uchun `Identifier not found` chiqaradi).*
  - **`CONFIRMED_DEAD_CODE` (`1` ta olib tashlandi):** [mobile_input_manager.gd](scripts/autoload/mobile_input_manager.gd) (`52`-qator) dagi `var _last_back_msec: int = -1000` (`_last_back_process_frame` bilan almashtirilgan qoldiq; `0` ishlatish).
  - **`KEEP` / `PUBLIC_API` / `DEFERRED_FEATURE`:** `32` ta public/diagnostik metod (`27` tasi testlar tomonidan chaqiriladi, `5` tasi `PUBLIC_API`/`DEFERRED_FEATURE`), `mobile_controls.gd:9` (`@onready var left_area` — `right_area` jufti), `27` ta `_`-prefiksli engine callback parametri va `2` ta maqsadli bo‘linma (`neon_city.gd:185` `legacy_src / 4`, `audio_manager.gd:181` `int(elapsed_usec / 1000)`) saqlandi ([CODE_CLEANUP_MANIFEST.md](CODE_CLEANUP_MANIFEST.md)).
  - **Unused local var / non-`_` param / unused signal / shadowed var / unreachable code:** **`0`**.
- **Debug Log Auditi:** Barcha `46` production skriptda **`0` `print()`/`prints()`/`printt()`/`printraw()`/`print_debug()`/`assert()`/`DEBUG_*` bayroq** topildi. Faqat **`3` ta muhim `CRITICAL_ERROR` `push_error()`** saqlandi (`level_progress_manager.gd:101`, `scene_transition.gd:69`, `settings_manager.gd:285`).

### Before / After Code Metrics
| Ko‘rsatkich | Cleanupdan Oldin (`8.5.1`) | Cleanupdan Keyin (`8.5.2`) | O‘zgarish |
|---|---:|---:|---|
| **Production GDScript soni** | `46` | **`46`** | `0` |
| **GDScript jami hajm (`bytes`)** | `410,656` | **`410,623`** | `-33 B` |
| **Umumiy qatorlar / Kod qatorlari / Izohlar** | `12,448` / `10,027` / `165` | **`12,447`** / **`10,026`** / **`165`** | `-1` kod qatori |
| **Olib tashlangan dead var / dead func / dead const / debug log** | `—` | **`1` / `0` / `0` / `0`** | `_last_back_msec` (`0` sun’iy o‘chirish) |
| **Saqlangan muhim `push_error()`** | `3` | **`3`** | `100%` |
| **Arxivlangan vaqtinchalik fayllar (`CYBER_RUNNER_REMOVED_FILES_852`)** | `0` | **`170` (`55,009 B`)** | `8192 B` terminal fayl + `169` scratch log (`46,817 B`) |

*Eslatma: Dead kod tozalash avtomatik ravishda FPS ni oshiradi deb da’vo qilinmaydi.*

---

## 3. Arxivlangan Fayllar, Testlar, Import Cache & Nested Git Auditi
- **Removed Files Archive:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REMOVED_FILES_852_20261204_212905` (`HASH_MISMATCH=0`):
  - Production ildizidan: `sional Graphics and OMEGA-X Boss AIgit push origin main` (`8,192` B, `SHA-256: 47B7A75D4117930D78510597CEE8D9F21697B6D2C911F44C554478FE0B13A2C1`, commit `37aa5e3` da `git-tracked` bo‘lgan terminal diff-stat chiqishi, `U+F022` Unicode).
  - Tashqi `scratch/` dan: `169` ta eskirgan bir martalik `.err` (`27`), `.out` (`27`), `.log` (`71`), `err_*`/`tmp_*`/`diag_*`/`d_*`/`x_*` (`44` `.txt`) konsol redirectlari (`46,817` B). Barcha `25` regressiya skripti, `baseline_*`, skrinshotlar va `probe_*` skriptlari saqlangan ([DEVELOPMENT_TEST_INVENTORY.md](DEVELOPMENT_TEST_INVENTORY.md), [PRE_EXPORT_EXCLUSION_CANDIDATES.md](PRE_EXPORT_EXCLUSION_CANDIDATES.md)).
- **Godot Import Cache & `--headless --import` Tekshiruvi:**
  - Sandbox muhitida `--headless --import` `EditorNode` ishga tushayotganda **`get_system_dir (platform/windows/os_windows.cpp:2502)` `HRESULT != 0`** tufayli `signal 11` (`exit = -1073741819`) bilan yiqilgani isbotlandi (`imported_files=0`).
  - Xuddi shu izolyatsiyalangan loyiha nusxasi **haqiqiy Windows muhitida (`BypassSandbox`)** **`HOST_FRESH_IMPORT_EXIT=0`** bilan **`228`** reimport bosqichini xatosiz tugatdi (`460` ta `.godot/imported/` fayli, `9,541,345` B). Ishlab turgan `cyberrunner\.godot\` (`678` fayl, `15,146,386` B, ichida `8.5.1` dan qolgan `60` ta `22,406` B stale `.ctex/.md5` yozuvi) ga majburiy tegilmadi (foydalanuvchi Godot Editor da ochganda xavfsiz yangilanadi; cache hajmi APK kamayishi sifatida ko‘rsatilmaydi).
- **Nested Git Read-Only Audit (`8.5.3` uchun):**
  - Tashqi repo (`D:\Tizim\Cyber Runner`, `main`, `HEAD f884cbc`, `.gitmodules` yo‘q): `git ls-files --stage cyberrunner` **`160000 9e3e076e45396571021772670fd97ee1e3dc3f22 0 cyberrunner`** (gitlink).
  - Ichki repo (`D:\Tizim\Cyber Runner\cyberrunner`, `main`, `HEAD 37aa5e3`): embedded Git repo; har ikkisi `origin = https://github.com/oripovabduqodir/cyberrunner.git` ga ulangan. Struktura o‘zgartirilmadi (`8.5.3` da hal qilinadi).
- **Reference Papkalari:** `CYBER_RUNNER_Graphics_Reference/` (`1,396` fayl) va `CYBER_RUNNER_Audio_Reference/` (`646` fayl) o‘zgarmadi.

---

## 4. Yakuniy Verifikatsiya & Regressiya Natijalari
- **`verify_dead_code_debug_cleanup_852.gd`:** **`15/15` guruh, `191/191` assert `PASS`**, **`orphans=0`**, `WIN_HEADLESS_PROC_852 peak_ws_mb=160.50`, `peak_pm_mb=115.22`, `EXIT=0`.
- **To‘liq `25` ta Skript (`run_all_852.ps1` + qayta sinov):**
  - `24/25` skript (`852` `191/191`, `851` `1003/1003`, `847` `132/132`, `846` `44/44`, `845` `53/53`, `844` `155/155`, `843` `74/74`, `842`, `841`, `838`..`822`, `probe_wm_close.gd`) birinchi yugurtirishda `EXIT=0`.
  - `verify_final_mobile_readiness_848.gd` umumiylashtirilgan runner ichida birinchi urinishda **`803/804` (`failed=1`)** bergan bo‘lsa-da, alohida izolyatsiyalangan qayta tekshiruvda (`RECHECK_848_EXIT=0`) **`20/20` guruh, `804/804` assert `PASS`, `orphans=0`** qayd etdi.
- **`35/35` Sahna:** `PASS` (`fail=0`, `0` script/parse error, `0` leak).
- **`24`-Kombinatsiyali Benchmark & `50/300` UI:** `MOBILE24_852_EXIT=0` (`LIFECYCLE_AUDIT 102->443->102`, `80.83->93.33->80.96 MB`, `orphans=0`); `UI_MATRIX_852_EXIT=0` (`MATRIX_50 0/0`, `MATRIX_300 0/0/0`).
- **Rendered OpenGL (`warmup=1.0s, measure=3.0s`, alohida yuklamasiz):**
  - `MainMenu`: `1143.0 FPS` (`med=0.77 ms`, `dc=33.6`, `mem=70.33 MB`, `voices=0`, `orphans=0`)
  - `NeonCity_Intro`: `708.8 FPS` (`med=1.22 ms`, `dc=35.8`, `mem=83.00 MB`, `voices=0`, `orphans=0`)
  - `SecretLab_Combat`: `815.0 FPS` (`med=0.96 ms`, `dc=32.6`, `mem=87.51 MB`, `voices=1`, `orphans=0`)
  - `OMEGA_X_Phase03`: `657.6 FPS` (`med=1.34 ms`, `dc=44.7`, `mem=87.15 MB`, `voices=3`, `orphans=0`)
- **Lifecycle Stress (`probe_stress_852.gd`):** `20× Transition + 10× Boss Retry + 20× Pause + 20× AppPause + 20× Focus` -> **`start_nodes=44 -> end_nodes=44`, `orphans=0`, `EXIT=0`**.
