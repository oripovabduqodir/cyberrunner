# FINAL_GAMEPLAY_TEST_REPORT.md — 8.3.8-BOSQICH Yakuniy Gameplay Test va QA Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Renderer:** `Godot Engine v4.7.2.stable.mono`, `gl_compatibility` (`1280×720`, `canvas_items` / `expand`)  
**Bosqich:** `8.3.8 — Professional Final Gameplay Testing & Quality Assurance`  
**Holat:** Barcha avtomatik QA testlar (`13` guruh / `241` tekshiruv, `15/15` skript, `35/35` sahna) **0 ta skript xatosi** va **0 ta ObjectDB/resource sizishi** bilan o‘tdi. **Foydalanuvchining `F5` amaliy o‘yin tasdig‘i kutilmoqda.**

---

## 1. Kirish va Test Qamrovi
Ushbu hisobot `8.1–8.3.7` bosqichlaridan so‘ng barcha asosiy tizimlarning (`Player`, qurollar, 4 turdagi oddiy dushman AI, 3 ta daraja, `OMEGA-X` Boss, `GameFeelManager`, `MobileControls`, `AudioManager`, `SettingsManager`, `LevelProgressManager`, `SceneTransition`) yakuniy integratsiya, eksploitga chidamlilik, stress va xotira tozaligini tekshirish natijalarini jamlaydi.

- **Avtomatik test muhiti:** Windows desktop muhitida `Godot_v4.7.2-stable_mono_win64_console.exe --headless` (`DisplayServerDummy`) bilan bajarildi, foydalanuvchi konfiguratsiya fayllari izolyatsiya qilingan va zaxiradan tiklangan.
- **Muhim cheklov:** Headless rejim GPU shader/draw-call renderlash, haqiqiy kadr tezligi (GPU FPS), VRAM, issiqlik/batareya sarfi, hamda haqiqiy Android qurilma barmoq/ekran o‘lchamlarini o‘lchamaydi. Bular [MOBILE_OPTIMIZATION_READINESS.md](MOBILE_OPTIMIZATION_READINESS.md) da alohida qayd etilgan.

---

## 2. Oldingi Bosqichlarning Tasdiqlanish Holati (`8.1`–`8.3.8`)

| Bosqich | Nomi | Avtomatik Test | Foydalanuvchi (`F5` / Eshitish) Tasdig‘i | Izoh |
|---|---|---|---|---|
| `8.1` | Professional Graphics Integration | O‘tgan | **Tasdiqlangan** | `177` PNG (`602,346` bayt), `Nearest` filtrlash, `omega_x_cyber.gdshader` saqlangan |
| `8.2.1–8.2.3.1` | Audio Architecture, Soundtrack & Player/Weapon SFX | O‘tgan | **Tasdiqlangan** | Soundtrack `3` OGG + Player/Weapon WAV lar tasdiqlangan |
| `8.2.4` | Enemy & OMEGA-X Boss SFX | O‘tgan (`verify_enemy_boss_sfx_824.gd`) | **Alohida `F5` eshitish tasdig‘i olinmagan** | Jami `78` WAV va `3` OGG loyihada mavjud |
| `8.2.5–8.2.7` | Ambience, UI/Menu Audio, Final Audio Polish | — | **`DEFERRED` (Keyinga qoldirilgan)** | Foydalanuvchi qaroriga ko‘ra keyingi bosqichlarga qoldirilgan |
| `8.3.1` | Gameplay Audit & Analysis | O‘tgan | — | Audit hujjati va baseline yaratildi |
| `8.3.2` | Player Movement & Controls Polish | O‘tgan | **Tasdiqlangan** | Movement, Dash i-frames, Checkpoint ammo, Mobile Drag-to-Aim |
| `8.3.3` | Combat & Weapon Balance | O‘tgan | **Tasdiqlangan** | `PlasmaPistol (18/0.25s)`, `CyberBlade (45/0.45s)`, reload/Wall LOS |
| `8.3.4` | Enemy Intelligence & Difficulty Balance | O‘tgan | **Tasdiqlangan** | Yo‘nalishli FOV, off-screen `±280px`, hyper-armor, Checkpoint recovery |
| `8.3.5` | Level Design & Progression | O‘tgan (`EXIT:0`) | **Alohida `F5` tasdig‘i berilmagan** | One-Way ko‘priklar, SecurityDoor bulkhead, Keycard qadam platformasi |
| `8.3.6` | OMEGA-X Boss Fight Polish | O‘tgan | **Tasdiqlangan** | Arena Catwalk muvozanati, Frame-0 cleanup, Retry ammo anti-farming |
| `8.3.7` | Game Feel & Visual Feedback | O‘tgan (`EXIT:0`) | **`F5` tasdig‘i kutilmoqda** | `GameFeelManager`, hitstop, shake, ghosting, `[LOW-4]` 0 leak |
| **`8.3.8`** | **Final Gameplay Testing & QA** | **O‘tgan (`EXIT:0`)** | **Kutilmoqda (`F5` sinov kerak)** | Shu bosqich; yakuniy tasdiqdan keyin `8.4` boshlanadi |

---

## 3. 8.3.8 Auditida Qayta Yuzaga Chiqarilgan Xatolar (Tuzatishdan Oldin)

1. **`[BUG-838-1]` Boss Summoned Drone Score & Kill Farming on Retry ([`final_battle.gd`](scripts/levels/final_battle.gd)):**
   - **Qayta yuzaga chiqarish (`probe_audit_838.gd`):** Boss jangida chaqirilgan `AttackDrone` (`+150` ball, `+1` kill) yo‘q qilinib, Player ataylab halok bo‘lib `Retry Checkpoint` bosganda: `BOSS_DRONE_FARMING score0=0 after_kill=150 after_retry=150 kills=0->1`. Boss `1000 HP` / `Phase 1` ga qaytar, ammo oldingi urinishdagi dron ballari va killari `_score`/`_kills` da qolib ketardi (cheksiz `+300×N` farming xavfi).
2. **`[BUG-838-2]` Noto‘g‘ri Turdagi Config Faylida Skript Xatosi ([`settings_manager.gd`](scripts/autoload/settings_manager.gd), [`level_progress_manager.gd`](scripts/autoload/level_progress_manager.gd)):**
   - **Qayta yuzaga chiqarish:** `settings.cfg` da `[audio] master_volume=[1, 2]` bo‘lganda `float(...)` chaqiruvi `SCRIPT ERROR: Invalid call. Nonexistent 'float' constructor` berib, qolgan barcha `fps_limit`, `visual_effects`, `camera_shake_enabled`, `reduced_flash` va `mobile_*` parametrlarini yuklashni uzib qo‘yar edi.
3. **`[BUG-838-3]` `GameFeelManager` Sahna Almashgandan Keyin Ozod Bo‘lgan Ghost Instance Xatosi ([`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd)):**
   - **8.3.8 QA davomida aniqlangan:** Oldingi sahna o‘chganda (`_update_ghosts`, `clear_transient_effects`, `_acquire_ghost`), `sp is Sprite2D and is_instance_valid(sp)` tekshiruvi `is` operatorini birinchi chaqirib **`SCRIPT ERROR: Left operand of 'is' is a previously freed instance`** xatosini yuzaga chiqardi hamda `_active_ghosts.clear()` bajarilmay qolishiga olib keldi (`476`, `631`, `721`-qatorlar).
4. **`[GAP-838-4]` `game_completed` Saqlanmasligi va `SceneTransition` Fade Oynasi ([`level_progress_manager.gd`](scripts/autoload/level_progress_manager.gd), [`level_select.gd`](scripts/ui/level_select.gd), [`scene_transition.gd`](scripts/autoload/scene_transition.gd)):**
   - Kampaniya tugatilganda `progress.cfg` da `game_completed` saqlanmas (`LevelSelect` da `[COMPLETED]` belgisi ko‘rinmas), hamda `SceneTransition` `0.3s` fade-out davrida uchgan snaryad/hitstop sahna almashgandan keyin qayta tozalanmas edi.

---

## 4. Kiritilgan Minimal Tuzatishlar

| Fayl | O‘zgarish Mazmuni | Saqlangan Jihatlar |
|---|---|---|
| [`final_battle.gd`](scripts/levels/final_battle.gd) | `_boss_summon_score_gained` va `_boss_summon_kills_gained` kuzatuvi qo‘shildi; `_on_boss_trigger_entered()` da nolga tushiriladi, `_on_summoned_drone_died()` da orttiriladi, `_on_retry_checkpoint_pressed()` faqat chaqirilgan dron mukofotlarini ayirib tashlaydi; `_on_boss_defeated()` da `LevelProgressManager.mark_game_completed()` chaqiriladi. | Koridor dushmanlari ballari, Boss `1000 HP`/`5000` ball, `ArenaAmmo`/`Health` anti-farming saqlandi. |
| [`settings_manager.gd`](scripts/autoload/settings_manager.gd) | `_safe_float`, `_safe_int`, `_safe_bool` helperlari (`NaN`/`INF`/Array/Dict/String xavfsiz) orqali `load_settings()` barqarorlashtirildi. | Barcha default qiymatlar va `user://settings.cfg` kalitlari o‘zgarmadi. |
| [`level_progress_manager.gd`](scripts/autoload/level_progress_manager.gd) | `game_completed: bool`, `is_game_completed()`, `mark_game_completed()`, `progress.cfg` ga `game_completed` saqlash (eski fayllar bilan mos, default `false`), `_safe_int`/`_safe_bool` va `maxi(0, ...)` himoyalari qo‘shildi. | Eski `progress.cfg` va `unlocked_level` (`1..3`) logikasi buzilmadi. |
| [`level_select.gd`](scripts/ui/level_select.gd) | Agar `LevelProgressManager.is_game_completed()` rost bo‘lsa `sector_3_label` `"SECTOR // 03  [COMPLETED]"` ko‘rsatadi. | Tugma funksiyalari va UI tartibi o‘zgarmadi. |
| [`scene_transition.gd`](scripts/autoload/scene_transition.gd) | `_reset_transient_gameplay_state()` umumiy helperga ajratilib ham `out_tween` oldidan, ham `change_scene_to_file()` dan darhol keyin chaqiriladi. | Transition animatsiya tezligi va API saqlandi. |
| [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) | `is_instance_valid(...)` tekshiruvlari `is Sprite2D` / `is Node2D` dan oldinga qo‘yildi (`476`, `631`, `671`, `721`-qatorlar). | Hitstop, Camera Shake, pooling va VFX effektlar o‘zgarmadi. |

---

## 5. 13 Test Guruhi Natijalari (`verify_final_gameplay_838.gd`)

| # | Test Guruhi | Asosiy Tekshiruvlar | Natija |
|---|---|---|---|
| 1 | `CLEAN_STARTUP_AND_SETTINGS` | Toza `user://` defaults, corrupt `settings.cfg`/`progress.cfg` himoyasi, eski format mosligi, roundtrip & `SettingsMenu` UI sinxronizatsiyasi | **PASS** |
| 2 | `PLAYER_AND_COMBAT_INTEGRITY` | Barcha eksport qiymatlar, `0.16s` Dash i-frames, `0.75s` hurt i-frames, dry fire, swept fast projectile, `Fire+Slash` / `Reload+Dash` / `Death+Pause` | **PASS** |
| 3 | `LEVEL_01_NEON_CITY` | `14` dushman / `820 HP`, `3` Checkpoint, `2` Hazard, `9` Pickup, `8` One-Way ko‘prik, Level 2 ochilishi | **PASS** |
| 4 | `LEVEL_02_SECRET_LABORATORY` | `12` dushman / `880 HP`, `3` MovingPlatform, Hazardlar, SecurityDoor yopiq holat & bulkhead himoyasi, Retry da `_has_keycard` saqlanishi, Level 3 ochilishi | **PASS** |
| 5 | `LEVEL_03_FINAL_BATTLE` | `4` koridor dushmani / `300 HP`, One-Way catwalklar, `MovingPlatform1`, `PreBossHealth`/`Ammo`, `BossArenaTrigger` oldida Boss `DORMANT` qolishi | **PASS** |
| 6 | `OMEGA_X_COMPLETE_ENCOUNTER` | `1000 HP`, Phase `1 -> 2 -> 3` (`1.1s` transition invulnerability), Pause/Unpause laser va transition, Frame-0 dron & snaryad tozalash (`0`), yagona `5000` ball, `GAME COMPLETED`, `game_completed` saqlanishi | **PASS** |
| 7 | `CHECKPOINT_AND_RESOURCE_INTEGRITY` | **10× ketma-ket Boss Retry**: `1000 HP` / Phase 1, `ArenaAmmo1/2`+`ArenaHealth1` duplikatsiz (`1` tadan), ammo anti-farming (`<=60`), dron ball/kill roll-back (`boss_summon_score_farming=false`) | **PASS** |
| 8 | `GAME_FEEL_AND_VFX` | Havo zarbasida `0` hitstop, valid hitstop (`0.035s`/`0.040s`) tiklanishi (`1.0`), `camera_shake_enabled=false` da `0`, `<=10px` clamplangan shake, Dash ghost (`0/3/5`), Burst pool (`<=12`), `reduced_flash`, `30 FPS` tick chidamliligi | **PASS** |
| 9 | `MOBILE_INPUT_AND_HUD` | **5 landscape viewport × 5 `touch_scale` = 25 kombinatsiya** (`0` overlap, `0` OOB), `MobileInputManager` touch press/aim va transition tozalash | **PASS** |
| 10 | `SAVE_AND_PROGRESSION` | `1 -> 2 -> 3 -> GameCompleted`, diskka saqlash/qayta yuklash, `SECTOR // 03 [COMPLETED]`, max ball deduplication | **PASS** |
| 11 | `EXPLOIT_PROTECTION` | Infinite jump/dash, manfiy EN, full-mag reload spam, cooldown bypass, Blade single-hit dedup, Wall melee LOS, Pickup dup, FallZone, double exit himoyalari | **PASS** |
| 12 | `STRESS_AND_LIFECYCLE` | `20×` `SceneTransition` + `20×` Pause/Resume + `5×` level reload: `base=103 -> end=103` node, **`orphans=0`** | **PASS** |
| 13 | `AUDIO_AND_SHUTDOWN` | `78 WAV` / `3 OGG` (`loop=true`), music transition, 2D spatial/loop SFX, `shutdown_for_exit(true)` (`0` aktiv loop/SFX, `0` leak) | **PASS** |
| **Jami** | **13 / 13 Guruh** | **`241 / 241` assert muvaffaqiyatli (`0` fail, `0` error)** | **ALL PASS (`EXIT=0`)** |

---

## 6. Clean Startup va Settings/Config Chidamliligi
- Toza muhitda (`settings.cfg` va `progress.cfg` yo‘q) default qiymatlar (`0.85/0.75/0.85/0.85/0.75`, `fps_limit=60`, `visual_effects=HIGH(2)`, `camera_shake_enabled=true`, `reduced_flash=false`, `unlocked_level=1`, `game_completed=false`) muammosiz yuklanadi.
- Noto‘g‘ri turdagi (`Array`, `Dictionary`, `"NaN"`, chegara tashqarisidagi son) kalitlar endi `SettingsManager._safe_*` va `LevelProgressManager._safe_*` orqali fallback/clamp bilan xatosiz ishlaydi.
- Oldingi bosqich konfiguratsiya fayllari (`camera_shake_enabled`, `reduced_flash`, `game_completed` kalitlarisiz) mos ravishda default qiymatlar bilan yuklanadi.

---

## 7. Player, Qurollar va Jangovar Balans Tasdig‘i
Barcha belgilangan balans raqamlari o‘zgartirilmagan va testda tasdiqlangan:
- **Player (`player.gd`):** `move_speed = 300.0`, `jump_buffer_time = 0.18`, `coyote_time = 0.12`, `dash_speed = 700.0`, `dash_duration = 0.16`, `dash_cooldown = 0.55`, `dash_energy_cost = 25.0`, `knockback_lock_duration = 0.12`, `max_health = 100`, `invincibility_duration = 0.75`.
- **Qurollar:** `PlasmaPistol` (`18` dmg, `0.25 s`, `12/48`, dry fire xavfsiz, swept anti-tunneling `900 px/s` sinovi), `CyberBlade` (`45` dmg, `0.45 s`, single-hit dedup, Wall LOS `PhysicsRayQueryParameters2D` qatlam `1` to‘suvi).

---

## 8. Dushman AI va 3 Daraja Playthrough Holati
- **Neon City (`neon_city.tscn`):** `14` dushman (`820` jami HP), `3` Checkpoint, `2` Hazard (`ElectricTrap1`, `LaserTrap1`), `9` Pickup, `8` One-Way ko‘prik plitka zonasi.
- **Secret Laboratory (`secret_laboratory.tscn`):** `12` dushman (`880` jami HP), `3` MovingPlatform, `Hazards` (Laser/Toxic/Electric), Keycardsiz `SecurityDoor` yopiq qolishi (`BodyCollision` faol), Retry da `_has_keycard` saqlanib eshik ochilishi, keyingi daraja ochilishi.
- **Final Battle (`final_battle.tscn`):** `4` koridor dushmani (`300` jami HP), `One-Way` arena catwalklari (`(120,14)` va `(139,14)`), `MovingPlatform1`, `PreBossHealth` & `PreBossAmmo`, `BossArenaTrigger` oldida Boss `DORMANT`.

---

## 9. OMEGA-X Boss Fight To‘liq Sikl va Retry Anti-Farming
- `1000 HP`, `5000` ball mukofoti; Phase 1 -> Phase 2 (`<=65%`) -> Phase 3 (`<=30%`) faza o‘tishlari (`1.1 s` invulnerability oynasi), Pause/Unpause jarayonida `laser_area` va `Engine.time_scale = 1.0` xavfsizligi.
- O‘lim kadrida (`boss_death_started`) chaqirilgan dronlar va faol dushman snaryadlari `0` ga tushiriladi; `death` animatsiyasi tugagach yagona `5000` ball, `GameCompletedOverlay` va `game_completed=true` qayd etiladi.
- `10×` ketma-ket Boss Retry sinovida `boss_summon_score_farming=false` va `boss_retry_ammo_farming=false` (`<=60` ammo, pickup soni `1` tadan) to‘liq tasdiqlandi.

---

## 10. Game Feel, VFX va Settings
- `GameFeelManager` orqali hitstop (`<=0.065 s`), clamplangan camera shake (`<=10.0 px`, `camera_shake_enabled=false` da `0`), Dash afterimage (`LOW: 0`, `MEDIUM: <=3`, `HIGH: <=5`), burst pool (`<=12`), `reduced_flash` hamda `30 FPS` physics tick (`Engine.physics_ticks_per_second = 30`) da ham `Engine.time_scale = 1.0` tiklanishi tasdiqlandi.

---

## 11. Mobile Controls va Responsive HUD
- `CombatHUD/MobileControls` (`VirtualJoystick`, `Jump`, `Dash`, `Reload`, `Slash`, `Fire`, `Pause`) `960×540`, `1280×720`, `1600×720`, `1920×1080`, `2400×1080` o‘lchamlarida va `0.75`, `0.90`, `1.00`, `1.20`, `1.35` masshtablarida (`25` kombinatsiya) **0 ta tugma ustma-ust tushishi** va **0 ta ekrandan chiqish** bilan tasdiqlandi (`overlaps=0 oob=0`).
- `SceneTransition._reset_transient_gameplay_state()` sahna o‘zgarishida yopishib qolgan sensorli harakatlarni (`MobileInputManager.release_all_actions()`) tozalaydi. *Real Android qurilmadagi teginish ergonomikasi 8.4/9 da tekshiriladi.*

---

## 12. Exploit Protection Umumiy Jadvali

| # | Exploit Vektori | Himoya Mexanizmi | Holat |
|---|---|---|---|
| 1 | Infinite Jump | `_can_double_jump` bir marta havoda ishlaydi | **PASS** |
| 2 | Infinite Dash | `dash_cooldown_timer` + `25.0` EN sharti | **PASS** |
| 3 | Negative Energy | `EnergyComponent.spend()` yetmasa rad etadi (`>= 0`) | **PASS** |
| 4 | Negative / Dry Ammo | `0/0` da `try_fire()` `false` qaytaradi | **PASS** |
| 5 | Full-Mag / Spam Reload | To‘liq magazin yoki reload paytida `start_reload()` bloklanadi | **PASS** |
| 6 | Cooldown Bypass | `PlasmaPistol` (`0.25s`) & `CyberBlade` (`0.45s`) timer bloklaydi | **PASS** |
| 7 | Multi-Hit Melee Dup | `CyberBlade` bir zarbada bir nishonni faqat 1 marta uradi | **PASS** |
| 8 | Wall Melee Cheat | `PhysicsRayQueryParameters2D` qatlam `1` LOS tekshiruvi | **PASS** |
| 9 | Fast Projectile Tunneling | `Projectile` oldingi pozitsiyadan `next_pos` gacha raycast sweeping | **PASS** |
| 10 | Duplicate Pickup | `Pickup` yig‘ilgandan keyin qayta olinmaydi | **PASS** |
| 11 | Keycard / Door Bypass | `SecurityDoor` tepasi bulkhead bilan yopiq; Retry da Keycard saqlanadi | **PASS** |
| 12 | FallZone Escape | `FallZone` hududi zarar (`20`) beradi va checkpointga qaytaradi | **PASS** |
| 13 | Premature / Double Boss Start | `BossArenaTrigger` faqat bir marta va kirish chizig‘ida ishlaydi | **PASS** |
| 14 | Double Exit Unlock | `_level_completed` qayta chaqiruvlarni bloklaydi | **PASS** |
| 15 | Pause / Death Control Leak | `set_controls_enabled(false)` + Pause paytida qurollar/dash bloklanadi | **PASS** |
| 16 | Boss Summon / Retry Farming | Boss Retry chaqirilgan dron ball/killari va arena o‘q-dori limitini qaytaradi | **PASS** |

---

## 13. Stress, Memory va Lifecycle Natijalari
- Ketma-ket `20×` `SceneTransition`, `20×` Pause/Resume, `5×` `NeonCity` qayta yuklash va `10×` Boss Retry dan so‘ng:
  - Dastlabki node soni (`MainMenu`): `103`
  - Yakuniy node soni (`MainMenu`): `103`
  - Qolib ketgan yetim tugunlar (`OBJECT_ORPHAN_NODE_COUNT`): **`0`**
  - `35/35` `.tscn` sahnalarning har birini `--headless --quit` bilan yuklab yopishda `0` script/parse error va `0` ObjectDB/resource sizishi qayd etildi.

---

## 14. Audio va Shutdown Tizimi
- Resurslar saqlandi: **`78` ta WAV** (`2,440,902` bayt) va **`3` ta OGG** (`8,304,332` bayt, barcha `.ogg.import` `loop=true`).
- `5` ta autoload saqlandi (`SettingsManager`, `AudioManager`, `SceneTransition`, `LevelProgressManager`, `MobileInputManager`).
- `AudioManager.shutdown_for_exit(true)` chaqirilgandan keyin aktiv loop va SFX kanallari `0` ga tushadi; `8.2.5–8.2.7` **DEFERRED** holatda saqlangan.

---

## 15. Performance Baseline (Headless O‘lchovlar — `probe_baseline_838.gd`)

> [!NOTE]
> Quyidagi ko‘rsatkichlar `--headless` (`DisplayServerDummy`) muhitida o‘lchangan (`probe_baseline_838.gd`). Ular CPU/skript yuklanishi, tugunlar soni va statik xotira bazasini ko‘rsatadi; GPU draw-call va haqiqiy mobil FPS faqat haqiqiy qurilmada o‘lchanadi.

| Sahna | VFX Rejimi | Load Time (Cold / Warm ms) | Node Soni | Object Soni | Orphan | Static Memory (MB) | Active / Total Particles | Active Audio |
|---|---|---|---|---|---|---|---|---|
| `main_menu.tscn` | Low / Med / High | `63.99` / `16.73–16.96` | `102` | `1832–1836` | `0` | `64.16–64.17` | `0/1` .. `1/1` | `1` |
| `neon_city.tscn` | Low / Med / High | `412.56` / `54.62–54.92` | `410` | `2746–2752` | `0` | `81.47–81.50` | `0/8` .. `2/8` | `3–4` |
| `secret_laboratory.tscn` | Low / Med / High | `186.31` / `56.44–59.58` | `432` | `2787–2794` | `0` | `88.21–88.22` | `2/9` .. `3/9` | `3–4` |
| `final_battle.tscn` | Low / Med / High | `138.53` / `71.49–73.89` | `299` | `2664–2667` | `0` | `92.24–92.25` | `0/8` .. `1/8` | `2–4` |

- **Mono Assembly xabari haqida shaffof izoh:** Loyiha `Godot_v4.7.2-stable_mono` da ochilgan va `project.godot` da `[dotnet] project/assembly_name="cyberrunner"` borligi sababli `--verbose` rejimda C# assembly topilmaganligi haqida engine xabari (`.NET: Failed to load project assembly`) chiqishi mumkin — barcha loyiha kodi toza GDScript (`46` skript) bo‘lib, `0` GDScript parse/runtime xatosiga ega.

---

## 16. Balans Kuzatuvlari (Hozircha O‘zgartirilmagan — Hujjatga Qayd)
Talabga muvofiq balans raqamlari o‘zgartirilmadi; kelgusi bosqichlar uchun faqat kuzatuvlar:
1. `OMEGA-X` `Phase 3 Overload` paytida fon qizg‘ish/magenta effektlari fonida lazer ogohlantirish chizig‘i va yerdagi zarba snaryadlari kontrastini kichik mobil ekranlarda (`< 6"` telefon) qo‘shimcha tekshirish foydali.
2. `SettingsMenu` va `CombatHUD` yozuvlari kichik `960×540` yoki baland `20:9` Android ekranlarda real ko‘rish masofasida sinab ko‘rilishi tavsiya etiladi.

---

## 17. Litsenziya, Git va Repozitoriy Eslatmalari
- **Ochiq qolgan pre-release litsenziya talabi:** `8.2.3` dagi Snake (`F8 Studios`) Plasma Pistol hosila WAV larining ochiq GitHub repozitoriyda qayta tarqatish huquqi public release / `git push` dan oldin tekshirilishi shart ([ASSET_CREDITS.md](ASSET_CREDITS.md)).
- **Ishchi repozitoriydagi foydalanuvchi fayli:** `cyberrunner/` papkasida oldingi sessiyadan qolgan `sional Graphics and OMEGA-X Boss AIgit push origin main` (`8192` bayt) untracked diff fayli mavjud; o‘chirilmadi.
- **Git holati:** `8.3.8` doirasida `git commit`, `git push` va APK eksporti **bajarilmadi**.

---

## 18. 8.4 Mobile Optimization Tayyorgarligi
To‘liq tahlil [MOBILE_OPTIMIZATION_READINESS.md](MOBILE_OPTIMIZATION_READINESS.md) faylida jamlangan (`READY FOR 8.4 PENDING USER F5 CONFIRMATION`).

---

## 19. Yakuniy Regressiya Holati va Foydalanuvchi Uchun `F5` Qo‘llanmasi
- **Avtomatik testlar:** `15/15` skript (`EXIT=0`, `0` error) va `35/35` `.tscn` sahna (`EXIT=0`, `0` error, `0` leak). *Aniq oxirgi tekshiruv natijalari barcha hujjatlar yakunlangach qayta yugurtirilib tasdiqlanadi.*
- **Foydalanuvchi `F5` sinov ro‘yxati:**
  1. `F5` bosing -> **Main Menu -> Settings** (`Camera Shake` va `Reduced Flash` ni o‘zgartirib Apply -> qayta kirishda saqlanganini tekshiring).
  2. **Neon City (Level 1):** Run/Jump/DoubleJump/Dash (`Dash Ghosting`, hitstop, kamera silkinishi), `PlasmaPistol` & `CyberBlade`, Industrial tuzoqlar va `8.2.4` dushman ovozlarini eshiting.
  3. **Secret Lab (Level 2):** `SecurityDoor` kalitsiz o‘tib bo‘lmasligini, Keycard olib `Retry Checkpoint` da Keycard saqlanishini tekshiring (`8.3.5`).
  4. **Final Battle (Level 3):** `OMEGA-X` `3` fazasi, summoned dronni o‘ldirib ataylab halok bo‘lib `Retry` bosganda ball farming bo‘lmasligini (`_score` qaytarilishini), Boss o‘limida `GAME COMPLETED` chiqishini va `Level Select` da `SECTOR // 03 [COMPLETED]` ko‘rinishini tasdiqlang.
