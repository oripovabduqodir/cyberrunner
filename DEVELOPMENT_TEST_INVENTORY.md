# DEVELOPMENT_TEST_INVENTORY.md — Rivojlantirish va Test Skriptlari Inventarizatsiyasi (9.7)

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Tashqi Test & Diagnostika Katalogi:** `C:\Users\Abduqodir\.gemini\antigravity\brain\59291483-dc82-4c4f-b0c1-06f55ff6f6f4\scratch\`  
**Holat:** **Jami `34` ta asosiy verifikatsiya skripti (`32` Godot `.gd` + `2` APK `.ps1`, hozirgi faol Release to‘plamida `33/33` `PASS`: `32` `.gd` + `verify_release_apk_971.ps1`) + benchmark/probe/audit yordamchilari production `res://` katalogidan tashqarida saqlanadi; barcha `46` production `.gd` skripti `0` test bog‘lanishiga ega.**

---

## 1. Test Katalogi Qoidalari
- Production gameplay, menyular, autoloadlar (`5` ta) va `35` ta sahna **hech qanday test skriptini talab qilmaydi** (`0` `verify_*`/`probe_*` bog‘lanishi).
- `CYBER_RUNNER_INCREMENTAL_941_20261206_223752/`, `931`, `921`, `911` hamda `852`–`855` zaxiralarida nusxalar saqlangan.
- `run_all_941.ps1` har bir Godot skripti uchun alohida izolyatsiyalangan `$env:APPDATA` (`godot_appdata_iso_941`) va `Godot 4.7.2 Standard` ishlatadi.

---

## 2. Asosiy Regressiya Skriptlari (`scratch/`)
1. `verify_release_apk_971.ps1` (`9.7` — `41/41` assert `PASS`, `CYBER_RUNNER_v1.0.1_arm64_release.apk` hajm & Debug taqqoslashi, CRC, `apksigner v2+v3` Release cert `6e0b563a...`, `aapt2` `debuggable=false`/`profileable`/`0` permission/`versionCode=3`/`1.0.1`, `zipalign -P 16` + `16 KB` ELF `PT_LOAD`, `3/3` litsenziya `SHA-256`, `missing_in_release=0`, `0` unwanted)
2. `verify_mobile_ux_localization_961.gd` (`9.6` — `4` guruh / `42` assert `PASS`, `188×188` joystick, `hit_margin`, action tugmalar, `touch_scale = 1.15`, o‘zbekcha UI & `0` orphan)
3. `verify_first_debug_apk_941.ps1` (`9.4` — `14` guruh / `49` assert `v1.0.0` Debug APK uchun)
4. `verify_application_identity_931.gd` (`9.3` — `16` guruh / `114` assert `PASS`)
5. `verify_android_export_configuration_921.gd` (`9.2` — `14` guruh / `106` assert `PASS`)
2. `verify_android_toolchain_911.gd` (`9.1` — `5` guruh / `47` assert, Godot Standard, JDK 17, Android SDK, Export Templates, EditorSettings & Filter/License mosligi)
2. `verify_post_cleanup_regression_855.gd` (`8.5.5` — `20` guruh / `186` assert, Post-Cleanup Integratsion & Export/Runtime Regressiya)
2. `verify_export_resource_filtering_854.gd` (`8.5.4` — `16` guruh / `699` assert, Export Resource Filtering & Staging/Licenses)
2. `verify_license_repository_cleanup_853.gd` (`8.5.3` — `13` guruh / `433` assert, License, CC0 Audio & Git Hygiene)
2. `verify_dead_code_debug_cleanup_852.gd` (`8.5.2` — `15` guruh / `191` assert, Dead Code & Debug Cleanup)
2. `verify_unused_asset_cleanup_851.gd` (`8.5.1` — `15` guruh / `1003` assert, Unused Asset Cleanup)
3. `verify_final_mobile_readiness_848.gd` (`8.4.8` — `20` guruh / `804` post-cleanup assert, Yakuniy QA & Stress)
4. `verify_mobile_lifecycle_847.gd` (`8.4.7` — `132` assert, Lifecycle & Performance Profiles)
5. `verify_mobile_ui_846.gd` (`8.4.6` — `44` assert, Mobile UI & Safe Area)
6. `verify_vfx_optimization_845.gd` (`8.4.5` — `53` assert, VFX Optimization)
7. `verify_audio_memory_optimization_844.gd` (`8.4.4` — `155` assert, Audio & Memory Optimization)
8. `verify_cpu_optimization_843.gd` (`8.4.3` — `74` assert, CPU & AI Optimization)
9. `verify_graphics_optimization_842.gd` (`8.4.2` — `75` assert, Graphics & Atlas Optimization)
10. `verify_mobile_audit_841.gd` (`8.4.1` — `53` assert, Mobile Performance Audit)
11. `verify_final_gameplay_838.gd` (`8.3.8` — `241` assert, Final Gameplay QA)
12. `verify_game_feel_837.gd` (`8.3.7` — Game Feel & Hitstop)
13. `verify_boss_fight_836.gd` (`8.3.6` — OMEGA-X Boss Polish)
14. `verify_level_design_835.gd` (`8.3.5` — Level Design & Progression)
15. `verify_enemy_ai_834.gd` (`8.3.4` — Enemy AI & Tiers)
16. `verify_combat_balance_833.gd` (`8.3.3` — Combat & Weapon Balance)
17. `verify_player_movement_832.gd` (`8.3.2` — Player Movement & Controls)
18. `verify_gameplay_audit_831.gd` (`8.3.1` — Gameplay Audit)
19. `verify_audio_arch.gd` (`8.2.1` — Audio Architecture)
20. `verify_soundtrack_822.gd` (`8.2.2` — DavidKBD Soundtrack)
21. `verify_player_weapon_sfx_823.gd` (`8.2.3/8.2.3.1` — Player & Weapon SFX)
22. `verify_enemy_boss_sfx_824.gd` (`8.2.4` — Enemy & Boss SFX)
23. `verify_omega_combat.gd` (`8.1+` — Boss Combat Verification)
24. `verify_omega_x.gd` (`8.1` — Boss Phase Verification)
25. `probe_wm_close.gd` (`8.4.6` — Window Manager Shutdown Verification)

---

## 3. Probe, Audit, Runner & Asset-Import Skriptlari (`scratch/`)
- **Benchmark, Visual & PCK Probelar (`.gd`):** `probe_mobile_performance_841.gd`, `probe_ab_842.gd`, `probe_post_842.gd`, `probe_cpu_baseline_843.gd`, `probe_audio_memory_844.gd`, `probe_vfx_performance_845.gd`, `probe_mobile_ui_846.gd` *(izoh: `cyberrunner/scripts/debug/` ichida emas, tashqi `scratch/` da)*, `probe_lifecycle_baseline_847.gd`, `probe_lifecycle_profiles_847.gd`, `probe_final_mobile_readiness_848.gd`, `probe_visual_851.gd`, `probe_visual_855.gd`, `probe_rendered_bench_855.gd`, `probe_stress_855.gd`, `verify_pck_standalone_855.gd`, `analyze_export_854.gd`, `audit_deps_851.gd`, `check_scripts_autoload_852.gd`, `probe_835_baseline.gd`, `probe_godot_lifecycle_caps_847.gd`, `query_settings_846.gd`, `inspect_time_profiles.gd`.
- **Audio/Asset Tarixiy Eksport/Tekshiruv (`.gd` / `.py`):** `analyze_kenney_pcm.gd`, `analyze_kenney_stage824.gd`, `export_kenney_wavs.gd`, `export_enemy_boss_wavs.gd`, `inspect_audio_meta.gd`, `chk_loop.gd`, `chk_scene_845.gd`, `test_capture.gd`, `probe_t.gd`, `probe_audio_*.gd`, `probe_min_repro*.gd`, `process_snake_sfx.py`.
- **PowerShell Runner, Audit, Backup & Cleanup (`.ps1` — `26` ta):** `run_all_847.ps1`, `run_all_848.ps1`, `run_all_851.ps1`, `run_all_852.ps1`, `create_backup_851.ps1`, `create_backup_852.ps1`, `archive_unused_851.ps1`, `archive_files_852.ps1`, `analyze_assets_851.ps1`, `build_manifest_data_851.ps1`, `analyze_code_852.ps1`, `check_locals_warnings_852.ps1`, `check_warnings_852.ps1` hamda dastlabki import/audit skriptlari (`copy_*.ps1`, `inspect_*.ps1`, `audit_assets.ps1`, `check_*.ps1`, `list_env_packs.ps1`, `process_snake_sfx.ps1`).
