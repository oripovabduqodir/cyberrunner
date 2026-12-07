# ASSET_CLEANUP_MANIFEST.md — Stage 8.5.1 Unused Asset Cleanup Manifest

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Pre-Cleanup To‘liq Backup:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_851_20261203_201656` (`VERIFICATION=PASS`, `0` hash mismatch)  
**Removed Assets Archive:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657` (`30` PNG + `30` `.png.import` = `60` fayl, `240,976` bayt, `0` hash mismatch)

---

## 1. Qisqacha Natija
- **Before (`8.4.8`):** `178` PNG (`604,401` B diskda, `35,925,216` B / `34.26 MiB` decoded RGBA8), `260` `.import` (`215,338` B)
- **Archived (`8.5.1`):** **`30` PNG** (`212,102` B diskda, `19,919,440` B / `19.00 MiB` decoded RGBA8) + **`30` `.png.import`** (`28,874` B) = **`240,976` B** arxivga ko‘chirildi
- **After (`8.5.1`):** **`148` PNG** (`392,299` B diskda, `16,005,776` B / `15.26 MiB` decoded RGBA8), `230` `.import` (`186,464` B)
- **`UNCERTAIN`:** `0` | **`DEVELOPMENT_ONLY`:** `0` | **`RESTORED`:** `0`

---

## 2. Arxivlangan `30` ta `CONFIRMED_UNUSED` Grafik Resurslar (`ARCHIVE_UNUSED`)
*Barchasi `CYBER_RUNNER_PRE_CLEANUP_851_20261203_201656/cyberrunner/` da to‘liq backupda saqlanadi va `CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657/` ga nisbiy katalog tuzilmasi hamda `.png.import` bilan ko‘chirilgan. Direct=0, Indirect=0, Dynamic=NO.*

| № | Resource Path | Filename | Category | PNG (B) | Import (B) | Size | UID | SHA-256 (birinchi 16) | Class / Decision | Sabab |
|---:|---|---|---|---:|---:|---|---|---|---|---|
| 1 | `res://assets/backgrounds/lab_bg.png` | `lab_bg.png` | Background | `37,223` | `940` | `1280×720` | `uid://25gp7pl0wuy6` | `B653367F3D164EF0` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.4` da `lab_night_1..5.png` bilan almashtirilgan eski placeholder |
| 2 | `res://assets/backgrounds/neon_city_sky.png` | `neon_city_sky.png` | Background | `3,715` | `962` | `1280×360` | `uid://bspdww31iefxj` | `C0426E8899BAAC25` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.3` da Warped City parallax qatlamlari bilan almashtirilgan |
| 3 | `res://assets/backgrounds/skyline_far.png` | `skyline_far.png` | Background | `45,521` | `956` | `1440×720` | `uid://cdobpjsbwt1y7` | `4C28983EE33E9342` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.3` da `skyline-a/b.png` bilan almashtirilgan original placeholder |
| 4 | `res://assets/backgrounds/skyline_mid.png` | `skyline_mid.png` | Background | `38,729` | `956` | `1440×720` | `uid://cemknfhe81fm6` | `814DBEF5DA8C8E57` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.3` da `buildings-bg.png` bilan almashtirilgan |
| 5 | `res://assets/backgrounds/tower_bg.png` | `tower_bg.png` | Background | `41,647` | `947` | `1280×720` | `uid://craj4titc2nut` | `3A613BF5DC5F56AA` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.5` da `FinalBattle` parallax foniga o‘tilgan |
| 6 | `res://assets/characters/player_cyber_warrior.png` | `player_cyber_warrior.png` | Player Legacy | `11,549` | `982` | `384×640` | `uid://cmxfno6qmtkq8` | `31BB546DD29CA3B8` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.1` da `Cyborg_*.png` SpriteFrames bilan almashtirilgan |
| 7 | `res://assets/characters/player_placeholder.png` | `player_placeholder.png` | Player Legacy | `1,530` | `976` | `128×96` | `uid://dvl7bma7bn38c` | `5BF6BC9E32C033F2` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | Ilk prototip player placeholderi |
| 8 | `res://assets/enemies/attack_drone.png` | `attack_drone.png` | Enemy Legacy | `1,110` | `955` | `128×96` | `uid://doi67ylrmtnac` | `50DDC3EB0C388256` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.7` da `drone_3/` CraftPix spritelari bilan almashtirilgan |
| 9 | `res://assets/enemies/elite_robot.png` | `elite_robot.png` | Enemy Legacy | `2,133` | `952` | `192×160` | `uid://b6b1pf8p6cf3k` | `756EF6F5AB7D5800` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.6` da `elite_robot_pack/` bilan almashtirilgan |
| 10 | `res://assets/enemies/omega_x.png` | `omega_x.png` | Boss Legacy | `6,448` | `940` | `384×320` | `uid://ddfiyes4syjyk` | `27F706F22C708780` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.9` da `boss/omega_x/` (`53` kadr) bilan almashtirilgan |
| 11 | `res://assets/enemies/patrol_robot.png` | `patrol_robot.png` | Enemy Legacy | `2,230` | `954` | `192×160` | `uid://n0y1hlg15jpl` | `810911992F3B95AF` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.6` da `patrol_robot_pack/` bilan almashtirilgan |
| 12 | `res://assets/enemies/security_turret.png` | `security_turret.png` | Enemy Legacy | `971` | `964` | `128×96` | `uid://b76uu1grys1uv` | `FFE5630AB78D5B3B` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.7` da `turret/turret-1..6.png` bilan almashtirilgan |
| 13 | `res://assets/tilesets/lab_tileset.png` | `lab_tileset.png` | Tileset Legacy | `1,649` | `953` | `256×160` | `uid://cawwnoduffnld` | `133C6E735F0D821D` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.4` da `secret_lab/power_station_tileset.png` ga o‘tilgan |
| 14 | `res://assets/tilesets/neon_city_props.png` | `neon_city_props.png` | Props Legacy | `1,216` | `965` | `256×128` | `uid://bfp03hs3g5ntq` | `229D546F0CD1BECC` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `props/neon_city/*.png` bilan almashtirilgan |
| 15 | `res://assets/tilesets/neon_city_tileset.png` | `neon_city_tileset.png` | Tileset Legacy | `1,996` | `971` | `256×192` | `uid://cxvasfjqjcx5s` | `8684AC42D4A70FE0` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | Eski prototip tileset sheet |
| 16 | `res://assets/weapons/plasma_pistol.png` | `plasma_pistol.png` | Weapon Legacy | `299` | `958` | `64×32` | `uid://cj68m2lm541wx` | `677C8AB9E64D10FD` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `8.1.2` da `plasma_pistol_gun.png` ga o‘tilgan |
| 17 | `res://assets/weapons/plasma_projectile.png` | `plasma_projectile.png` | Weapon Legacy | `170` | `970` | `32×16` | `uid://dbub4chfgtby0` | `DC9F40E738E683A8` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `plasma_bullet.png` + `enemy-shot-1.png` ga o‘tilgan |
| 18 | `res://assets/weapons/fx/enemy-shot-2.png` | `enemy-shot-2.png` | VFX Unused | `1,040` | `957` | `15×11` | `uid://jk5wn6unctt1` | `CB258E05F3C02195` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | Faqat `enemy-shot-1.png` `projectile.gd` da ishlatiladi |
| 19 | `res://assets/weapons/fx/enemy-shot-3.png` | `enemy-shot-3.png` | VFX Unused | `1,046` | `957` | `15×11` | `uid://5bak7aidueo2` | `02C070400173004D` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | Hech bir sahna yoki skriptda bog‘lanmagan |
| 20 | `res://assets/weapons/fx/shot-hit-2.png` | `shot-hit-2.png` | VFX Unused | `1,033` | `952` | `15×11` | `uid://dr1cg6mygwmqx` | `2F809EA9D169B593` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | Faqat `shot-hit-1.png` `projectile.tscn` da ishlatiladi |
| 21 | `res://assets/weapons/fx/shot-hit-3.png` | `shot-hit-3.png` | VFX Unused | `1,012` | `952` | `15×11` | `uid://dllkrb1a7vpch` | `095B3E47C40CDD32` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | Hech bir sahna yoki skriptda bog‘lanmagan |
| 22 | `res://assets/tilesets/neon_city/Box1.png` | `Box1.png` | Atlas Legacy (`8.4.2`) | `1,025` | `942` | `32×32` | `uid://bapnrdpblomqx` | `74F87185150C6A45` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `neon_city_atlas.png` `(1,3)` ga ko‘chirilgan; boshqa sahna yo‘q |
| 23 | `res://assets/tilesets/neon_city/Fence1.png` | `Fence1.png` | Atlas Legacy (`8.4.2`) | `1,059` | `948` | `32×32` | `uid://bvb3brre6gwws` | `1D6CBA23C313B7AB` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `neon_city_atlas.png` `(2,3)` ga ko‘chirilgan; boshqa sahna yo‘q |
| 24 | `res://assets/tilesets/neon_city/IndustrialTile_03.png` | `IndustrialTile_03.png` | Atlas Legacy (`8.4.2`) | `1,033` | `981` | `32×32` | `uid://b6ln3suvxcdx3` | `1D07735512570A9D` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `neon_city_atlas.png` `(0,3)` ga ko‘chirilgan; boshqa sahna yo‘q |
| 25 | `res://assets/tilesets/neon_city/IndustrialTile_04.png` | `IndustrialTile_04.png` | Atlas Legacy (`8.4.2`) | `1,156` | `980` | `32×32` | `uid://n5vtsnoalodn` | `490C1F21F233742D` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `neon_city_atlas.png` `(0,0)` ga ko‘chirilgan; boshqa sahna yo‘q |
| 26 | `res://assets/tilesets/neon_city/IndustrialTile_05.png` | `IndustrialTile_05.png` | Atlas Legacy (`8.4.2`) | `1,090` | `981` | `32×32` | `uid://bwtm3h3pq4e04` | `42AB5CF1CA4844E1` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `neon_city_atlas.png` `(1,0)` ga ko‘chirilgan; boshqa sahna yo‘q |
| 27 | `res://assets/tilesets/neon_city/IndustrialTile_06.png` | `IndustrialTile_06.png` | Atlas Legacy (`8.4.2`) | `1,153` | `980` | `32×32` | `uid://dxlhosevxcly` | `312CAC14F911B7FA` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `neon_city_atlas.png` `(2,0)` ga ko‘chirilgan; boshqa sahna yo‘q |
| 28 | `res://assets/tilesets/neon_city/IndustrialTile_11.png` | `IndustrialTile_11.png` | Atlas Legacy (`8.4.2`) | `1,038` | `981` | `32×32` | `uid://con5ydnjoxxdf` | `55B9F8E2E51E0409` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `neon_city_atlas.png` `(0,1)` ga ko‘chirilgan; boshqa sahna yo‘q |
| 29 | `res://assets/tilesets/neon_city/IndustrialTile_79.png` | `IndustrialTile_79.png` | Atlas Legacy (`8.4.2`) | `1,108` | `981` | `32×32` | `uid://b3agvw5g8tf5l` | `7963A609C1DA9DDD` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `neon_city_atlas.png` `(2,2)` ga ko‘chirilgan; boshqa sahna yo‘q |
| 30 | `res://assets/tilesets/neon_city/IndustrialTile_80.png` | `IndustrialTile_80.png` | Atlas Legacy (`8.4.2`) | `1,173` | `981` | `32×32` | `uid://bs213k4c28tm2` | `4DE7F7F7743B527D` | `CONFIRMED_UNUSED` / `ARCHIVE_UNUSED` | `neon_city_atlas.png` `(3,2)` ga ko‘chirilgan; boshqa sahna yo‘q |

*Tiklash yo‘riqnomasi: Yuqoridagi istalgan fayl va uning `.png.import` sidecari `CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657/<relative_path>` dan `D:\Tizim\Cyber Runner\cyberrunner\<relative_path>` ga nusxalanadi ([ASSET_RESTORE_GUIDE.md](ASSET_RESTORE_GUIDE.md)).*

---

## 3. Saqlab Qolingan (`KEEP`) `Neon City` Source Teksturalari (`6` ta) & Atlas Mapping
*`8.4.2` da `neon_city_atlas.png` (`144×144`, `2,055 B`) yaratilganda ushbu `6` ta individual `32×32` plitka boshqa sahna va TileSetlarda faol bo‘lib qolgani uchun **`KEEP` (`ACTIVE_DIRECT`/`ACTIVE_INDIRECT`)** deb tasdiqlandi:*

| Fayl | PNG (B) | UID | SHA-256 | Faol Bog‘lanish (`KEEP` sababi) |
|---|---:|---|---|---|
| `res://assets/tilesets/neon_city/IndustrialTile_02.png` | `1,164` | `uid://u3rv0oxypef2` | `19782BD134F6E79993843057BE55D1BC66324707837C2801B39F18C6D41B9EA4` | `scenes/ui/main_menu.tscn` (Showcase platforma) |
| `res://assets/tilesets/neon_city/IndustrialTile_55.png` | `1,090` | `uid://bqqfjuuwbhdr5` | `CC4392090AFF010BC629841E43BE04905098F9A5A308251C530E6A7EF1B93700` | `scenes/ui/main_menu.tscn` (Showcase platforma) |
| `res://assets/tilesets/neon_city/IndustrialTile_56.png` | `1,137` | `uid://c54ytfacgsb5h` | `C52CD12A9A6CEA5FB86CEF3407E8672D5072FC314A031F3628EECC8FD5E370D5` | `scenes/ui/main_menu.tscn` (Showcase platforma) |
| `res://assets/tilesets/neon_city/IndustrialTile_57.png` | `1,089` | `uid://i6icfwm1c5db` | `8F7BA3DABE9CA1E438C578D3005B2B6E63EF5FAB435760AF2FF4AC1005263E4F` | `scenes/ui/main_menu.tscn` (Showcase platforma) |
| `res://assets/tilesets/neon_city/IndustrialTile_74.png` | `1,164` | `uid://cohhso2g21wtm` | `385F7081DED117019CC7FF3DCD81FB223D64B168E88AED05126E21A79D4B4709` | `resources/tower_tileset.tres` (`FinalBattle`) |
| `res://assets/tilesets/neon_city/IndustrialTile_75.png` | `1,100` | `uid://c5hhlj4sre03q` | `9927A60D53DC543DD2E5E3B9871393FD274C40F4756FABE0FC92745AF7BEEE78` | `resources/tower_tileset.tres` (`FinalBattle`) |

---

## 4. Faol Dublikat Teksturalar Auditi (`KEEP` — O‘chirilmadi)
*Barcha `178` PNG ning SHA-256 hamda decoded `RGBA8` piksel hash tahlilida faqat quyidagi `4` ta aniq binar/piksel dublikat guruh (`11` ta fayl) topildi; boshqa metadata-farqli yashirin piksel dublikatlari **yo‘q** (`0`). Barchasi `resources/omega_x_sprite_frames.tres` (`CC BY 4.0`, chierit) dagi faol `53` Boss kadriga tegishli:*

1. `SHA256=137D0B5B1209CE5D...` (`192×128`, `1,288 B`): `death/death_15.png`, `death/death_16.png` — **`KEEP`** (`OMEGA-X` himoyalangan)
2. `SHA256=75B4967FF95AD3EB...` (`192×128`, `4,321 B`): `walk/walk_1.png`, `walk/walk_2.png` — **`KEEP`**
3. `SHA256=90E9AADF1317AED5...` (`192×128`, `4,441 B`): `walk/walk_6.png`, `walk/walk_7.png` — **`KEEP`**
4. `SHA256=9ECE820CF41E9BEF...` (`192×128`, `4,546 B`): `attack_1/1_atk_1.png`, `attack_1/1_atk_14.png`, `death/death_1.png`, `idle/idle_1.png`, `idle/idle_2.png` — **`KEEP`**

---

## 5. Saqlangan `148` ta Faol PNG Kategoriyalari (`KEEP`)
| Kategoriya (`res://assets/...`) | Fayllar Soni | Disk Hajmi (B) | Decoded RGBA8 (MiB) | Tasnif |
|---|---:|---:|---:|---|
| `backgrounds/` (`neon_city/`, `secret_lab/`) | `11` | `59,433` | `6.72` | `ACTIVE_DIRECT` |
| `characters/cyborg/` | `9` | `15,046` | `0.40` | `ACTIVE_DIRECT` (`SpriteFrames`) |
| `enemies/` (`boss/omega_x/`, `drone_3/`, `elite_robot_pack/`, `patrol_robot_pack/`, `turret/`) | `73` | `251,490` | `7.13` | `ACTIVE_DIRECT` / `ACTIVE_INDIRECT` |
| `props/` (`neon_city/` + `secret_lab/`) | `31` | `34,642` | `0.38` | `ACTIVE_DIRECT` (`.tscn` + `.gd` `preload`) |
| `tilesets/` (`neon_city_atlas.png`, `6` ta `neon_city/`, `5` ta `secret_lab/`) | `12` | `15,675` | `0.48` | `ACTIVE_DIRECT` (`TileSet` + `MainMenu`) |
| `weapons/` (`cyber_blade_slash`, `plasma_*`, `fx/`) | `12` | `16,013` | `0.16` | `ACTIVE_DIRECT` (`preload` + `.tscn`) |
| **JAMI FAOL (`KEEP`)** | **`148`** | **`392,299`** | **`15.26`** | **`100%` faol (`0` orphan / `0` unused)** |
