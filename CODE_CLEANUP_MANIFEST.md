# CODE_CLEANUP_MANIFEST.md — Stage 8.5.2 Dead Code & Debug Cleanup Manifest

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Pre-Cleanup Backup:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_852_20261204_212313` (`1,766` fayl, `39,842,643` B, `VERIFICATION=PASS`, `0` hash mismatch)  
**Removed Files Archive:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REMOVED_FILES_852_20261204_212905` (`170` fayl, `55,009` B, `0` hash mismatch)

---

## 1. O‘zgartirilgan / Arxivlangan Elementlar (Faqat Tasdiqlangan Keraksizlar)

| Fayl / Manzil | Element / Simvol | Qator / Hajm | Tasnif | Statik / Dinamik / Signal / Test Dalili | Qaror | Risk | Sabab & Tiklash |
|---|---|---:|---|---|---|---|---|
| `scripts/autoload/mobile_input_manager.gd` | `var _last_back_msec: int = -1000` | Line `52` (`33` B) | `CONFIRMED_DEAD_CODE` | `0` self, `0` prod, `0` scene/signal, `0` `58` test/probe `.gd` da (`_last_back_process_frame` `8.4.7` da o‘rnini bosgan) | **`REMOVE_CONFIRMED_DEAD_CODE`** | Past | Eski msec debounce qoldig‘i; `CYBER_RUNNER_PRE_CLEANUP_852_.../cyberrunner/scripts/autoload/mobile_input_manager.gd` dan tiklanadi |
| `sional Graphics and OMEGA-X Boss AIgit push origin main` | Git-tracked `37aa5e3` terminal diff-stat chiqishi (`U+F022`) | `8,192` B (`SHA-256: 47B7A75D...`) | `TEMPORARY_FILE` | `git ls-files` da tracked; `0` `.gd`/`.tscn`/`.tres`/`project.godot` bog‘lanishi; mazmuni git stat matni | **`ARCHIVE_TEMPORARY_FILE`** | Past | Ishlab chiqarish resursi emas; `CYBER_RUNNER_REMOVED_FILES_852_20261204_212905\cyberrunner\` dan tiklanadi |
| `scratch/*.err`, `*.out`, `*.log`, `err_*`, `tmp_*`, `diag_*`, `d_*`, `x_*` (`169` ta fayl) | Eski bosqich konsol chiqish va stderr redirect fayllari | `46,817` B | `TEMPORARY_FILE` | Hech bir `.gd` yoki `.ps1` test skriptida o‘qilmaydi (`verify_*`, `probe_*`, `baseline_*`, `screenshots_*` ga tegilmadi) | **`ARCHIVE_TEMPORARY_FILE`** | Past | Faqat bir martalik tarixiy stdout/stderr redirectlar; `CYBER_RUNNER_REMOVED_FILES_852_20261204_212905\scratch_obsolete_logs\` da saqlanadi |

---

## 2. Saqlangan Noaniq / Sibling / Public / Deferred / Diagnostik Elementlar (`KEEP` / `DEFERRED`)

| Fayl / Simvol | Qator | Tasnif | Sabab va Dalil | Qaror |
|---|---:|---|---|---|
| `scripts/ui/mobile/mobile_controls.gd` — `@onready var left_area: Control` | `9` | `KEEP_UNCERTAIN` / `PUBLIC_API` | `$SafeMargin/BottomRow/LeftArea` — yonma-yon turgan `right_area` (`10`-qator) jufti sifatida sahna tugun havolasi; xavfsizlik uchun o‘chirilmadi | **`KEEP`** |
| `scripts/autoload/level_progress_manager.gd` — `push_error(...)` | `101` | `CRITICAL_ERROR` | `progress.cfg` saqlash xatosi diagnostikasi (Section 10 majburiy himoya) | **`KEEP`** |
| `scripts/autoload/scene_transition.gd` — `push_error(...)` | `69` | `CRITICAL_ERROR` | Sahna yuklash xatosi diagnostikasi (Section 10 majburiy himoya) | **`KEEP`** |
| `scripts/autoload/settings_manager.gd` — `push_error(...)` | `285` | `CRITICAL_ERROR` | `settings.cfg` saqlash xatosi diagnostikasi (Section 10 majburiy himoya) | **`KEEP`** |
| `audio_registry.gd` (`blade_equip`, `blade_energy`, `boss_overload_charge`, `AMBIENCE_TRACKS`, `UI`), `audio_manager.gd` (`get_current_ambience_id`, `352`) | `—` | `DEFERRED_FEATURE` | `8.2.5–8.2.7` Ambience/UI Audio va boss/qurol ID arxitekturasi (`Section 11` himoyasi) | **`DEFERRED`** |
| `audio_manager.gd` (`get_voice_limits`, `get_current_music_state`, `get_active_loop_count`, `_get_spatial_reference_pos`, `acquire_test_slot`, `get_active_sfx_count`, `get_pool_capacities`) & `audio_registry.gd` (`get_cache_stats`) | `—` | `TEST_ONLY` / `PUBLIC_API` | `8.2.x` / `8.4.4` / `8.4.8` regressiya va Android diagnostik metodlari tomonidan faol chaqiriladi | **`KEEP`** |
| `mobile_input_manager.gd` (`get_lifecycle_state`, `has_app_focus`, `is_user_paused`, `is_lifecycle_paused`, `is_shutting_down`, `get_input_epoch`, `set/clear/has_safe_area_override`, `get_safe_viewport_rect`) | `—` | `PUBLIC_API` / `TEST_ONLY` | Autoload public lifecycle / Safe Area interfeysi | **`KEEP`** |
| `settings_manager.gd` (`set_performance_profile`, `get_recommended_performance_profile`), `level_progress_manager.gd` (`get_best_score`), `mobile_controls.gd` (`get_effective_touch_scale`), `pause_menu.gd` (`is_embedded_settings_open`), `health_component.gd` (`is_invincible`), `plasma_pistol.gd` (`reset_ammo`), `game_feel_manager.gd` (`is_hitstop_active`, `get_active_*`, `get_pool_stats`, `set_camera_override`) | `—` | `PUBLIC_API` / `TEST_ONLY` | Tashqi API va QA/Android diagnostika metodlari | **`KEEP`** |
| Barcha `46` GDScript ichidagi `27` ta `_`-boshlanuvchi callback parametri va `audio_manager.gd:181` / `neon_city.gd:185` (`legacy_src / 4`) | `—` | `ACTIVE_ENGINE_CALLBACK` / `ACTIVE_RUNTIME` | Ataylab berilgan engine/signal callback parametrlari va `4×4` TileSet atlas koordinata bo‘linmasi (`neon_city.gd:185`) | **`KEEP`** |

---

## 3. Tiklash Tartibi (`Restore Method`)
1. `mobile_input_manager.gd`: Git diff (`git diff scripts/autoload/mobile_input_manager.gd`) yoki `CYBER_RUNNER_PRE_CLEANUP_852_20261204_212313/cyberrunner/scripts/autoload/mobile_input_manager.gd` dan `var _last_back_msec: int = -1000` qatorini tiklash mumkin.
2. `8192`-baytli fayl yoki `169` scratch loglari: `CYBER_RUNNER_REMOVED_FILES_852_20261204_212905/` dan literal yo‘l bilan asl joyiga qaytariladi (`HASH_MISMATCH=0`).
