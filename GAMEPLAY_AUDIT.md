# GAMEPLAY_AUDIT.md — CYBER RUNNER 8.3.1–8.3.7 Gameplay Audit & Polish Report

**Loyiha:** CYBER RUNNER — THE LAST RESISTANCE (`Godot 4.7.2`, `gl_compatibility`, `1280×720`)  
**Joriy Holat:** `8.3.1` (Audit) &rarr; `8.3.2` (`F5`) &rarr; `8.3.3` (`F5`) &rarr; `8.3.4` (`F5`) &rarr; `8.3.5` (Avtomatik verifikatsiya — alohida `F5` tasdig‘isiz) &rarr; `8.3.6` (`F5`) &rarr; **`8.3.7` (Game Feel & Visual Feedback — Avtomatik Verifikatsiya Yakunlandi; `F5` jonli sinov kutilmoqda)**  
**Cheklovlar:** Grafik/audio resurslar (`78` WAV / `3` OGG, `8.2.5–8.2.7 DEFERRED`), `project.godot` autoloadlar soni (`5`), Player harakati, `8.3.3` qurol statistikasi (`18`/`45`), `8.3.4` Enemy AI/HP/Damage, `8.3.5` daraja geometriyasi va Boss `1000 HP`/`5000` ball/`3` faza balansi o‘zgartirilmadi. Batafsil tahlillar: [LEVEL_DESIGN_REPORT.md](LEVEL_DESIGN_REPORT.md), [BOSS_FIGHT_REPORT.md](BOSS_FIGHT_REPORT.md), [GAME_FEEL_REPORT.md](GAME_FEEL_REPORT.md).

---

## 1. Loyihaning Umumiy Holati

- **Arxitektura:** 5 ta autoload (`SettingsManager`, `AudioManager`, `SceneTransition`, `LevelProgressManager`, `MobileInputManager`), modulli komponentlar (`HealthComponent`, `EnergyComponent`, `AimAssist`), 3 ta to‘liq daraja (`NeonCity`, `SecretLaboratory`, `FinalBattle`), 4 ta standart dushman turi va 3 fazali final boss (`OmegaXBoss`).
- **Audio Holati (foydalanuvchi qarori bilan):** 78 ta SFX `.wav` va 3 ta Soundtrack `.ogg` faol ishlamoqda (`8.2.1`–`8.2.4` avtomatik testlardan o‘tgan; `8.2.4` bo‘yicha alohida `F5` eshitish tasdig‘i hali olinmagan). **8.2.5 (Ambience)**, **8.2.6 (UI Audio)** va **8.2.7 (Final Audio Polish)** bosqichlari foydalanuvchi qaroriga ko‘ra **DEFERRED** deb belgilandi.
- **Asosiy Xulosa:** Barcha yadro tizimlari (harakat, jang, checkpoint, daraja yakuni, 3 fazali boss va G‘alaba) texnik jihatdan ishlaydi, biroq real o‘yin balansida **4 ta HIGH**, **3 ta MEDIUM** va **4 ta LOW/UX** darajadagi kamchiliklar aniqlandi.

---

## 2. Player Movement Audit (`player.gd`, `player.tscn`)

| Parametr | Joriy Qiymat (`player.gd`) | Tavsiya (8.3.2 Rejasi) | Izoh / Audit Dalili |
|---|---|---|---|
| **Collision Shape** | `30 × 52 px` (offset `y=+4`) | Saqlash (`30 × 52 px`) | Platforma va eshiklarga mos ixcham quti |
| **Yurish / Yugurish Tezligi** | `move_speed = 300.0 px/s` | `300.0 px/s` | Yugurish tempi tezkor (`0.15s` da cho‘qqiga chiqadi) |
| **Yerda Acceleration / Decel** | `2000.0 / 2400.0 px/s²` | `2200.0 / 2600.0 px/s²` | `22.5 px` tezlashish / `18.75 px` to‘xtash silliq va aniq |
| **Havoda Air Accel / Decel** | `1400.0 / 900.0 px/s²` | `1550.0 / 1100.0 px/s²` | Havoda nazorat yaxshi, lekin tormoz (`50 px`) biroz yumshoq |
| **Single Jump Height & Time** | `jump_velocity = -480.0 px/s` (~`92.2 px` nazariy; **`96.2 px`** real 60Hz, `0.714 s`) | Saqlash (`-480.0 px/s`) | 3 plitka (`96 px`) balandlikka chiqish chegarasida (`jump release` `×0.55` mavjud) |
| **Double Jump** | `double_jump_velocity = -440.0 px/s` (cho‘qqi ~`169.6 px` nazariy; **`173.2 px`** real 60Hz, ~`1.184 s`) | Saqlash yoki `-420.0 px/s` (`~162 px`) | Hozirgi `173.2 px` balandlik `SecretLaboratory` `96 px` eshigidan oshib sakrashga imkon bermoqda |
| **Gravity / Fall Multiplier** | `1250.0 px/s²` × `1.35` = `1687.5 px/s²` | Saqlash (`1.35×`) | Tushish og‘irligi yaxshi (`max_fall_speed = 950.0 px/s`) |
| **Coyote Time & Jump Buffer** | `0.12 s` / **`0.18 s`** (8.3.1 da `0.12 s`) | **BAJARILDI (`8.3.2`)** | `_dash_buffered_jump` va `0.18 s` bufer sababli Dash bosh/o‘rta/oxirida bosilgan Jump 1-kadrda amalga oshadi (`dash_jump_lost=false`) |
| **Dash Speed / Duration / Cooldown** | `700.0 px/s`, `0.16 s`, `0.55 s` (`151.7 px` 60Hz) | **BAJARILDI (`8.3.2`)** | **`0.16 s` jangovar Dash i-frames** (`_dash_invincibility_timer`) qo‘shildi; FallZone va tuzoqlar `bypass_dash_invincibility=true` orqali himoyani chetlab o‘tadi |
| **Dash Energy Cost / Regen** | `25.0 EN`, regen `18.0/s` (`0.55s` kechikishdan so‘ng) | Saqlangan | `8.3.2` da asosiy harakat/energiya muvozanati saqlab qolindi |
| **Knockback & Hit Lock** | `Vector2(260, -220)`, **`0.12 s`** lock (avval `0.18 s`) | **BAJARILDI (`8.3.2`)** | `0.12 s` dan keyin gorizontal nazorat darhol qaytadi; death paytida boshqaruv to‘liq bloklanadi |
| **Invulnerability Frames** | `0.75 s` (`HealthComponent`) | Saqlangan (`0.75 s`) | Dash `0.16 s` i-frames asosiy `0.75 s` zarar himoyasini qisqartirmaydi (`is_invincible()`) |
| **Death / Respawn** | `death` (`0.60 s`) -> Game Over / Fall `-20 HP` | **BAJARILDI (`8.3.2`)** | Checkpoint Retry `recover_checkpoint_ammo()` (`12/24` va Boss `12/48`) + anti-farming himoyasiga ega |

---

## 3. Plasma Pistol va Cyber Blade Combat Audit

### A. Qurol Statistikasi va DPS Taqqoslash (8.3.1 Eski &rarr; 8.3.3 Yangi)

| Parametr | Plasma Pistol (8.3.1 Eski) | Plasma Pistol (**8.3.3 Yangi**) | Cyber Blade (8.3.1 Eski) | Cyber Blade (**8.3.3 Yangi**) |
|---|---|---|---|---|
| **Damage** | `20` | **`18`** | `35` | **`45`** |
| **Cooldown / Fire Rate** | `0.25 s` (`4.0/s`) | `0.25 s` (`4.0/s`) | `0.50 s` (`2.0/s`) | **`0.45 s`** (`2.22/s`) |
| **Magazin / Zaxira** | `12 / 48` (jami `60`) | `12 / 48` (`8.3.2` Retry: `12/24`, Boss `12/48`) | Cheksiz (`0` EN) | Cheksiz (`0` EN) |
| **Reload Vaqti** | `1.20 s` (tween buzilgan) | `1.20 s` (**animatsiya & timer sinxron**) | Yo‘q | Yo‘q |
| **Masofa / Hitbox / Xavfsizlik** | Tezlik `720 px/s`, lifetime `2.2 s` | `720 px/s`, `2.2 s` (**swept anti-tunneling + dedup**) | `64 × 56 px`, `+6 px` | `64 × 56 px`, **`±6 px` simmetriya + Wall LOS** |
| **Burst DPS** | `80.0 DPS` | **`72.0 DPS`** | `70.0 DPS` | **`100.0 DPS`** |
| **Sustained DPS** | `60.76 DPS` (`240 / 3.95 s`) | **`54.68 DPS`** (`216 / 3.95 s`) | `70.0 DPS` | **`100.0 DPS`** |

> **Qayta hisoblash izohi (`Sustained DPS`):** Plasma Pistol `12`-o‘qni `t = 2.75 s` da uzgach (`216` jami zarar), `1.20 s` reload (`0.25 s` cooldowndan katta) ketadi va `13`-o‘q `t = 3.95 s` da chiqadi (`216 / 3.95 = 54.68 DPS`). Bir vaqtning o‘zida `FIRE + SLASH` bosilganda minimal **action arbitration** (`CyberBlade` ustuvor, faol `0.20 s` slash oynasida o‘q uzilmaydi) qo‘llandi (`172 DPS` double-stacking bloklandi).

### B. Dushmanlar Bo‘yicha Time To Kill (TTK) va O‘q/Zarba Soni (`8.3.3`)

| Dushman | HP | Pistol O‘qlar Soni (`18` dmg) | Pistol Nazariy TTK | Pistol Amaliy TTK* | Cyber Blade Zarba (`45` dmg) | Blade Nazariy TTK (`0.45 s`) | Blade Amaliy TTK* |
|---|---|---|---|---|---|---|---|
| **Attack Drone** | `40` | `3` o‘q (`2 -> 3`) | `0.50 s` | `~0.85–1.10 s` | **`1` zarba** (`2 -> 1`) | **`0.00 s`** (instant!) | **`~0.15–0.50 s`** |
| **Patrol Robot** | `60` | `4` o‘q (`3 -> 4`) | `0.75 s` | `~1.10–1.35 s` | `2` zarba | `0.45 s` | `~0.50–0.70 s` |
| **Security Turret** | `80` | `5` o‘q (`4 -> 5`) | `1.00 s` | `~1.35–1.65 s` | **`2` zarba** (`3 -> 2`) | **`0.45 s`** | **`~0.50–0.75 s`** |
| **Elite Robot** | `120` | `7` o‘q (`6 -> 7`) | `1.50 s` | `~1.85–2.35 s` | **`3` zarba** (`4 -> 3`) | **`0.90 s`** | **`~1.05–1.55 s`** |
| **OMEGA-X Boss** | `1000` | `56` o‘q (`4` reload) | `17.55 + 2.20 = 19.75 s` | `~28.0–45.0 s` | **`23` zarba** (`29 -> 23`) | `9.90 + 2.20 = 12.10 s` | `~22.0–38.0 s` (kontakt xavfi) |

*\*Amaliy TTK: snaryad parvoz vaqti (`~250–300 px` da `0.35–0.42 s`), nishon tuzatish, dushman `HURT`/harakati hamda Boss `2 × 1.10 s` invulnerable faza o‘tishlari bilan baholangan.*

- **Ammo Economy (`18` dmg) va Boss Checkpoint Eslatmasi:**
  - `NeonCity` (`132` o‘q = `2,376` max dmg vs `820 HP`): minimal `55` o‘q (`70%` aniqlikda `~79` o‘q) — zaxira yetarli.
  - `SecretLaboratory` (`132` o‘q vs `820 HP`): minimal `52` o‘q (`70%` aniqlikda `~75` o‘q) — zaxira yetarli.
  - `FinalBattle` (boshidan `132` o‘q vs `300` koridor + `1000` Boss + dronlar): minimal `75+` o‘q (`132` yetarli). Biroq **Boss Checkpoint Retry (`12 / 48 = 60` o‘q = `1,080` max dmg)** da agar avval `ArenaAmmo1/2` yig‘ib olingan bo‘lsa, faqat Pistol bilan `56/60` (`93.3%` aniqlik) + dronlar (`62–68` o‘q) talab etiladi — `CyberBlade (45 dmg)` bilan kombinatsiyalash esa o‘yinchiga keng aniqlik zaxirasini beradi. **8.3.5/8.3.6 tavsiyasi:** Boss reset bo‘lganda arena `AmmoPack` larini qayta tiklash ko‘rib chiqilsin (`8.3.3` da daraja pickup joylari o‘zgartirilmadi).

---

## 4. Enemy AI & Combat Statistics Audit (`patrol_robot`, `elite_robot`, `attack_drone`, `security_turret`)

| Dushman | HP | Damage | Patrul / Chase Tezligi | Detection / Attack Range | Attack Cooldown / Warn | Score | Max DPS | 8.3.4 Holati (`EnemyBase` & AI) |
|---|---|---|---|---|---|---|---|---|
| **Patrol Robot** | `60` | `15` | `75 / 130 px/s` | `300 / 52 px` | `1.35 s` / `0.15 s` windup | `100` | `11.1` | **8.3.4 YAKUNLANDI:** `120°` FOV, `60 px` orqa sezish, `1.8 s` xotira / `1.4 s` `SEARCH -> RETURN`, `ATTACK_WINDUP (0.15s) -> ATTACK (0.22s) -> RECOVERY (0.18s)` |
| **Elite Robot** | `120` | `25` | `90 / 160 px/s` | `360 / 62 px` | `1.40 s` / `0.38 s` warn | `300` | `17.9` | **8.3.4 YAKUNLANDI:** `140°` FOV, `80 px` orqa sezish, `2.6 s` xotira / `2.0 s` `SEARCH -> RETURN`, `0.38 s` warn hyper-armor + `0.75 s` stun-lock himoyasi + dash dodge, `0.24 s` recovery |
| **Attack Drone** | `40` | `10` | `85 px/s` (havo) | `400 / 330 px` | `2.00 s` / `0.55 s` (`proj 320 px/s`) | `150` | `5.0` | **8.3.4 YAKUNLANDI:** 360° + `Camera2D` / `±280 px` vertikal off-screen himoyasi, `180..260 px` optimal masofa (retreat/approach/bob), `1.4 s` xotira / `RETURN`, LOS bekorli ogohlantirish |
| **Security Turret** | `80` | `20` | Statsionar (`0`) | `440 / 440 px` | `2.10 s` / `0.60 s` (`proj 370 px/s`) | `200` | `9.5` | **8.3.4 YAKUNLANDI:** 360° + `Camera2D` / `±280 px` vertikal off-screen himoyasi, `0.60 s` warn yakunida real-vaqt LOS tekshiruvi (`SecurityDoor`/devor orqali soxta o‘q uzmaydi) + `0.18 s` recovery |

- **AI Xatti-harakati Audit Natijalari (Eski -> 8.3.4 Yangi Holat):**
  - **Eski holat (`8.3.1`):** Barcha dushmanlar `_can_see_player()` orqali burchaksiz **360°** aniqlardi (`rear=true`), uzoq vertikal masofada ekrandan tashqaridan lock/otish boshlashi mumkin edi (`offscreen=true`), LOS yo‘qolishi bilan xotirasiz patrulga qaytardi, hamda Checkpoint Retry da tirik dushmanlar yarim HP va quvgan joyida qolardi (`cp_recover=false`).
  - **Yangi holat (`8.3.4`):**
    - [`enemy_base.gd`](scripts/enemies/enemy_base.gd): Kengaytirilgan `State` (`IDLE=0, PATROL=1, CHASE=2, ATTACK=3, HURT=4, DEAD=5, ALERT=6, SEARCH=7, RETURN=8, ATTACK_WINDUP=9, RECOVERY=10`), cheklangan chastotali (`detection_interval = 0.08 s`) + hujum oldidan real-vaqt `_has_clear_los_now()` tekshiruvi, orqadan zarar olganda devor cheatisiz hujumchi tomonga burilish (`_on_damaged()`), va `_ai_serial` orqali async timer bekor qilish joriy etildi.
    - [`patrol_robot.gd`](scripts/enemies/patrol_robot.gd) va [`elite_robot.gd`](scripts/enemies/elite_robot.gd): Yo‘nalishli old ko‘rish konusi + yaqin orqa sezish (`120°/60px` va `140°/80px`), `FloorCheckRay`/`WallCheckRay` xavfsizligi + `_turn_cooldown`, va xotira muddati tugagach `SEARCH -> RETURN -> PATROL` zanjiri ishlaydi (`rear=false`, `wall=false`).
    - [`attack_drone.gd`](scripts/enemies/attack_drone.gd) va [`security_turret.gd`](scripts/enemies/security_turret.gd): `Camera2D` ko‘rinadigan maydon + `±280 px` vertikal chegarasi (engaging bo‘lganda hysteresis bilan) off-screen adolatsiz otishni bloklaydi (`offscreen=false`); ogohlantirish vaqtida yopilgan `SecurityDoor`/devor nishonni toza bekor qiladi.
    - **Checkpoint Enemy State Recovery** ([`neon_city.gd`](scripts/levels/neon_city.gd), [`secret_laboratory.gd`](scripts/levels/secret_laboratory.gd), [`final_battle.gd`](scripts/levels/final_battle.gd)): Faqat Retry Checkpoint da tirik dushmanlar to‘liq HP, asl `_spawn_origin` va `_facing_dir` ga qaytadi (`cp_recover=true`); o‘lgan dushmanlar `DEAD` holatida qoladi va qo‘shimcha score farming bermaydi (`farm=false`); `FallZone` va oddiy Checkpoint faollashuvi dushmanlarni tiklamaydi; `OmegaXBoss` va chaqirilgan dronlar ajratilgan holda qoladi.
  - **Dalil:** `verify_enemy_ai_834.gd` (`EXIT:0`) va yangilangan `verify_gameplay_audit_831.gd` (`rear=false wall=false offscreen=false cp_recover=true farm=false`, `EXIT:0`). *Izoh: barcha original dushman HP/Damage/Score qiymatlari (`60/15`, `120/25`, `40/10`, `80/20`) saqlandi.*

---

## 5. Darajalar va Difficulty Curve Taqqoslash (8.3.5 Yangilangan Holat)

| Ko‘rsatkich | Level 01 — Neon City | Level 02 — Secret Lab | Level 03 — Final Battle |
|---|---|---|---|
| **Uzunligi** | `9,216 px` (`288` tiles) | `10,880 px` (`340` tiles) | `4,960 px` (`155` tiles; Koridor `3,488 px` + Arena `1,404 px`) |
| **Dushmanlar Tarkibi** | `14` (`7` Patrol, `4` Drone, `3` Turret) | **`12`** (`4` Patrol, `3` Elite, `3` Drone, `2` Turret) | `4` koridor (`1` Patrol, `1` Turret, `1` Elite, `1` Drone) + `OMEGA-X` (`+ <=2` Drone) |
| **Jami Dushman HP** | **`820 HP`** (`58.6 HP`/dushman) | **`880 HP`** (`73.3 HP`/dushman — `PatrolRobot4 @ 9440` bilan oshirildi) | `300 HP` (koridor) + **`1000 HP`** Boss = **`1300+ HP`** |
| **Enemy Density (/1000 px)** | `1.52 / 1000 px` | **`1.10 / 1000 px`** | `1.13 / 1000 px` (koridor) + Boss Arena |
| **Tuzoq va Platformalar** | **`2` ta Industrial hazard** (`ElectricTrap1 @ 6008`, `LaserTrap1 @ 6632`) + `8` One-Way ko‘prik | `9` ta hazard (`4` Laser, `2` Toxic, `3` Electric) + `3` xavfsiz `MovingPlatform` + `Keycard`/`SecurityDoor` + One-Way catwalklar | `1` Laser + `1` MovingPlatform + `2` One-Way koridor catwalk (`ArenaCatwalk1/2` `8.3.6` uchun saqlandi) |
| **Checkpointlar** | `3` (`3200`, `5568`, `8064`) | `3` (`3360`, `5664`, `8000`) | `1` (`3328`, Pre-Boss) |
| **Pickuplar (HP / Ammo / EN)** | `4` HP (`+100`), `3` Ammo (`+72`), `2` EN (`+60`) — jami `9` | `3` HP (`+75`), `3` Ammo (`+72`), `1` EN (`+30`) — jami `7` | `2` HP (`+50`), `3` Ammo (`+72`), `1` EN (`+30`) — jami `6` |
| **Platforming / Combat Qiyinligi** | Easy–Medium | Medium–Hard (`HIGH-2` eshik/platforma va Keycard softlock tuzatildi) | Koridor O‘rta / Arena Hard (Boss) |

- **Ammo Economy (18 dmg/shot, enemy bo‘yicha yaxlitlangan):** `Neon City` `132` o‘q (`55` @ 100%, `79` @ 70% = `+53` zaxira); `Secret Lab` `132` o‘q (`56` @ 100%, `80` @ 70% = `+52` zaxira); `Final Battle` koridori `84` o‘q (`19` @ 100%, `28` @ 70%). Boss Retry da `ArenaAmmo1/2` qayta tiklanishi **`8.3.6`** uchun qoldirildi.

---

## 6. OMEGA-X Boss Fight Audit (`omega_x.gd`, `omega_x.tscn`, `final_battle.tscn`)

| Faza | HP Chegarasi | Harakat Tezligi / Stop | Hujumlar va Zarari | Telegraph / Recovery | Qochish & Safe-Spot Holati |
|---|---|---|---|---|---|
| **Phase 01 — Defense** | `1000..701` (`>70%`) | `95.0 px/s` (`stop 130px`) | Plasma `1×18 dmg` (`360px/s`), Melee Cleave `20 dmg`, Ground Slam `22 dmg` + `2` shockwave (`22 dmg`, `330px/s`), Contact `15 dmg` | `0.32–0.40 s` warn; `1.15 s` action delay | Yaxshi telemetriya; sakrash/dash bilan qochiladi. **Ammo `ArenaCatwalk1/2` (`y=448`) da turish Slamni chetlab o‘tadi** |
| **Phase 02 — Attack** | `700..301` (`<=70%`) | `118.75 px/s` (`stop 120px`) | 3× Plasma (`400px/s`, `18 dmg`), **Laser Beam** (`22 dmg`, `712px` @ `y=514..538`), **Summon Drone** (`<=2`, `40 HP`), Slam (`22 dmg`), Cleave (`20 dmg`) | `1.1s` invuln transition; Laser `0.65s` warn / `0.90s` beam; `0.95 s` delay | **MUAMMO:** `ArenaCatwalk1/2` (`y=448`) Lazer (`y=514..538`) va Slamdan **100% yuqorida** (`catwalk_safe=true`) |
| **Phase 03 — Overload** | `300..1` (`<=30%`) | `137.75 px/s` (`stop 105px`) | Overload Slam (`22 dmg` + `boss_overload_attack`), Laser (`22 dmg`, `1.05s`), Cleave (`24 dmg`), 3× Plasma (`460px/s`), Drone Summon (`<=2`) | `1.1s` invuln transition; Laser `0.52s` warn; `0.75 s` delay | Agar player polda o‘ynasa intensiv va adolatli; ammo Catwalk exploit va Boss death anim (`1.6s`) vaqtida tirik qoladigan `SummonedDrone` muammosi bor |

---

## 7. Aniqlangan Muammolar Ro‘yxati (Ustuvorlik Darajalari Bilan)

### CRITICAL
*(Hozirgi skriptlarda o‘yinni umuman o‘tib bo‘lmaydigan to‘liq blocker topilmadi; ammo `HIGH-1` Final Battle’da Pistol o‘q-dorisiz qayta urinishga majbur qiladigan og‘ir holatga olib kelishi mumkin.)*

### HIGH

1. **[HIGH-1 — HAL QILINDI (8.3.2)] Checkpoint Retry da Plasma Pistol O‘q-dorisi Tiklanmaydi (`0` Ammo Xavfi)**
   - **Eski holat:** `respawn_at(pos, true)` o‘q-dorini tiklamagani uchun `FinalBattle` va oddiy darajalarda `0 / 0` o‘q bilan qolib ketish xavfi bor edi (`retry_0ammo=true`).
   - **Yangi yechim (`8.3.2`):** [`plasma_pistol.gd` — `recover_checkpoint_ammo`, `_cancel_active_weapon_timers`](scripts/weapons/plasma_pistol.gd), [`player.gd` — `respawn_at`](scripts/player/player.gd), [`neon_city.gd`](scripts/levels/neon_city.gd), [`secret_laboratory.gd`](scripts/levels/secret_laboratory.gd), [`final_battle.gd`](scripts/levels/final_battle.gd):
     - Checkpoint Retry endi minimal floor kafolatini beradi (oddiy darajalarda **`12 / 24`**, Boss arena `FinalBattle` da **`12 / 48`**), boshlang‘ich `48` zaxirani saqlaydi, yuqori zaxiradan (`2/90 -> 12/80`) bepul o‘q qo‘shmaydi va qayta-qayta o‘lib ammo **farming** qilishni bloklaydi.
     - O‘lim/respawn paytida tugallanmagan `reload_timer` / `cooldown_timer` / tween toza bekor qilinadi (`_cancel_active_weapon_timers()`).
   - **Test dalili:** `verify_gameplay_audit_831.gd` (`retry_0ammo=false`) va `verify_player_movement_832.gd` (`EXIT:0`). *Izoh: jonli F5 o‘yin sinovi hali kutilmoqda.*

2. **[HIGH-2 — HAL QILINDI (8.3.5)] Secret Laboratory’da SecurityDoor Bypass va MovingPlatform1 To‘qnashuvi**
   - **Yechim (`8.3.5`):** [`secret_laboratory.gd`](scripts/levels/secret_laboratory.gd), [`secret_laboratory.tscn`](scenes/levels/secret_laboratory.tscn), [`lab_tileset.tres`](resources/lab_tileset.tres):
     - `SecurityDoor` (`6144, 576`) tepasiga `_fill_security_bulkhead(191, 193, -4, 14)` (`x=6112..6208, y=-128..480`) yopiq bulkhead devori qo‘shilib Single/Double Jump va Dash bypassi to‘liq yopildi (`door_bypassed=false`); `Checkpoint2 (5664)` dan Keycard (`5180, 330`) ga qaytish uchun One-Way step catwalk `(167..171 @ y=480)` qo‘shildi.
     - `Catwalk 126..131` `y=13 (416..430, One-Way)` ga ko‘tarilib `MovingPlatform1` (`(3940, 520)`, `move_offset=(376,0)`) bilan `76 px` bo‘shliq yaratildi (`mp1_catwalk_overlap=false`), `MovingPlatform3` esa `y=530` ga tushirildi.
   - **Test dalili:** `verify_gameplay_audit_831.gd` (`mp1_catwalk_overlap=false`, `door_bypassed=false`) va `verify_level_design_835.gd`. *`F5` jonli sinovi kutilmoqda.*

3. **[HIGH-3 — HAL QILINDI (8.3.2)] Mobile HUD Overlap (`touch_scale = 1.35`) va Auto-Aim O‘chirilganda Nishon Yo‘qligi**
   - **Eski holat:** `touch_scale = 1.35` da `RightArea` pastki markaziy `BossPanel` ustiga chiqar (`mob_overlap_135=true`), `VirtualJoystick` pastki chetdan chiqib ketar, `auto_aim=false` rejimida tepaga otish imkoni yo‘q edi hamda PC Mobile Preview da hover guard `FIRE`/`SLASH` ni bloklar edi.
   - **Yangi yechim (`8.3.2`):** [`combat_hud.gd`](scripts/ui/combat_hud.gd), [`mobile_controls.tscn`](scenes/ui/mobile/mobile_controls.tscn), [`mobile_controls.gd`](scripts/ui/mobile/mobile_controls.gd), [`virtual_joystick.gd`](scripts/ui/mobile/virtual_joystick.gd), [`mobile_action_button.gd`](scripts/ui/mobile/mobile_action_button.gd), [`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd), [`player.gd`](scripts/player/player.gd):
     - Desktop HUD asl holatida saqlandi (`Bottom-Center BossPanel`); Mobile aktiv bo‘lganda `BossPanel` yuqori markazga (`Top-Center`, `grow_vertical=END`) ko‘chirildi, `BannerLabel` esa `144..192` ga tushirildi.
     - `VirtualJoystick` pastki-chap `pivot_offset` + `get_global_transform()` matematikasi, `RightArea` ixcham joylashuvi (`>= 14 px` tugma oralig‘i) va **FIRE Drag-to-Aim** (`10 px` deadzone, 360° qo‘lda nishon olish) qo‘shildi.
     - `MobileInputManager.is_action_pressed()` orqali PC Mobile Preview da `FIRE`/`SLASH` tugmalari to‘liq ishlaydi va Joystick tegilganda tasodifiy LMB o‘q uzilmaydi.
   - **Test dalili:** `verify_gameplay_audit_831.gd` (`mob_overlap_135=false`) va `verify_player_movement_832.gd` (`5 scale × 5 landscape viewport` matritsa + multi-touch drag-to-aim `EXIT:0`). *Izoh: real Android qurilmasida barmoq ergonomikasi va F5 jonli sinov hali o‘tkazilmagan.*

4. **[HIGH-4 — HAL QILINDI (8.3.6)] OMEGA-X Boss Arenasida Catwalk Safe-Spot Exploit va Death Anim Vaqtidagi Aktiv Dron/Snaryadlar**
   - **Eski holat:** `ArenaCatwalk1/2` (`y=448`) da turgan Player Bossning na `LaserArea` (`y=514..538`), na `Ground Slam` (`dy <= 96`) nishoniga tushar (`catwalk_safe=true`), shuningdek Boss HP `0` ga tushganda (`_on_died`), `1.6 s` `death` animatsiyasi davomida faol `SummonedDrone` va snaryadlar Player’ga zarar yetkazar edi (`drones_during_death=1`).
   - **Yechim (`8.3.6`):** [`final_battle.gd`](scripts/levels/final_battle.gd), [`omega_x.gd`](scripts/enemies/boss/omega_x.gd), [`attack_drone.gd`](scripts/enemies/attack_drone.gd):
     - `ArenaCatwalk1/2` (`117..124`, `136..143`, `y=14`) `Sources 3–4` orqali `one_way = true` qilindi; Boss baland turgan o‘yinchiga qarshi `effective_stop = 205.0` adaptiv masofani saqlaydi (ostida tiqilib qolsa orqaga siljiydi), yelka Plasma (`floor_y - 144.0 = 432 px`) `y=448` dan yuqoriga uchadi va `LaserArea` (`scale = Vector2.ONE`) ogohlantirish boshida burchakni qulflab halol nishon oladi (`catwalk_safe=false`).
     - HP `0` bo‘lgan kadrning o‘zida `_on_died()` `_action_serial += 1`, `_clear_temp_effects()` (`recycle_immediately()`), lazer ovoz halqasini to‘xtatish hamda `boss_death_started` signalini yuborishni bajaradi; [`final_battle.gd`](scripts/levels/final_battle.gd) esa `_clear_summoned_drones()` (`disarm_for_encounter_cleanup()`, `0` farming score) va `_clear_enemy_projectiles()` orqali barcha faol tahdidlarni darhol o‘chiradi (`drones_during_death=0`, `boss_projectiles_during_death=0`).
   - **Test dalili:** `verify_gameplay_audit_831.gd` (`catwalk_safe=false`, `drones_during_death=0`, `boss_projectiles_during_death=0`) va `verify_boss_fight_836.gd` (`EXIT:0`).

### MEDIUM

5. **[MEDIUM-1 — HAL QILINDI (8.3.3)] `PlasmaPistol._play_sfx()` Reload Tilt Animatsiyasini Bekor Qilar va Quruq Bosishda Muzzle Flash Yoqar Edi**
   - **Yechim (`8.3.3`):** [`plasma_pistol.gd`](scripts/weapons/plasma_pistol.gd) da `_play_sfx()` faqat audio ijroga ajratildi, recoil va `muzzle_fx` animatsiyasi `_play_shoot_fx()` ga (`_fx_serial` + Pause-safe `create_timer(..., false)`) ko‘chirildi. [`player.gd`](scripts/player/player.gd) da `reload_started`/`reload_finished` signallari hamda **`Death > Hurt > Dash > Melee > Shoot > Reload > Locomotion`** ustuvorlik zanjiri joriy etildi (Idle/Run reload animatsiyasini bekor qilmaydi; o‘limda eski reload bekor qilinadi).
   - **Test dalili:** `verify_gameplay_audit_831.gd` (`reload_anim_overwritten=false`) va `verify_combat_balance_833.gd` (`EXIT:0`).

6. **[MEDIUM-2 — HAL QILINDI (8.3.5 & 8.3.6)] Ko‘prik va Catwalk Plitkalarida `one_way` Tizimi (`Tileset`)**
   - **Yechim (`8.3.5–8.3.6`):** [`neon_city_tileset.tres`](resources/neon_city_tileset.tres) (`Sources 8–9`), [`lab_tileset.tres`](resources/lab_tileset.tres) (`0:3/0..2:3/0`) va [`tower_tileset.tres`](resources/tower_tileset.tres) (`Sources 3–4`, [`final_battle.gd`](scripts/levels/final_battle.gd)) orqali ko‘prik, koridor catwalklar (`8.3.5`) hamda Boss `ArenaCatwalk1/2` (`8.3.6`) `one_way = true` qilindi (`one_way=true`).

7. **[MEDIUM-3 — TO‘LIQ HAL QILINDI (8.3.3–8.3.6)]**
   - **8.3.3 da bajarildi:** `PlasmaPistol` (`20 -> 18 dmg`), `CyberBlade` (`35 -> 45 dmg`, Wall LOS), `FIRE+SLASH` arbitraji.
   - **8.3.4 da bajarildi:** Yo‘nalishli FOV, off-screen `±280 px` himoyasi, `SEARCH -> RETURN`, Checkpoint enemy recovery.
   - **8.3.5 da bajarildi:** `NeonCity` Industrial hazardlari (`ElectricTrap1`, `LaserTrap1`), `SecretLab` `880 HP` (`PatrolRobot4`), Checkpoint/Enemy masofa xavfsizligi.
   - **8.3.6 da bajarildi:** [`final_battle.gd`](scripts/levels/final_battle.gd) (`_record_arena_pickup_defs`, `_restore_arena_pickups`, `_pre_boss_ammo_total`) va [`plasma_pistol.gd`](scripts/weapons/plasma_pistol.gd) (`apply_boss_retry_ammo`) orqali Boss Retry paytida `ArenaAmmo1/2` va `ArenaHealth1` duplikatsiz tiklanadi hamda `+48` o‘q farmingi bloklandi (`arena_ammo_recovery=true`, `arena_ammo_duplicate=false`, `boss_retry_ammo_farming=false`).

### LOW & OPTIONAL

8. **[LOW-1 — HAL QILINDI (8.3.2)] Dash-Jump Buffer Yo‘qolishi va Dash I-frames Yo‘qligi** — `jump_buffer_time = 0.18 s` + `_dash_buffered_jump` hamda `0.16 s` jangovar Dash i-frames qo‘shildi (`dash_jump_lost=false`); FallZone va tuzoqlarni Dash orqali chetlab o‘tish bloklandi.
9. **[LOW-2 — HAL QILINDI (8.3.2)] Mobil O‘ng Tugmalar Orasidagi Masofa (`6 px` &rarr; `>= 14 px`)** — `RightArea` tugmalari kamida `14 px` oraliq bilan joylashtirildi; *haqiqiy Android qurilmadagi barmoq sinovi keyingi qurilma testida tasdiqlanadi*.
10. **[LOW-3 — HAL QILINDI (8.3.7)] Game Feel (Hitstop, Camera Shake, Dash Ghosting, Visual Feedback)** — [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) (`/root/SceneTransition/GameFeelManager`, autoloadsiz) orqali barcha zarba/o‘lim hitstop (`<= 0.065 s`, non-stacking), markazlashgan camera shake (`<= 10.0 px`), Dash afterimage pooling (`0/3/5`), harakat/dushman/Boss zarracha feedback hamda [`settings_manager.gd`](scripts/autoload/settings_manager.gd) (`camera_shake_enabled`, `reduced_flash`) qo‘shildi (`hitstop_safe=true`, `camera_shake_active=true`, `dash_ghost_pooled=true`).
11. **[LOW-4 — HAL QILINDI (8.3.7)] `AudioServer` Shutdown Ogohlantirishlari (`0` Leak)** — [`audio_manager.gd`](scripts/autoload/audio_manager.gd) (`shutdown_for_exit()`, `_notification(WM_CLOSE_REQUEST/PREDELETE)`, `_exit_tree()`, unconditional stream release va 120 ms audio-oqim yakunlash) va [`main_menu.gd`](scripts/ui/main_menu.gd) orqali barcha sahnalar va ilova chiqishida `0` ObjectDB/resource sizishi ta’minlandi (`audio_shutdown_leaks=0`).

---

## 8. Tavsiya Etiladigan Keyingi Bosqichlar Rejasi (8.3.2–8.3.8)

- **8.3.2 — Player Movement & Controls Polish (**YAKUNLANDI & `F5` tasdiqlandi**):** `jump_buffer_time` (`0.12 -> 0.18 s`) + Dash Jump buffering, `0.16 s` jangovar Dash i-frames (FallZone/tuzoqlar istisnosiz), `0.12 s` Knockback lock, Checkpoint minimal o‘q tiklash (`12/24`, Boss `12/48`, non-farming), Mobile `Top-Center` BossPanel va `FIRE` Drag-to-Aim 360° nishon tizimi.
- **8.3.3 — Combat & Weapon Balance (**YAKUNLANDI & `F5` tasdiqlandi**):** `PlasmaPistol` (`20 -> 18` dmg, `72` burst / `54.68` sustained DPS), `CyberBlade` (`35 -> 45` dmg, `0.50 -> 0.45 s` = `100` DPS, wall LOS & simmetrik hitbox), reload animatsiya & state priority tuzatish, `FIRE+SLASH` arbitraji, swept projectile anti-tunneling + Checkpoint/SceneTransition tozalash.
- **8.3.4 — Enemy Intelligence & Difficulty Balance (**YAKUNLANDI & `F5` tasdiqlandi**):** `EnemyBase` kengaytirilgan `State` mashinasi (`ALERT`/`SEARCH`/`RETURN`/`ATTACK_WINDUP`/`RECOVERY`), Patrol (`120°/60px`) & Elite (`140°/80px`) yo‘nalishli FOV + hyper-armor/stun-lock himoyasi, `AttackDrone` (`180..260px` optimal masofa) & `SecurityTurret` off-screen (`Camera2D`/`±280px`) + LOS warn bekor qilish himoyasi, hamda Checkpoint Retry da tirik dushmanlarni tiklash (`DEAD` lar qaytmaydi); barcha original dushman HP/Damage/Score saqlangan.
- **8.3.5 — Level Design & Progression (**YAKUNLANDI — Avtomatik Verifikatsiya (alohida `F5` tasdig‘i berilmagan)**):** Ko‘prik va koridor catwalklar `one_way = true` qilindi (`ArenaCatwalk1/2` `8.3.6` uchun saqlangandi); `SecretLaboratory` `SecurityDoor` ustki bulkhead + Checkpoint2 qaytish qadam platformasi (`door_bypassed=false`) + `MovingPlatform1/3` (`mp1_catwalk_overlap=false`) tuzatildi; `NeonCity` Industrial (`ElectricTrap1`, `LaserTrap1`), `SecretLab` `PatrolRobot4` (`880 HP`) va `FinalBattle` koridor yorug‘lik yo‘naltiruvi bajarildi; [LEVEL_DESIGN_REPORT.md](LEVEL_DESIGN_REPORT.md).
- **8.3.6 — Boss Fight Polish (**YAKUNLANDI & `F5` tasdiqlandi**):** `ArenaCatwalk1/2` `one_way = true`, adaptiv yelka Plasma (`floor_y - 144.0`) + nishonga qulflanuvchi halol `LaserArea` (`catwalk_safe=false`), HP `0` da `boss_death_started` orqali Frame-0 dron/snaryad/lazer tozalash (`drones_during_death=0`, `boss_projectiles_during_death=0`), Boss Retry da `ArenaAmmo1/2` + `ArenaHealth1` duplikatsiz tiklash hamda ammo anti-farming (`arena_ammo_recovery=true`, `boss_retry_ammo_farming=false`), Pause taymer muzlatish; [BOSS_FIGHT_REPORT.md](BOSS_FIGHT_REPORT.md).
- **8.3.7 — Game Feel & Visual Feedback (**YAKUNLANDI — Avtomatik Verifikatsiya (`F5` tasdig‘i kutilmoqda)**):** `GameFeelManager` orqali `CyberBlade`/`PlayerHurt`/`EnemyDeath`/`BossSlam`/`BossDeath` hitstop (`<= 0.065 s`), markazlashgan camera shake (`<= 10.0 px`), Dash afterimage pooling (`0/3/5`), harakat/snaryad/dushman/Boss zarracha feedback, `camera_shake_enabled` & `reduced_flash` sozlamalari va `[LOW-4]` `AudioManager` shutdown `0` leak tozalash amalga oshirildi; [GAME_FEEL_REPORT.md](GAME_FEEL_REPORT.md).
- **8.3.8 — Final Gameplay Testing & QA (**YAKUNLANDI — Avtomatik Verifikatsiya (`241/241` assert, `15/15` skript, `35/35` sahna, `0` leak); `F5` tasdig‘i kutilmoqda**):** Boss Retry summoned dron ball/kill farmingi (`_boss_summon_score_gained` / `_boss_summon_kills_gained`), noto‘g‘ri turdagi config xatosi (`_safe_float`/`_safe_int`/`_safe_bool`), `game_completed` saqlanishi (`SECTOR // 03 [COMPLETED]`), `SceneTransition` post-change tozalash hamda `GameFeelManager` freed-ghost `is_instance_valid()` tartib xatosi tuzatildi; [FINAL_GAMEPLAY_TEST_REPORT.md](FINAL_GAMEPLAY_TEST_REPORT.md) va [MOBILE_OPTIMIZATION_READINESS.md](MOBILE_OPTIMIZATION_READINESS.md).

### 8.3.8 Qo‘shimcha Audit Natijalari (Tuzatilgan `BUG-838-1..4`)
- `boss_summon_score_farming=false`: [`final_battle.gd`](scripts/levels/final_battle.gd) da Boss Retry paytida chaqirilgan dronlar bergan ball va kill hisobi chegiriladi (`score` va `kills` farmingi bloklandi).
- `corrupt_cfg_safe=true`: [`settings_manager.gd`](scripts/autoload/settings_manager.gd) va [`level_progress_manager.gd`](scripts/autoload/level_progress_manager.gd) tur-xavfsiz o‘qish va `game_completed` saqlash bilan himoyalandi.
- `gamefeel_freed_ghost_crash=false`: [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) (`476`, `631`, `671`, `721`) da `is_instance_valid()` tekshiruvlari `is` operatoridan oldinga olindi.
