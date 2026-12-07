# UNUSED_ASSET_CLEANUP_REPORT.md — 8.5.1-BOSQICH Ishlatilmayotgan Grafik Resurslarni Tozalash Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Git Repository Root:** `D:\Tizim\Cyber Runner` (ichki repo: `D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Renderer:** `Godot Engine v4.7.2.stable.mono` (`gl_compatibility`, `1280×720`, `canvas_items` / `expand`, `Nearest`, `Sensor Landscape = 4`, `60 Hz` Physics)  
**Holat:** **`8.5.1 YAKUNLANDI — `30` ta `CONFIRMED_UNUSED` PNG (`21` eski/placeholder + `9` unused `neon_city/` atlas manbasi) va `30` `.png.import` arxivlandi (`178 -> 148` PNG); `15/15` (`1003/1003`) yangi cleanup test, `24/24` skript, `35/35` sahna, `12/12` OpenGL skrinshot, `24/24` mobil benchmark, `50/50` + `300/300` Safe Area `PASS` (`0` orphan, `0` leak); Foydalanuvchi `F5` tasdig‘i kutilmoqda.**

---

## 1. Zaxira Nusxa va Foydalanuvchi Ma’lumotlari Himoyasi
- **Pre-Cleanup Backup:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_851_20261203_201656` (`1,768` fayl, `36,412,263` B; `1,305/1,305` `cyberrunner/` fayli `13,245,145` B, `0` SHA-256 nomuvofiqlik, `0` critical missing — [PRE_CLEANUP_BACKUP_REPORT.md](PRE_CLEANUP_BACKUP_REPORT.md)).
- **User Data (`user://`):** Real `%APPDATA%\Godot\app_userdata\CYBER RUNNER\progress.cfg` (`65` B, `SHA-256: 4F99E602...`) `user_data/real_appdata/` ga zaxiralandi; barcha testlar izolyatsiya qilingan `$env:APPDATA` muhitida bajarildi.
- **Reference Papkalari:** `CYBER_RUNNER_Graphics_Reference/` (`1,396` fayl, `28,669,027` B) va `CYBER_RUNNER_Audio_Reference/` (`646` fayl, `73,594,561` B) mutlaqo o‘zgarishsiz qoldi.

---

## 2. Dependency Analysis & `Neon City` Legacy Source Tekshiruvi
`ResourceLoader.get_dependencies()`, `ResourceUID`, `.tscn`/`.tres`/`.gd`/`.gdshader`/`project.godot` statik tahlili hamda runtime sahna yuklash orqali barcha `178` ta PNG tekshirildi:
1. **Oldingi `21` ta PNG (`8.4.2` ro‘yxati):** Barchasi (`lab_bg.png`, `neon_city_sky.png`, `skyline_far.png`, `skyline_mid.png`, `tower_bg.png`, `player_cyber_warrior.png`, `player_placeholder.png`, `attack_drone.png`, `elite_robot.png`, `omega_x.png`, `patrol_robot.png`, `security_turret.png`, `lab_tileset.png`, `neon_city_props.png`, `neon_city_tileset.png`, `plasma_pistol.png`, `plasma_projectile.png`, `enemy-shot-2/3.png`, `shot-hit-2/3.png`) **`CONFIRMED_UNUSED`** (`0` direct/indirect/UID/dynamic havola) ekanligi qayta tasdiqlandi -> **`ARCHIVE_UNUSED`**.
2. **`Neon City` Atlasining `15` ta Legacy Source Plitkasi (`assets/tilesets/neon_city/*.png`):**
   - **`9` tasi `CONFIRMED_UNUSED`** (`Box1.png`, `Fence1.png`, `IndustrialTile_03/04/05/06/11/79/80.png`) — `8.4.2` da `neon_city_atlas.png` (`144×144`) ga birlashtirilgan va boshqa sahnada ishlatilmaydi -> **`ARCHIVE_UNUSED`**.
   - **`6` tasi `ACTIVE_DIRECT` (`KEEP`):** `IndustrialTile_02/55/56/57.png` ([main_menu.tscn](scenes/ui/main_menu.tscn) showcase platformasi) va `IndustrialTile_74/75.png` ([tower_tileset.tres](resources/tower_tileset.tres) / `FinalBattle`) loyihada saqlandi.
3. **Faol Duplicate Teksturalar:** SHA-256 va decoded `RGBA8` piksel hash tekshiruvi `4` guruh (`11` fayl) — barchasi `resources/omega_x_sprite_frames.tres` tarkibidagi `53` himoyalangan OMEGA-X kadrlari ichida (`KEEP`). Yashirin piksel dublikatlari `0`.
4. **Dinamik Yuklash:** `preload()` orqali `.gd` skriptlarda yuklanadigan `26` PNG (`neon_city.gd`, `secret_laboratory.gd`, `final_battle.gd`, `projectile.gd`) to‘liq himoyalandi. `UNCERTAIN = 0`.

---

## 3. Arxivlash, Import Cache & Before/After O‘lchovlar
`30` ta `CONFIRMED_UNUSED` PNG va `30` ta `.png.import` sidecari (`60` fayl) `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657` ga asl nisbiy tuzilma bilan ko‘chirildi (`0` hash mismatch; tiklash yo‘riqnomasi — [ASSET_RESTORE_GUIDE.md](ASSET_RESTORE_GUIDE.md)).

| Ko‘rsatkich | Cleanupdan Oldin (`8.4.8`) | Cleanupdan Keyin (`8.5.1`) | Farq |
|---|---:|---:|---|
| **PNG soni** | `178` | **`148`** | **`-30`** (`-16.85%`) |
| **PNG disk hajmi (`bytes`)** | `604,401` | **`392,299`** | **`-212,102 B`** (`-35.09%`) |
| **Decoded `RGBA8` katalog hajmi (`MiB`)** | `34.26` (`35,925,216 B`) | **`15.26`** (`16,005,776 B`) | **`-19.00 MiB`** (`-55.44%`) |
| **Import sidecar soni / hajmi (`.import`, `assets/`+root)** | `260` / `215,338 B` | **`230`** / **`186,464 B`** | **`-30`** / **`-28,874 B`** |
| **Arxivlangan hajm (`30 PNG + 30 .import`)** | `0` | **`240,976 B`** | **`0` RESTORED** |
| **Production `assets/` hajmi (`bytes`)** | `11,563,961` | **`11,322,985`** | **`-240,976 B`** |
| **Production loyiha (`.godot`/`.git` siz)** | `704` fayl / `12,500,782 B` | `644` asset+kod* / **`12,259,806 B`** | `-60` fayl (`-240,976 B`) |
| **`.godot/` cache (saqlangan)** | `678` fayl / `15,146,386 B` | `678` fayl / `15,146,386 B` | Yopiq editor buzilmadi** |

*\*Qayd: Cleanup hisobot hujjatlari yaratilishidan oldingi bevosita `Before/After` resurs o‘lchovi. \*\*Godot `--headless --import` Editor chiqishida backtrace bergani va butun `.godot/` ni majburiy o‘chirish taqiqlangani uchun `Section 13` qoidasiga ko‘ra `.godot/` cache saqlab qolindi (`60` ta eskirgan `.ctex`/`.md5` yozuvlari `22,406` B keyingi editor ochilishida yangilanadi; cache qisqarishi APK hajmi sifatida hisoblanmadi).*

---

## 4. Visual Fidelity, Regressiya va Benchmark Natijalari
- **Visual Fidelity (`12` ta Rendered OpenGL `1280×720` Ssenariy — Before vs After):**
  - `MainMenu` (`99.82%`), `LevelSelect` (`99.00%`), `SettingsMenu` (`98.04%`), `NeonCity_Intro` (`99.86%`), `OMEGA_X_Phase01` (`99.98%`), `OMEGA_X_Phase02` (`93.95%`), `OMEGA_X_Phase03` (`89.27%`), `GameCompleted` (`97.49%`); harakat/yomg‘ir/dushman kadrli ssenariylar (`Rooftops` `42.48%`, `Industrial` `32.34%`, `SecretLab` `79.83%`, `FinalBattle` `83.83%`) `read_file` orqali ko‘zdan kechirildi — **`0` missing tile, `0` missing sprite, `0` texture bleeding, `0` orphan node**.
- **Yangi Test (`verify_unused_asset_cleanup_851.gd`):**
  - Birinchi yugurtirishda test skriptidagi `3` ta syntaksis/node-yo‘l xatosi (`Tile1`->`TopL`, `omega_laser_fire`->`boss_laser_fire`, `Projectile.setup`->`launch`) sabab `11/14` chiqqan edi; test tuzatilib qayta o‘tkazilganda **`15/15` guruh, `1003/1003` assert `PASS`**, **`orphans=0`**, `peak_ws_mb=161.63`, `peak_pm_mb=118.39` bilan yakunlandi.
- **Mavjud `verify_*` Migratsiyasi (`Section 22`, faqat PNG count/bytes):**
  - `verify_mobile_audit_841.gd` (`163–164`): `178 -> 148`, `604401 -> 392299`.
  - `verify_vfx_optimization_845.gd` (`262`): `178 -> 148`.
  - `verify_final_mobile_readiness_848.gd` (`265`): `178 -> 148` (`804` assert `PASS` — `30` PNG sikli kamaygani uchun).
- **To‘liq Regressiya (`24` skript + `35` sahna + `24`-kombinatsiya + `50/300` UI):**
  - `23/23` mavjud skript birinchi urinishda `EXIT=0` + tuzatilgan `verify_unused_asset_cleanup_851.gd` `EXIT=0` -> **`24/24 PASS`**, **`35/35` sahna `PASS`**, **`MOBILE24_851_EXIT=0`** (`base=102 -> 443 -> 102`, `80.84 -> 93.33 -> 80.97 MB`, `orphans=0`), **`MATRIX_50` (`0/0`)** va **`MATRIX_300` (`0/0/0`)** **`PASS`**.
- **Rendered OpenGL Post-Cleanup Regressiya (`warmup=1.0s, measure=3.0s`):**
  - `MainMenu`: `1211.8 FPS`, `dc=33.0`, `70.50 MB` static
  - `NeonCity_Intro`: `1085.1 FPS`, `dc=35.6`, `83.12 MB` static
  - `OMEGA_X_Phase03`: `1184.9 FPS`, `dc=44.5`, `86.98 MB` static (`0` regressiya; unused PNG olib tashlash runtime RAM/FPS ni avtomatik oshiradi deb da’vo qilinmaydi).

---

## 5. Keyingi Bosqichlarga Qoldirilgan Masalalar (`8.5.2–8.5.5`)
- `8192`-baytlik untracked terminal fayli (`sional Graphics and OMEGA-X Boss AIgit push origin main`) hamda `scratch/` / debug tekshiruvlari **Stage `8.5.2` (Dead Code & Debug Cleanup)** da hal qilinadi.
- `Snake (F8 Studios)` `7` WAV GitHub qayta tarqatish huquqi **Stage `8.5.3` (License & Repository Cleanup)** da ko‘riladi (`8.2.5–8.2.7 DEFERRED`).
- `export_presets.cfg` yaratish va APK/AAB eksport **9-bosqich** (`PENDING DEVICE TEST`).
