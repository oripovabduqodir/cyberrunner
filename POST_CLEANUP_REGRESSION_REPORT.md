# POST_CLEANUP_REGRESSION_REPORT.md — 8.5.5 Yakuniy Post-Cleanup Regressiya Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Kanonik Git Root:** `D:\Tizim\Cyber Runner\cyberrunner` (`HEAD: 37aa5e36c8b927c1f09682f7ec3274a30f609aaa`, `main`, `origin: https://github.com/oripovabduqodir/cyberrunner.git`)  
**Dvigatel:** `Godot Engine v4.7.2.stable.mono.official.ed1daf0bf` (`gl_compatibility`, `1280×720`, `Nearest`, `60 Hz` Physics, `Sensor Landscape`)

---

## 1. Xavfsizlik Snapshot & Muhit Himoyasi
- **Pre-Export Backup:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_EXPORT_855_20261205_000645`
  - **Loyiha nusxasi:** `1,948` fayl / `29,119,482 B` (`SHA-256`: `MISMATCH=0`, `MISSING=0`).
  - **Umumiy snapshot (tashqi `scratch_tests/` + manifestlar bilan):** `2,184` fayl / `30,871,941 B`.
- **Real Foydalanuvchi Ma’lumotlari:** `%APPDATA%\Godot\app_userdata\CYBER RUNNER\progress.cfg` (`65 B`, `SHA-256: 4F99E602D47BC4F38D107980311CF2E86C41FDD8A4B0BFD0F768DFCF28D4B862`) testlardan oldin va keyin o‘zgarishsiz himoyalangan (`settings.cfg` mavjud emas); barcha test/probe skriptlari izolyatsiyalangan `APPDATA` papkalarida bajarildi.
- **Tashqi Reference Kataloglar & Eski Backup/Arxivlar:** `CYBER_RUNNER_Graphics_Reference/` (`1,396` fayl) va `CYBER_RUNNER_Audio_Reference/` (`646` fayl) hamda `8.5.1–8.5.4` backup/arxivlari 100% o‘zgarishsiz saqlandi.

---

## 2. Integratsion Test Natijalari (`8.5.1–8.5.5`)
- **`8.5.5` Post-Cleanup Regressiya Skripti (`verify_post_cleanup_regression_855.gd`):**
  - *Dastlabki ishga tushirish eslatmasi:* birinchi marta `_g13` guruhi `omega_x.gd` dagi `score_reward` o‘rniga `score_value` ni tekshirgani uchun `19/19` (`183/183`) natija chiqqan; `_g13` `score_reward` ga tuzatilgandan keyin yakuniy natija **`20/20` guruh, `186/186` assert PASS, `0` fail, `0` orphan node**.
- **To‘liq Avtomatik Skript To‘plami (`28/28` PASS):**
  - `verify_post_cleanup_regression_855.gd` (`8.5.5`), `verify_export_resource_filtering_854.gd` (`699/699`), `verify_license_repository_cleanup_853.gd` (`433/433`), `verify_dead_code_debug_cleanup_852.gd` (`191/191`), `verify_unused_asset_cleanup_851.gd` (`1003/1003`), `verify_final_mobile_readiness_848.gd` (`804/804`), `verify_mobile_lifecycle_847.gd` (`132/132`), `verify_mobile_ui_846.gd` (`44/44`), `verify_vfx_optimization_845.gd` (`53/53`), `verify_audio_memory_optimization_844.gd` (`155/155`), `verify_cpu_optimization_843.gd` (`74/74`), `verify_graphics_optimization_842.gd`, `verify_mobile_audit_841.gd`, `verify_final_gameplay_838.gd` (`241/241`), `verify_game_feel_837.gd`, `verify_boss_fight_836.gd`, `verify_level_design_835.gd`, `verify_enemy_ai_834.gd`, `verify_combat_balance_833.gd`, `verify_player_movement_832.gd`, `verify_gameplay_audit_831.gd`, `verify_audio_arch.gd`, `verify_soundtrack_822.gd`, `verify_player_weapon_sfx_823.gd`, `verify_enemy_boss_sfx_824.gd`, `verify_omega_combat.gd`, `verify_omega_x.gd`, `probe_wm_close.gd` (`SCRIPTS_28_SUMMARY total=28 pass=28 fail=0`).
- **Sahnalar & Responsive UI:**
  - **`35/35` `.tscn` sahna** bexato yuklandi va ochildi (`SCENES_35_SUMMARY total=35 pass=35 fail=0`).
  - **`50/50` Mobile UI & `300/300` Safe Area matritsasi:** `overlaps=0`, `vp_oob=0`, `safe_oob=0` (`PROBE_UI_855_EXIT=0`, `MOBILE_25_AUDIT combos=25 overlaps=0 oob=0`).

---

## 3. Haqiqiy Full-Source Filtr Sinovi, `LOW-855-1` va Standalone PCK Runtime
- **Staging Nusxa (`CYBER_RUNNER_FILTER_TEST_855_20261205_000919`):** Barcha `42` `.md`, `19` `.gitkeep`, `EXPORT_RESOURCE_MANIFEST.csv`, `EXPORT_*.txt` hamda `5` ta test chiqindi fayli (`test_dummy.log`, `.tmp`, `.bak`, `dummy.keystore`, `export_credentials.cfg`) oldindan o‘chirilmasdan `--import` va `--export-pack` sinovdan o‘tkazildi.
- **Topilgan va Tuzatilgan Regressiya (`LOW-855-1`):** Godot CSV importeri `EXPORT_RESOURCE_MANIFEST.csv` ni `9` ta `.translation` (`EXPORT_RESOURCE_MANIFEST.*.translation`, `+919,096 B`) fayliga aylantirib `exclude_filter="*.csv"` dan o‘tkazib yuborgani aniqlandi. [ANDROID_EXPORT_FILTER_BLUEPRINT.md](ANDROID_EXPORT_FILTER_BLUEPRINT.md) va [PRE_EXPORT_EXCLUSION_CANDIDATES.md](PRE_EXPORT_EXCLUSION_CANDIDATES.md) ga **`*.translation, EXPORT_*`** qo‘shildi.
- **Qayta Sinov Natijasi:** `FILTER_STAGE_IMPORT_EXIT=0`; `final_855.pck` = **`10,165,276 B` (`9.69 MiB`), `644` yozuv** (`ctex=149`, `sample=78`, `oggv=3`, `gd=46`, `tscn=35`, `tres=7`, `shdr=1`, `lic=3`; `md=0`, `csv=0`, `trans=0`, `exp_txt=0`, `bad_dummy_git_temp=0`, `user_cfg=0`). *(Qayd: bu `.pck` hajmi, Android APK/AAB hajmi emas).*
- **Standalone `.pck` Runtime (`CYBER_RUNNER_PCK_STANDALONE_855_20261205_000919`):** Manba fayllarsiz (`STANDALONE_LOOSE_SOURCE_FILES=1` — faqat `final_855.pck`) katalogdan `STANDALONE_PCK_RUNTIME_EXIT=0`, `PCK_STANDALONE_RUNTIME pass=33 sfx_resolved=60 fail=0 orphans=0`.

---

## 4. OpenGL Vizual Tekshiruv, Benchmark va Stress Natijalari
- **OpenGL Skrinshotlar (`13/13`, `1280×720`, `VISUAL_855 EXIT=0`, `orphans=0`):** `01_main_menu`..`13_game_completed` gacha barcha `13` kadr generatsiya qilindi; `5` ta asosiy sahna (`04_credits_menu`, `05_neon_city_intro`, `07_neon_city_industrial`, `08_secret_laboratory`, `12_omega_x_phase03`) vizual tekshirildi — `0` yo‘qolgan plitka, sprait yoki UI teksturasi (foiz farqlari parallax/yomg‘ir harakati sababli).
- **Headless `24`-Kombinatsiyali Mobil Benchmark (`baseline_855_mobile_24.txt`, `MOBILE24_855_EXIT=0`):**
  - `MainMenu`, `NeonCity`, `SecretLaboratory`, `FinalBattle` × `3` VFX × `2` FPS (`30`/`60`) barchasi o‘tdi (`orphans=0`).
  - `TEX_AUDIT`: `148` PNG, `392,299 B` diskda, `16,005,776 B` (`15.26 MiB`) decoded `RGBA8`, `with_alpha=140`.
  - `AUDIO_AUDIT`: `78` WAV (`2,434,292 B` disk, `692,024 B` = `0.66 MB` PCM/QOA byudjet, `44.1 kHz` mono), `3` OGG (`8,304,332 B`, `544.0 s`).
  - `LIFECYCLE_AUDIT`: `102 -> 443 -> 102` node, `80.84 -> 93.32 -> 80.97 MB`, `orphans=0`.
- **OpenGL Render Benchmark (`1280×720`, `VSync OFF`, `RENDERED_BENCH_855 EXIT=0`):**
  - `MainMenu`: `1484.9 FPS` (`med 0.56 ms`, `P95 1.23 ms`, `33.3 dc`, `16.12 MB` VRAM).
  - `NeonCity_Intro`: `1058.1 FPS` (`med 0.75 ms`, `P95 2.04 ms`, `34.0 dc`, `24.23 MB` VRAM).
  - `NeonCity_Rooftops`: `969.7 FPS` (`med 0.85 ms`, `P95 2.12 ms`, `34.1 dc`, `24.23 MB` VRAM).
  - `SecretLab_Combat`: `1261.0 FPS` (`med 0.66 ms`, `P95 1.48 ms`, `30.7 dc`, `27.40 MB` VRAM).
  - `FinalBattle_Corridor`: `1284.9 FPS` (`med 0.64 ms`, `P95 1.51 ms`, `35.1 dc`, `33.32 MB` VRAM).
  - `OMEGA_X_Phase03`: `1202.2 FPS` (`med 0.70 ms`, `P95 1.58 ms`, `40.5 dc`, `33.36 MB` VRAM).
- **2-Siklli Stress Test (`probe_stress_855.gd`, `STRESS_EXIT=0`):**
  - Cycle 1: `58.33 -> 93.38 -> 81.77 MB` (`44 -> 443 -> 103` node).
  - Cycle 2: `81.77 -> 94.41 -> 81.91 MB` (`103 -> 444 -> 103` node).
  - Yakun: `sfx_players=0`, `loops=0`, `proj_pool=200`, `ghost_pool=12`, `final_orphans=0`.

---

## 5. Yakuniy Cheklovlar va Reliz Qarorlari
- **Stage `8.5` (Project Cleanup & Pre-Export Preparation):** **TEXNIK JIHATDAN TO‘LIQ YAKUNLANDI**.
- **Android Binary Distribution:** **`CONDITIONALLY READY`** (`9.1–9.2` bosqichda Standard vs Mono qarori, JDK/SDK/Templates, `export_presets.cfg` va keystore kerak).
- **Real Android Device Testing:** **`PENDING DEVICE TEST`**.
- **Public GitHub Source Redistribution:** **`NOT READY`** (`CraftPix Free License` xom PNG + `37aa5e3` tarixi; Private repo esa `READY`).
- **Audio `8.2.5–8.2.7`:** **`DEFERRED`**; jonli eshitish va foydalanuvchi `F5` tasdig‘i **`PENDING`**.
