# LEVEL_DESIGN_REPORT.md — CYBER RUNNER Stage 8.3.5 Level Design & Progression Report

**Loyiha:** CYBER RUNNER — THE LAST RESISTANCE (`Godot 4.7.2`, `gl_compatibility`, `1280×720`)  
**Bosqich:** **8.3.5 — Professional Level Design & Progression** *(8.3.6 da Boss Arena bo‘limi yangilandi)*  
**Saqlangan chegaralar:** Grafik & audio resurslar (`78` WAV / `3` OGG), `8.3.2` Player harakati, `8.3.3` Qurollar (`18`/`45`), `8.3.4` Enemy AI/HP/Damage va `8.3.7` AudioServer shutdown tozalash o‘zgartirilmadi (*Boss Arena `ArenaCatwalk1/2`, Death cleanup va `ArenaAmmo1/2` Retry [BOSS_FIGHT_REPORT.md](BOSS_FIGHT_REPORT.md) / `8.3.6` da yakunlandi*).

---

## 1. Player Platforming Capability Baseline (60 Hz Headless Physics)

| Harakat Kombinatsiyasi | Maksimal Balandlik (`dy`) | Maksimal Gorizontal Masofa (`dx`) | Tavsiya Etiladigan Majburiy Sakrash (70–90%) |
|---|---|---|---|
| **Single Jump** (`-480 px/s`) | `96.2 px` | `230.0 px` | `65–75 px` vertikal / `160–185 px` gorizontal |
| **Double Jump** (`-480 / -440`) | `173.2 px` | `395.0 px` | `120–145 px` vertikal / `280–340 px` gorizontal |
| **Single Jump + Air Dash** | `90.9 px` | `323.9 px` | `230–280 px` gorizontal |
| **Double Jump + Air Dash** | `174.0 px` | `493.9 px` | Faqat ixtiyoriy yoki yuqori mahorat / MovingPlatform zaxirasi |

- **Neon City / SecretLab / FinalBattle sakrash tahlili:** Barcha majburiy asosiy sakrashlar (`32..128 px` gorizontal oraliqlar va `64..128 px` ko‘tarilishlar) Single Jump (`<=56%`) yoki Double Jump (`<=74%`) chegarasida joylashgan; `480–512 px` kenglikdagi chuqurlik/zaharli hovuzlar esa harakatlanuvchi platformalar (`MovingPlatform1/2/3`) yoki bir nechta oraliq catwalklar orqali o‘tiladi.

---

## 2. Darajalar Bo‘yicha Konsepsiya, Zonalar va O‘zgarishlar

### A. LEVEL 01 — Neon City (`9,216 px`, `288` tile) — *Easy–Medium*
1. **Zonalar:** Introduction (`0..1248`), City Streets (`1248..3392`), Rooftops (`3392..5792`), Industrial Zone (`5792..8256`), Security Gate Exit (`8256..9216`).
2. **One-Way Ko‘priklar (`neon_city_tileset.tres`):** `Sources 8–9` (`_fill_bridge` -> `30..35`, `52..57`, `91..95`, `124..129`, `147..152`, `193..199`, `221..226`, `265..270`) `one_way = true` qilindi. Endi `AmmoPack1 (1040, 416)`, `HealthPack1 (2980, 416)`, `EnergyCell2 (6300, 416)` va `Bridge 124..129` (`96 px` ustida bosh urilmasdan) pastdan to‘g‘ridan-to‘g‘ri sakrab chiqiladi; solid ko‘chalar va tomlar (`Sources 0..7, 10..14`) to‘liq qattiq qoldi.
3. **Industrial Zone Yangi Hazardlari (`neon_city.tscn`):**
   - `Hazards/ElectricTrap1` at `Vector2(6008, 576)` (`Floor 184..198`): `Crate (190,17)` (`x=6080`) tufayli `PatrolRobot5 (6160)` dan ajratilgan; `0.60 s` sariq ogohlantirish va `2.0 s` tanaffus oynasi bilan zarar olmasdan o‘tiladi.
   - `Hazards/LaserTrap1` at `Vector2(6632, 320)` (`beam_length = 192`, floor `204..217` @ `y=512`, `start_delay = 0.8 s`): `Barrier (210,15)` (`x=6720`) tufayli `PatrolRobot6 (6760)` dan himoyalangan, `AttackDrone4 (7160)` ko‘rish diapazonidan tashqarida (`>530 px`); `props_container` da `x=6624..6640, y=0..320` vizual ustun bilan biriktirildi. Ikkala hazard ham `8.3.2` Dash i-frames bypass qoidasini saqlaydi.

### B. LEVEL 02 — Secret Laboratory (`10,880 px`, `340` tile) — *Medium–Hard*
1. **Zonalar:** Entrance (`0..1472`), Research Sector (`1472..3488`), Toxic Chambers & Keycard (`3488..5856`), Security Sector (`5856..8192`), Central Reactor (`8192..10016`), Exit Gate (`10080..10880`).
2. **HIGH-2 SecurityDoor Bypass Yechimi (`secret_laboratory.gd`):**
   - `SecurityDoor` (`Vector2(6144, 576)`, `y=480..576`) tepasiga `_fill_security_bulkhead(191, 193, -4, 14)` (`x=6112..6208, y=-128..480`, solid `1:1/4:1` lab plitkalari) o‘rnatildi, `warning_beacon` esa `(6084, 436)` ga moslandi.
   - Single Jump, Double Jump, Dash, Jump+Dash, Double Jump+Dash va muqobil yo‘llar to‘liq yopildi (`door_bypassed=false`); yopiq eshik plazma o‘qi, dushman LOS va `CyberBlade` zarbalarini bloklaydi.
   - **Softlock Yechimi (Checkpoint2 -> Keycard):** Keycard (`5180, 330`, `y=384`) ni olmasdan `Checkpoint2 (5664, 576)` ga o‘tib qolgan o‘yinchi orqaga qayta olishi uchun `_fill_catwalk(167, 171, 15)` (`x=5344..5504, y=480`, One-Way qadam platformasi) qo‘shildi (`576 -> 480 -> 384`, har bosqich `96 px <= Double Jump`), hamda Retry Checkpoint da `_has_keycard` holati `security_door.unlock()` bilan saqlanadi.
3. **HIGH-2 MovingPlatform1 & MovingPlatform3 Tuzatishlari:**
   - `Catwalk 126..131` (`Toxic1` usti, `x=4032..4224`) `y=16 (512)` dan **`y=13 (416..430, One-Way)`** ga ko‘tarildi va `MovingPlatform1` (`(3940, 520)`) trayektoriyasi `move_offset = Vector2(376, 0)` (`x=3876..4380, y=506..534`) ga kengaytirildi — butun siklda `0` to‘qnashuv (`mp1_catwalk_overlap=false`), ostida `Toxic1`, ustida `76 px` toza bo‘shliq!
   - `MovingPlatform2` (`4960, 520 -> 380`): `0` overlap, `Keycard Catwalk 158..165` (`x=5056, y=384`) ga ravon bog‘lanadi.
   - `MovingPlatform3` (`8760, 530`, `move_offset = (220, 0)`, `y=516..544`): `510 -> 530` ga tushirilishi natijasida `Catwalk 278..286 (y=448..462)` bilan `54 px` (`>=52 px` Player bo‘yi) va pastdagi `Floor 274 (y=576)` bilan `32 px` toza masofa hosil bo‘ldi.
4. **Dushman Joylashuvi va Murakkablik O‘sishi:**
   - `PatrolRobot2` (`3100 -> 3030, 530`): `Checkpoint1 (3360)` dan `330 px` uzoqlashtirildi (`300 px` aniqlash zonasidan tashqarida xavfsiz respawn).
   - `EliteRobot1` (`6480 -> 6710, 530`): `Laser3 (6580)` o‘tib olingandan keyingi jang hududiga surildi.
   - **`PatrolRobot4` (`9440, 530`) qo‘shildi:** `Central Reactor` boshida (`Laser4 9680` va `EliteRobot3 9820` dan alohida); SecretLab `12` dushman, jami **`880 HP`** (`1.10 / 1000 px`), `NeonCity` (`820 HP`) dan yuqori balans.

### C. LEVEL 03 — Final Battle Approach (`4,960 px`, `155` tile) — *Hard*
- **Koridor (`0..3488 px`, `8.3.5`):** `Corridor Catwalk 42..48` (`1344..1568`) va `84..92` (`2688..2976`) `tower_tileset.tres` ning `Sources 3–4` (`one_way = true`) orqali pastdan sakraladigan qilindi. `PreBossCheckpoint (3328)` va `PreBossHealth/Ammo/Energy` (`3220/3270/3390`) `BossArenaTrigger (3720, chap cheti 3672)` dan yetarlicha xavfsiz (`344 px`), `(3450, 490)` va `(3510, 460)` chiroqlari arena kirishini ko‘rsatadi. `MovingPlatform1 (1740, 500, +180)` tekshirildi: `0` overlap.
- **Boss Arena (`3720..4960 px`, `8.3.6` yangilanishi):** [`final_battle.gd`](scripts/levels/final_battle.gd) da `ArenaCatwalk1/2` (`117..124` va `136..143`) ham `Sources 3–4` (`one_way = true`) ga o‘tkazildi, Boss esa `floor_y - 144.0` yelka Plasma va nishonga qulflanuvchi halol Lazer orqali catwalkdagi o‘yinchiga bosim o‘tkazadi ([BOSS_FIGHT_REPORT.md](BOSS_FIGHT_REPORT.md)).

---

## 3. One-Way Platforma Fizikasi (`RayCast2D` & `Projectile`)
Godot `4.7.2` headless fizika tekshiruvi shuni ko‘rsatdiki: `physics_layer_0/polygon_0/one_way = true` plitkalar `CharacterBody2D` (Player) ga pastdan tepaga (`vy < 0`) erkin o‘tish va tepadan qo‘nish (`vy >= 0`) imkonini beradi; shu bilan birga `RayCast2D` (`EnemyBase.los_ray`, `FloorCheckRay`) hamda `PhysicsRayQueryParameters2D.intersect_ray` (`Projectile` va `CyberBlade`) plitka qatlamini har ikki vertikal yo‘nalishda ham to‘siq sifatida aniqlaydi (shuning uchun dushmanlar platformadan yiqilmaydi va o‘qlar yopiq/qavatlararo panjaradan tasodifiy o‘tib ketmaydi).

---

## 4. Qayta Hisoblangan Ammo Economy (`PlasmaPistol = 18 dmg`, `CyberBlade = 45 dmg`)

| Daraja | Boshlang‘ich + Pickup | Dushmanlar / Jami HP | Minimal O‘q (100% aniqlik, enemy yaxlitlangan) | 85% / 70% Aniqlik | Qoldiq Zaxira (70% da) |
|---|---|---|---|---|---|
| **Neon City** | `60 + 72 = 132` (`3` AmmoPack) | `14` (`7P, 4D, 3T`) / `820` | `7×4 + 4×3 + 3×5 = 55` o‘q | `65` / `79` o‘q | **`+53` o‘q** (`CyberBlade` siz ham yetarli) |
| **Secret Lab** | `60 + 72 = 132` (`3` AmmoPack) | `12` (`4P, 3E, 3D, 2T`) / `880` | `4×4 + 3×7 + 3×3 + 2×5 = 56` o‘q | `66` / `80` o‘q | **`+52` o‘q** (`CyberBlade` bilan `<35` o‘q) |
| **Final Battle (Koridor)** | `60 + 24 = 84` (`PreBossAmmo`) | `4` (`1P, 1T, 1E, 1D`) / `300` | `4 + 5 + 7 + 3 = 19` o‘q | `23` / `28` o‘q | `56–65` o‘q Arena boshiga + `48` ArenaAmmo = `104–113` |
| **Final Battle (Boss)** | `+48` (`ArenaAmmo1/2`), Retry `max(snapshot, 60)` | `1000 HP` + `<=2` Drone | `56` (`Boss`) + `3×2 = 6` (`Drone`) | `66..73` / `80..89` | Boss Retry da `ArenaAmmo1/2` & `ArenaHealth1` tiklanadi (**`8.3.6`**, farming yo‘q) |

---

## 5. Tekshiruv va Keyingi Bosqichga Qoldirilgan Masalalar
- **Yangi avtomatik suite:** `verify_level_design_835.gd` (`EXIT:0`), `verify_boss_fight_836.gd` (`EXIT:0`) hamda yangilangan `verify_gameplay_audit_831.gd` (`EXIT:0`: `door_bypassed=false`, `mp1_catwalk_overlap=false`, `one_way=true`, `catwalk_safe=false`, `drones_during_death=0`, `arena_ammo_recovery=true`, `boss_retry_ammo_farming=false`).
- **Qo‘lda F5 tekshiruvlari:** Haqiqiy foydalanuvchi bilan uchala darajada sakrash hissi, `SecurityDoor` qulfi/Keycard qaytishi, `MovingPlatform1/2/3`, `NeonCity` hazard ritmi va OMEGA-X Boss jangining (`8.3.5–8.3.6`) jonli `F5` tekshiruvi kutilmoqda. *(Haqiqiy Android qurilma sinovi hali o‘tkazilmagan.)*
- **8.3.6 bajarildi:** `ArenaCatwalk1/2` One-Way & yelka Plasma/nishonga qulflanuvchi Lazer bosimi, HP `0` da dron/snaryad tozalash (`drones_during_death=0`, `boss_projectiles_during_death=0`) va Boss Retry da `ArenaAmmo1/2`/`ArenaHealth1` tiklanishi + anti-farming ([BOSS_FIGHT_REPORT.md](BOSS_FIGHT_REPORT.md)).
- **8.3.7 uchun qoldirildi:** Hitstop / mikro camera shake va `AudioManager._exit_tree()` orqali `--quit` vaqtidagi `AudioServer` / `ObjectDB` ogohlantirishlarini tozalash.
