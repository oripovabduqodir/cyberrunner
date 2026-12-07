# GAME_FEEL_REPORT.md — CYBER RUNNER 8.3.7 Game Feel & Visual Feedback Report

**Loyiha:** CYBER RUNNER — THE LAST RESISTANCE (`Godot 4.7.2`, `gl_compatibility`, `1280×720`)  
**Bosqich:** `8.3.7 — Professional Game Feel & Visual Feedback` (**Avtomatik Verifikatsiya Yakunlandi; `F5` jonli sinov kutilmoqda**)  
**Saqlangan chegaralar:** `5` ta autoload (`project.godot`), barcha original piksel-art spritlar va animatsiyalar, OMEGA-X `omega_x_cyber.gdshader`, `78` WAV / `3` OGG audio (`8.2.5–8.2.7 DEFERRED`), Player harakat/fizika parametrlari (`300 px/s`, `-480/-440`, `0.18 s` jump buffer, `0.16 s` Dash i-frames, `0.12 s` knockback), `8.3.3` qurol balansi (`PlasmaPistol 18 dmg / 0.25 s`, `CyberBlade 45 dmg / 0.45 s`), `8.3.4` Enemy AI/HP/Damage, `8.3.5` daraja geometriyasi va `8.3.6` Boss jang balansi (`1000 HP / 5000` ball / `3` faza / Retry anti-farming) o‘zgartirilmadi.

---

## 1. Markazlashtirilgan Arxitektura (`GameFeelManager`)

- **Skript:** [`scripts/vfx/game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) (`class_name GameFeelManager`).
- **Autoloadsiz Boshqaruv:** `project.godot` dagi `5` ta autoload (`SettingsManager`, `AudioManager`, `SceneTransition`, `LevelProgressManager`, `MobileInputManager`) saqlangan. `GameFeelManager` [`SceneTransition`](scripts/autoload/scene_transition.gd) tuguni ostida bitta yengil node (`/root/SceneTransition/GameFeelManager`) sifatida yaratiladi (`process_mode = PROCESS_MODE_ALWAYS`).
- **Siklik Bog‘lanishsiz API:** Barcha gameplay va UI skriptlari uni `const GameFeel = preload("res://scripts/vfx/game_feel_manager.gd")` orqali chaqiradi; ichki statik konstruktorlar siklik `class_name` bog‘lanishiga kirmaydi.
- **Pooling va Tozalash:** Vaqtinchalik Dash afterimage (`Sprite2D`, `MAX_DASH_GHOSTS = 12`) va zarba zarracha portlashlari (`CPUParticles2D`, `MAX_BURST_POOL = 12`) joriy sahnadagi `GameFeelEffects` guruh tuguni ichida qayta ishlanadi (`clear_transient()` Retry va o‘limda, `reset_all()` `SceneTransition` va sahna chiqishida).

---

## 2. Hitstop Tizimi (`Time.get_ticks_usec()` + Tick Chegarasi)

| Hodisa | Davomiylik | `Engine.time_scale` | Cheklov va Xavfsizlik |
|---|---|---|---|
| **Cyber Blade Zarbasi** | `0.035 s` (`~35 ms`) | `0.08` (`intensity 0.92`) | Bir swingda ko‘pi bilan 1 marta (`_hitstop_triggered_this_swing`); havo zarbasi, devor LOS to‘sig‘i, daxlsiz yoki o‘lik nishonda `0 s`; multi-targetda qo‘shilib ketmaydi |
| **Player Zarar Olishi (`_on_damaged`)** | `0.025 s` | `0.10` (`intensity 0.90`) | `0.12 s` knockback lock, `0.75 s` hurt i-frames va `0.18 s` jump buffer mexanikasi buzilmaydi |
| **Standart Dushman O‘limi (`EnemyBase`)** | `0.030 s` | `0.08` (`intensity 0.92`) | `PatrolRobot`, `EliteRobot`, `AttackDrone`, `SecurityTurret` o‘limida |
| **OMEGA-X Ground Slam Zarbasi** | `0.040 s` | `0.08` (`intensity 0.92`) | Telegraf (`0.38 s`) dan keyingi haqiqiy zarba kadrida |
| **OMEGA-X Yakuniy O‘limi** | `0.060 s` | `0.05` (`intensity 0.95`) | `MAX_HITSTOP_DURATION = 0.065 s` qat’iy shipi ostida |
| **Plasma Pistol Otishi** | `0.000 s` | `1.0` | Tez o‘q uzish ritmi va DPS saqlandi |

- **Kafolatlangan Tiklanish:** `GameFeelManager._process()` (`_hitstop_ticks >= 1` himoyasi + `Time.get_ticks_usec()`) kadrlar orasida `Engine.time_scale = 1.0` ni atomar tiklaydi. Shu bois fizik kadrlar yirtilmaydi hamda Pause (`NOTIFICATION_PAUSED`), Player Death, Checkpoint Retry, `SceneTransition` va `_exit_tree()` da `Engine.time_scale` hech qachon `1.0` dan kichik qolib ketmaydi.

---

## 3. Markazlashtirilgan Camera Shake

Barcha kamera silkinishlari `GameFeelManager` orqali yagona yumshatilgan kvadratik pasayish (`t * t`) va `limit_length(1.0)` evklid radius cheklovi (`MAX_SHAKE_AMPLITUDE = 10.0 px`, kadr kechikishiga chidamli `step_dt <= 0.035 s`) bilan boshqariladi:

- **Plasma Pistol otish:** `1.4 px / 0.07 s` (o‘qsiz quruq bosishda otish silkinishi va muzzle flash yo‘q — faqat `1.5 px` siljish)
- **Cyber Blade zarba:** `2.8 px / 0.10 s` (faqat `did_hit == true` da)
- **Player zarar:** `3.6 px / 0.13 s`
- **Dushman o‘limi:** `2.5 px / 0.10 s`
- **OMEGA-X Melee / Laser / Phase / Slam / Death:** `2.6 px (0.16 s)` / `2.2 px (0.20 s)` / `5.0 px (0.25 s)` / `6.0 px (0.18 s)` / `9.0 px (0.35 s)`
- **Sozlama va Tozalash:** `SettingsManager.camera_shake_enabled = false`, Pause yoki Retry darhol `camera.offset = Vector2.ZERO` qiladi.

---

## 4. Harakat, Qurol, Dushman, Boss va HUD Vizual Feedback

- **Dash Afterimage Ghosting ([`player.gd`](scripts/player/player.gd)):** Sifatga qarab `LOW = 0`, `MEDIUM = 3`, `HIGH = 5` ta neon ko‘k soya kadr (`#00F0FF`) chiqaradi (`0.14–0.18 s` da silliq so‘nadi) va `MAX_DASH_GHOSTS = 12` pulida qayta ishlanadi.
- **Sakrash, Qadam va Yerga Qo‘nish:** `Jump` / `DoubleJump` zarralari (`GameFeel.trigger_jump_feedback`), faqat real harakatdagi qadam changi (`moved_speed_x >= 35.0`, devorga tiralganda spam qilmaydi), tushish tezligiga qarab kuchayuvchi qo‘nish changi hamda `respawn_at()` da soxta qo‘nishni to‘suvchi `_suppress_next_land_vfx`.
- **Snaryadlar ([`projectile.gd`](scripts/weapons/projectile.gd)):** Sifat bo‘yicha iz zarrachalari (`LOW` o‘chiq, `MEDIUM 6`, `HIGH 10`), vaqt tugaganda (`_impact(false)`) `0` portlash VFX, to‘qnashuvda esa `plasma_player` / `plasma_enemy` / `boss_plasma` uchqun portlashi.
- **Dushmanlar va Boss:** Har bir dushman turiga mos uchqun va o‘lim portlashlari (`EliteRobot` hyper-armor vaqtida alohida `&"elite_armor"` uchquni); `OMEGA-X` da `core_aura`/`phase_sparks`/`slam_particles`/`death_burst` zarrachalari sifatga moslashadi va `reduced_flash` yoqilganda shader `hit_flash <= 0.42` bilan yumshatiladi.
- **HUD ([`combat_hud.gd`](scripts/ui/combat_hud.gd)):** `_boss_hp_tween` va `_ammo_pulse_tween` `reduced_flash` qo‘llab-quvvatlashi hamda `_exit_tree()` da to‘liq tween tozalash qo‘shildi.

---

## 5. Sozlamalar (`CameraShake` & `ReducedFlash`) va `[LOW-4]` AudioManager Shutdown

- **Sozlamalar ([`settings_manager.gd`](scripts/autoload/settings_manager.gd), [`settings_menu.tscn`](scenes/ui/settings_menu.tscn), [`settings_menu.gd`](scripts/ui/settings_menu.gd)):** `[graphics]` bo‘limiga `camera_shake_enabled` (`true`) va `reduced_flash` (`false`) qo‘shildi hamda `SettingsMenu` dagi `CameraShakeCheck` / `ReducedFlashCheck` tugmalari orqali `user://settings.cfg` ga saqlanadi.
- **`[LOW-4]` To‘liq Bartaraf Etildi ([`audio_manager.gd`](scripts/autoload/audio_manager.gd), [`main_menu.gd`](scripts/ui/main_menu.gd)):** `shutdown_for_exit()`, `_notification(WM_CLOSE_REQUEST/PREDELETE)`, `_exit_tree()`, barcha pleyerlardan oqimlarni uzish (`_release_all_player_streams_unconditionally()`), `_ambience_fade_tweens` ni bekor qilish, `_shutdown_done` ijro himoyasi hamda faqat chiqishdan `< 120 ms` oldin audio chalingan holatda qisqa audio-oqim yakunlash (`OS.delay_msec`) orqali barcha sahnalar va `MainMenu -> Exit` yopilishida `0` ta `ObjectDB`/`resource` sizishi ta’minlandi.

---

## 6. Verifikatsiya Holati (`8.3.7`)

- **Yaratilgan / yangilangan testlar:** `verify_game_feel_837.gd`, `verify_gameplay_audit_831.gd` (`Section 5: AUDIT_5_GAME_FEEL_837`).
- **Muhim Eslatma:** Avtomatik boshsiz (`--headless`) simulyatsiya va barcha sahnalar tekshiruvi `Godot 4.7.2` konsolida o‘tkazildi (`8.3.6`, `8.3.8`, `8.4.2`, `8.4.4` foydalanuvchi tomonidan tasdiqlangan; `8.3.5` va `8.4.3` bo‘yicha alohida `F5` tasdig‘i berilmagan; real Android qurilma testi alohida qurilma bosqichiga qoldirilgan).

---

## 7. `8.4.5` Particle & VFX Optimizatsiya Yangilanishi
- [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) endi bo‘sh holatda (`hitstop`, `shake`, `ghost` va faol `burst` yo‘q paytda) `set_process(false)` / `set_physics_process(false)` rejimiga o‘tadi, `_active_burst_count` bilan bo‘sh pool siklini aylanmaydi va kamera ko‘rish doirasidan tashqaridagi (`margin = 220 px`) optional burstlarni chetlaydi (`Boss` slam/phase/death hamda ekran ichidagi barcha feedback saqlangan). Batafsil benchmark: [VFX_OPTIMIZATION_REPORT.md](VFX_OPTIMIZATION_REPORT.md).
