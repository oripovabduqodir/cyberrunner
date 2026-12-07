# ROADMAP.md — CYBER RUNNER Rivojlantirish Rejasi

Loyiha bosqichma-bosqich amalga oshiriladi. Har bir bosqich foydalanuvchi tasdig‘idan so‘ng bajariladi.

## 1-BOSQICH: Loyiha infratuzilmasi va sozlamalar (Joriy bosqich)
- [x] Mavjud Godot loyihasini tekshirish
- [x] Loyiha papkalari tuzilmasini yaratish (`assets`, `scenes`, `scripts`, `shaders`, `resources`)
- [x] Asosiy hujjatlarni yaratish (`AGENTS.md`, `HANDOFF.md`, `GAME_DESIGN.md`, `ROADMAP.md`)
- [x] Godot loyiha sozlamalarini 1280×720 Landscape va Compatibility renderer rejimiga moslash

## 2-BOSQICH: Bosh qahramon (Player) harakati va fizikasi (Yakunlandi)
- [x] Input Map sozlamalarini yaratish (klaviatura va sensorli ekran uchun)
- [x] `Player` sahnasi va `CharacterBody2D` asosidagi harakat skripti
- [x] Yugurish, sakrash, gravitatsiya, coyote time, jump buffer, double jump va dash mexanikalari
- [x] Test maydonchasida (`test_level.tscn`) fizika va kamerani sozlash

## 3-BOSQICH (UI): Asosiy Menyu, Settings, Level Select va UI Dizayni (Yakunlandi)
- [x] `cyberpunk_theme.tres` va qayta ishlatiladigan `CyberButton` komponenti
- [x] Parallax fon, tuman, neon miltillash va yomg‘ir zarrachalari (`cyber_background.tscn`)
- [x] Asosiy menyu (`main_menu.tscn`) va Exit tasdiqlash oynasi
- [x] Settings oynasi (`settings_menu.tscn`), `AudioServer` buslari (`Master`, `Music`, `SFX`) va `user://settings.cfg`
- [x] Level Select oynasi (`level_select.tscn`) va sahnalar o‘rtasida Fade In / Fade Out o‘tish (`SceneTransition`)

## 4-BOSQICH (LEVEL 01): Neon City Darajasi (Yakunlandi)
- [x] Yaxshilangan Cyberpunk jangchisi sprite va zarracha effektlari (`DashTrail`, `LandParticles`)
- [x] `neon_city_tileset.tres` (`TileSet`) va `TileMapLayer` asosidagi modulli xarita
- [x] 4 qatlamli `Parallax2D` shahar foni va sanoat/shahar dekoratsiyalari
- [x] Modulli `Checkpoint` va `SecurityGate` tizimlari
- [x] `neon_city.tscn` (9216px, 5 ta hudud) va menyu integratsiyasi

## 5-BOSQICH: Jang va qurol tizimi (Yakunlandi)
- [x] Sog‘liq (`HealthComponent`, 100 HP, i-frames, knockback, flash, death) va Energiya (`EnergyComponent`, 100 EN, Dash sarfi va tiklanish)
- [x] `PlasmaPistol` (20 dmg, 12/48 o‘q, 0.25s cooldown, 1.2s reload, Object Pooling) va `CyberBlade` (35 dmg, 0.5s cooldown)
- [x] `EnemyBase` (State Machine, Line-of-Sight) va 3 ta dushman: `PatrolRobot`, `AttackDrone`, `SecurityTurret`
- [x] `Pickup` tizimi (`HealthPack`, `AmmoPack`, `EnergyCell`), `CombatHUD` va `GAME OVER` oynasi
- [x] `neon_city.tscn` integratsiyasi (7 Patrol Robot, 4 Attack Drone, 3 Security Turret, pickuplar)

## 5.1-BOSQICH: Jang Boshqaruvi va Nishon Tizimi (Yakunlandi)
- [x] 360° Mouse Aiming (`PlasmaPistol`, `CyberBlade`) va mustaqil qurol yo‘nalishi
- [x] Neon `Crosshair` (`crosshair.tscn`) va UI ustida otishni bloklash
- [x] Yaxshilangan PC boshqaruvi (`LMB/J` avtomatik otish, `RMB/K` qilich, `R/F` reload, `F6` restart)
- [x] Mobil uchun ixtiyoriy `AimAssist` (`aim_assist.gd`) arxitekturasi va dushman balansi

## 4-BOSQICH: Dushmanlar va to‘siqlar
- [ ] Asosiy dushman robot AI (patrul, aniqlash, hujum)
- [ ] Uchuvchi dron yoki minora dushmani
- [ ] Xavfli to‘siqlar (lazerlar, tuzoqlar, tushish zonalari)

## 5-BOSQICH: 1-daraja — Neon City
- [ ] TileSet va TileMapLayer sozlash
- [ ] Parallax fon qatlamlari
- [ ] Neon City darajasini loyihalash va test qilish

## 6-BOSQICH: 2-daraja (Secret Laboratory) va 3-daraja (Final Battle) (Yakunlandi)
- [x] `LevelProgressManager` Autoload va `user://progress.cfg` progress saqlash tizimi
- [x] Modulli tuzoqlar (`LaserTrap`, `ToxicLiquid`, `ElectricTrap`), `MovingPlatform`, `KeycardPickup`, `SecurityDoor`
- [x] `EliteRobot` (120 HP, 25 dmg, 300 score) va `secret_laboratory.tscn` (10880px, 6 hudud)
- [x] `OmegaXBoss` (1000 HP, 3 faza, Plasma/Laser/Ground Slam/Drone Summoning) va `final_battle.tscn`
- [x] `CombatHUD` Boss Health Bar, `NEXT LEVEL` va `GAME COMPLETED` oynalari hamda `LevelSelect` integratsiyasi

## 7-BOSQICH: Mobil Boshqaruv, Pause Menu va Unumdorlik Optimizatsiyasi (Yakunlandi)
- [x] `MobileInputManager` Autoload, `VirtualJoystick` va multi-touch `MobileActionButton` (`FIRE`, `JUMP`, `DASH`, `SLASH`, `RELOAD`, `PAUSE`)
- [x] `MobileControls` (`mobile_controls.tscn`) va `DisplayServer.get_display_safe_area()` Safe Area moslashuvi
- [x] `AimAssist` yangilanishi (`EnemyBase` + `OmegaXBoss`, anti-jitter, `TargetIndicator`)
- [x] `PauseMenu` (`pause_menu.tscn`, `P` tugmasi, mobil `||` tugmasi, Android Back, inline `SettingsMenu`)
- [x] `SettingsManager` & `SettingsMenu` kengaytirildi (`Mobile Controls Preview`, `Auto Aim`, `Touch Opacity/Size`, `FPS Limit`)
- [x] Audio va Android eksport tayyorlik auditi o‘tkazildi

## 8.1-BOSQICH: Professional Grafik va Vizual Yangilash (Yakunlandi)
- [x] `player_cyber_warrior.png` 64×64 formatga va 10 ta animatsiyaga (`idle`, `run`, `jump`, `fall`, `dash`, `shoot`, `melee`, `reload`, `hurt`, `death`) ko‘tarildi
- [x] `lab_bg.png` va `tower_bg.png` 1280×720 parallax fonlari, `NeonCity` nam yuzadagi neon akslar va `OmegaXBoss` 3 fazali vizual effektlari
- [x] `ASSET_CREDITS.md` yaratildi va barcha sahnalar Godot 4.7.2 konsolda tekshirildi

## 8.1.1-BOSQICH: Professional Character and Weapon Asset Integration (Yakunlandi)
- [x] `3 Cyborg` (48×48) sprite varaqlaridan 11 ta animatsiya (`idle`, `run`, `jump`, `double_jump`, `fall`, `dash`, `shoot`, `melee`, `reload`, `hurt`, `death`) `player_sprite_frames.tres` va `player.tscn` ga integratsiya qilindi
- [x] `PlasmaPistol` va `Projectile` CraftPix qurol (`plasma_pistol_gun.png`), muzzle effekti (`plasma_muzzle_fx.png`) va o‘q (`plasma_bullet.png`) bilan yangilandi; 360° nishon va Mobile Auto Aim saqlandi
- [x] `CYBER_RUNNER_Graphics_Reference/` `.gitignore` ga qo‘shildi va `ASSET_CREDITS.md` CraftPix litsenziya havolasi bilan yangilandi

## 8.1.2-BOSQICH: Neon City Professional Environment Overhaul (Yakunlandi)
- [x] `neon_city.tscn` 5 qatlamli `Parallax2D` tizimi (`Warped City` CC0 `skyline-a/b`, `buildings-bg`, `near-buildings-bg`, `Free Industrial Zone` silueti va oldingi qatlam) bilan yangilandi
- [x] `neon_city_tileset.tres` 32×32 `Free Industrial Zone` plitkalari (`Street`, `Rooftop`, `Bridge`, `Hazard`, `Box1`, `Fence1`) bilan yangilandi; mavjud collision shakllari va 9216px geometriya saqlandi
- [x] Barcha 5 hudud (`Spawn Area`, `City Streets`, `Rooftops`, `Industrial Zone`, `Security Gate`) Warped City neon belgilari, antennalar, uchuvchi transport vositalari va sanoat obyektlari bilan bezatildi; `Camera2D.zoom = Vector2(1.2, 1.2)` ga sozlandi

## 8.1.3-BOSQICH: Secret Laboratory Professional Environment Overhaul (Yakunlandi)
- [x] `secret_laboratory.tscn` 5 qatlamli `Parallax2D` tizimi (`Power Station` Night `1..5.png`) bilan yangilandi
- [x] `lab_tileset.tres` 32×32 `Power Station` (`Tileset.png`) plitkalari bilan yangilandi; mavjud 10880px geometriya va collision saqlandi
- [x] 6 ta laboratoriya hududi `bio_tank`, `reactor_unit`, animatsiyali `Screen1/2` monitorlari, quvurlar va miltillovchi ogohlantirish chiroqlari bilan bezatildi
- [x] `MovingPlatform`, `KeycardPickup`, `SecurityDoor`, `LaserTrap` va `ToxicLiquid` (pufakcha zarralari) vizual yangilandi; `Camera2D.zoom = Vector2(1.2, 1.2)` ga sozlandi

## 8.1.4-BOSQICH: Final Battle and OMEGA-X Boss Professional Visual Overhaul (Yakunlandi)
- [x] `final_battle.tscn` 5 qatlamli to‘q binafsha-qizil `Parallax2D` tizimi va `tower_tileset.tres` (32×32 zirhli pol va `IndustrialTile_74/75` ko‘priklar) bilan yangilandi
- [x] 4 ta hudud (`Tower Entrance`, `Defense Corridor`, `AI Control Center`, `Boss Arena`) reaktorlar, terminallar, ogohlantirish chiroqlari va `ArenaLockDoor` bilan bezatildi; `Camera2D.zoom = Vector2(1.15, 1.15)` ga sozlandi
- [x] `OmegaXBoss` 3 fazali vizual effektlar (`CoreGlow`, `PhaseSparks`, `SlamParticles`, `DeathBurst`, yengil `CameraShake`) bilan kuchaytirildi; 1000 HP va jang mexanikasi saqlandi

## 8.1.5-BOSQICH: Professional Enemies and Combat Effects Integration (Yakunlandi)
- [x] `AttackDrone` CraftPix `Drone 3` (`drone_idle`, `drone_fire`, `drone_death` — 48×48 kadrlar) bilan yangilandi; 40 HP, 10 dmg, 150 score saqlandi
- [x] `SecurityTurret` Warped City CC0 `turret-1..6` va `enemy-explosion-1..6` bilan yangilandi; 80 HP, 20 dmg, 200 score saqlandi
- [x] `Projectile` dushman snaryadi (`enemy-shot-1.png`) va zarba portlashi (`shot-hit-1.png`) Warped City CC0 effektlari bilan yangilandi; Object Pooling saqlandi

## 8.1.6-BOSQICH: Professional UI, Main Menu and HUD Overhaul (Yakunlandi)
- [x] `cyberpunk_theme.tres` (`#080B16`, `#101525`, `#00E5FF`, `#FF007F`, burchakli kiberpank panellar) va `CyberBackground` (Warped City CC0 skyline + uchuvchi transportlar) yangilandi
- [x] `MainMenu` (`HeroShowcase` Cyborg + `CREDITS` tugmasi), `CreditsMenu` (`credits_menu.tscn/.gd`) va `LevelSelect` (real sektor preview rasmlari + `COMPLETED/UNLOCKED/LOCKED`) yangilandi
- [x] `CombatHUD` (`WeaponIcon`, silliq HP tween, `<25%` qizil ogohlantirish, `RELOAD!` indikatori, Boss faza ranglari), `SettingsMenu` (`RESET DEFAULTS`) va `PauseMenu` (`GAME PAUSED`) yangilandi

## 8.1.7-BOSQICH: Final Graphics Polish and Visual Quality Overhaul (Yakunlandi)
- [x] `CyberBackground` da shahar fonining vertikal takrorlanishi `Parallax2D` (faqat gorizontal `repeat_size`) orqali bartaraf etildi; transportlar logotip va tugmalarga xalaqit bermaydigan zonaga ko‘chirildi
- [x] `MainMenu` da Cyborg ostiga metall tom platformasi (`HeroPlatform`), chap tomonga `MenuBackdrop` kontrasti va yumshoqroq glitch animatsiyasi (`±2.5px`, `4.2s`) qo‘shildi
- [x] `SecretLaboratory` fon yorqinligi muvozanatlashtirildi va barcha `113` ta PNG resurs auditi (`18` ta ishlatilmayotgan eski fayl) o‘tkazildi

## 8.1.8-BOSQICH: Professional Robot and Boss Asset Integration (Yakunlandi)
- [x] `PatrolRobot` CraftPix `Free-Sci-Fi-Antagonists` `3/` (96×96, `Idle`, `Walk`, `Attack1`, `Hurt`, `Death`) bilan yangilandi; `60 HP`, `15 dmg`, `100 score` va raycastlar saqlandi
- [x] `EliteRobot` CraftPix `Free-Sci-Fi-Antagonists` `2/` (96×96, `Idle`, `Walk`, `Special` warn, `Attack1`, `Hurt`, `Death`, `1.6x` og‘ir zirhli korpus) bilan yangilandi; `120 HP`, `25 dmg`, `300 score` saqlandi
- [x] `AttackDrone` (`Drone 3`) va `SecurityTurret` (`Warped City`) 2D side-scroller formatiga mosligi sababli saqlandi; `Frost_Guardian_FREE_v1.0` litsenziya fayli yo‘qligi sababli integratsiya qilinmadi (`omega_x.png` saqlandi)

## 8.1.9-BOSQICH: Professional OMEGA-X Boss Asset Integration (Yakunlandi)
- [x] `Frost_Guardian_FREE_v1.0` (`chierit`, CC BY 4.0) paketidan 53 ta original 192×128 shaffof PNG kadr (`idle` 6, `walk` 10, `attack_1` 14, `take_hit` 7, `death` 16) `assets/enemies/boss/omega_x/` ga joylashtirildi
- [x] `resources/omega_x_sprite_frames.tres` da 9 ta animatsiya (`idle`, `walk`, `plasma_attack`, `laser_charge`, `laser_fire`, `ground_slam`, `hurt`, `phase_transition`, `death`) faqat bepul kadrlardan kombinatsiya qilindi
- [x] `shaders/omega_x_cyber.gdshader` va `omega_x.tscn/.gd` orqali 3 fazali kiberpank palitra (Defense cyan, Attack magenta-red, Overload orange-red), yadro pulsatsiyasi, lazer telemetriyasi, zarba hit-flash va ikki marta mukofot berilishidan himoya joriy etildi; `1000 HP`, `5000 score` va barcha mexanikalar saqlandi
- [x] `ASSET_CREDITS.md`, `credits_menu.tscn`, `ROADMAP.md` va `HANDOFF.md` CC BY 4.0 atributsiyasi bilan yangilandi

## 8.1.10-BOSQICH: OMEGA-X Boss AI, Combat Behavior and Gameplay Fix (Yakunlandi)
- [x] `FinalBattle` sahnasidagi node tartibi sababli `_player_ref == null` bo‘lib qolishi `_ensure_player_ref()` (`call_deferred` + dinamik guruh/`find_child` qidiruvi) orqali bartaraf etildi
- [x] Boss State Machine (`_action_serial`, `action_timer` watchdog, burilish gisterezisi) bilan tuzatilib, uchala fazada uzluksiz ta’qib (`walk`) va hujum sikli tiklandi
- [x] `ContactArea` (tana ichida xavfsiz turishni to‘xtatuvchi `15 dmg` kontakt zarba + cooldown) va `MeleeHitbox` (yaqin masofa `Cleave` hujumi, `20/24 dmg`) qo‘shildi; `LaserArea` `offset_left = 12.0` ga yaqinlashtirildi
- [x] Real `final_battle.tscn` darajasida avtomatik jangovar test (`verify_omega_combat.gd`) bilan barcha 3 faza, Plasma, Laser, Drone, Ground Slam, Player HP kamayishi, Checkpoint Retry va `5000` ball / `GAME COMPLETED` tasdiqlandi

## 8.2.1-BOSQICH: Professional Audio System Architecture (Yakunlandi)
- [x] `assets/audio/` papkalar tuzilmasi (`music`, `ambience`, `sfx/player`, `weapons`, `enemies`, `boss`, `environment`, `pickups`, `ui`) `.gitkeep` bilan yaratildi
- [x] `default_bus_layout.tres` (`Master` + `AudioEffectLimiter`, `Music`, `SFX`, `UI`, `Ambience`) sozlandi va `project.godot` ga ulandi
- [x] `AudioRegistry` (`scripts/audio/audio_registry.gd`) va global `AudioManager` (`scripts/autoload/audio_manager.gd`) yaratildi: 2-pleyerli Music Crossfade, 10 ta musiqa holati, SFX/2D/UI pooling, voice limit, cooldown, pitch variance va priority boshqaruvi
- [x] `SettingsManager` va `SettingsMenu` (`UI Volume`, `Ambience Volume`, `Mute All`, 0–100% dB konvertatsiya, eski `settings.cfg` mosligi), `PauseMenu`, `SceneTransition`, `CyberButton` va barcha darajalar (`NeonCity`, `SecretLaboratory`, `FinalBattle` Boss faza musiqasi) integratsiya qilindi
- [x] Keyingi 8.2.2–8.2.6 bosqichlari uchun [AUDIO_ASSET_REQUIREMENTS.md](AUDIO_ASSET_REQUIREMENTS.md) yaratildi

## 8.2.2-BOSQICH: Professional Soundtrack Integration (Yakunlandi)
- [x] `CYBER_RUNNER_Audio_Reference` to‘liq auditi: DavidKBD (`CC BY 4.0`) dan 2 ta noyob kompozitsiyaning 3 ta OGG varianti (`electric_pulse_short.ogg`, `electric_pulse_full.ogg`, `eternity_desolation_loop.ogg`) integratsiya qilindi; noma’lum litsenziyali `Retro_Cyberpunk_1.mp3` chiqarib tashlandi
- [x] Barcha `.ogg.import` fayllarida `loop=true` yoqildi va `AudioManager` da bir xil stream uchun qayta boshlanmaslik hamda xavfsiz `GAME_OVER` / `LEVEL_COMPLETED` / `GAME_COMPLETED` fade-out tuzatildi
- [x] `ASSET_CREDITS.md`, `credits_menu.tscn`, `AUDIO_ASSET_REQUIREMENTS.md`, `ROADMAP.md` va `HANDOFF.md` yangilandi; yetishmayotgan alohida Lab/Boss Phase 2-3 va Event stingerlar aniq qayd etildi

## 8.2.3-BOSQICH: Professional Player and Weapon Sound Effects Integration (Yakunlandi)
- [x] `CYBER_RUNNER_Audio_Reference` ichidagi `Snake's Authentic Gun Sounds` (142 fayl) va `Snake's SECOND Authentic Gun Sounds` (167 fayl + `Please ReadMe.txt`) to‘liq auditi: tijoriy foydalanish ruxsati tasdiqlandi
- [x] 7 ta qayta ishlangan Mono 16-bit 44.1 kHz WAV fayl (`134,030` bayt) `assets/audio/sfx/weapons/` ga import qilindi: `plasma_fire_01.wav`, `plasma_fire_02.wav`, `plasma_empty.wav`, `plasma_reload.wav`, `plasma_reload_complete.wav`, `plasma_equip.wav`, `shared/plasma_impact.wav`
- [x] `AudioRegistry` va `AudioManager` ko‘p variatsiyali ketma-ket takrorlanmas SFX ijrosi, `sfx_triggered` signali va `2D` `max_distance` parametrlari bilan kengaytirildi
- [x] `Player`, `PlasmaPistol`, `Projectile` (2D positional impact) va `CyberBlade` barcha harakat va qurol eventlariga himoya shartlari bilan ulandi; Snake paketida yo‘q Player va Cyber Blade SFX lari halol bo‘sh (`""`) qoldirildi
- [x] `ASSET_CREDITS.md`, `credits_menu.tscn`, `AUDIO_ASSET_REQUIREMENTS.md`, `ROADMAP.md` va `HANDOFF.md` yangilandi

## 8.2.3.1-BOSQICH: Professional Player & Cyber Blade Audio Completion (Yakunlandi)
- [x] To‘rtta yangi **Kenney** CC0 paketi (`Impact Sounds 1.0`, `RPG Audio`, `Sci-Fi Sounds 1.0`, `Digital Audio` — jami `318` ta `.ogg` fayl) to‘liq auditi va `License.txt` orqali CC0 1.0 litsenziya tasdig‘i
- [x] Akustik PCM tahlili asosida 20 ta optimallashtirilgan Mono 16-bit 44.1 kHz WAV (`448,214` bayt) tayyorlandi va Godot QOA formatida import qilindi: `player_footstep_01..04`, `player_jump`, `player_double_jump`, `player_land_01..03`, `player_dash`, `player_hurt_01..02`, `player_death`, `blade_swing_01..03`, `blade_hit_01..02`, `blade_equip`, `blade_energy`
- [x] `AudioRegistry` da barcha 11 ta Player + Cyber Blade hodisalarining `"path"`/`"paths"` va mix qiymatlari to‘ldirildi; `blade_equip` va `blade_energy` uchun resurslar tayyorlanib, faol trigger yo‘qligi halol qayd etildi
- [x] `ASSET_CREDITS.md`, `credits_menu.tscn`, `AUDIO_ASSET_REQUIREMENTS.md` (8.2.4–8.2.6 Kenney katalogi + Snake GitHub release eslatmasi), `ROADMAP.md` va `HANDOFF.md` yangilandi

## 8.2.4-BOSQICH: Professional Enemy & OMEGA-X Boss Sound Effects Integration (Yakunlandi)
- [x] To‘rtta **Kenney CC0** paketidan (`51` ta noyob Mono 16-bit 44.1 kHz WAV fayl, `1,858,652` bayt) Patrol Robot, Elite Robot, Flying Drone, Security Turret, Enemy Projectile va OMEGA-X Boss (harakat, aktivatsiya, faza 1–3, plasma, melee, slam, laser, drone summon, overload, hurt/death/explosion) tovushlari tayyorlandi va QOA import qilindi
- [x] `AudioManager` ichiga lifecycle-safe **2D Loop SFX Pool** (`drone_engine`, `boss_laser_loop`, Desktop 4 / Mobile 2 limit), uzoq dushmanlar uchun spatial distance culling va `on_game_completed()` da `boss_death`/`boss_explosion` ni uzmasdan tozalash (`preserve_ids`) qo‘shildi
- [x] `EnemyBase`, `PatrolRobot`, `EliteRobot`, `AttackDrone`, `SecurityTurret`, `Projectile` va `OmegaXBoss` mavjud AI/damage/cooldown/1000 HP/5000 score mexanikalarini o‘zgartirmasdan audio triggerlarga ulandi; gameplayda mavjud bo‘lmagan `turret_rotate` va `boss_overload_charge` uchun resurs tayyorlanib, soxta trigger yaratilmadi
- [x] `ASSET_CREDITS.md`, `credits_menu.tscn`, `AUDIO_ASSET_REQUIREMENTS.md`, `ROADMAP.md` va `HANDOFF.md` yangilandi (8.2.3 va 8.2.3.1 F5 tasdig‘i hamda 8.2.5 Ambience nomzodlari saqlandi)

> **Audio Keyingi Bosqichlar Holati (8.2.5–8.2.7):** Foydalanuvchi qaroriga ko‘ra mavjud `78` ta SFX WAV va `3` ta Soundtrack OGG hozircha yetarli deb qabul qilindi; **8.2.5 (Environmental Ambience)**, **8.2.6 (UI Audio)** va **8.2.7 (Final Audio Polish)** **DEFERRED** holatiga o‘tkazildi.

## 8.3-BOSQICH: Professional Gameplay Polish & Balance

### 8.3.1-BOSQICH: Professional Gameplay Audit & Analysis (Yakunlandi)
- [x] Player harakati, sakrash (`96.2 px` / `173.2 px` real), Dash (`137.7 px`), Coyote/Jump Buffer, Energy va Survival tizimlari to‘liq auditi
- [x] `PlasmaPistol` (`80.0` burst / `60.76` sustained DPS) vs `CyberBlade` (`70.0 DPS`) hamda barcha dushman/boss TTK hisob-kitobi
- [x] Barcha 4 ta dushman (`PatrolRobot`, `EliteRobot`, `AttackDrone`, `SecurityTurret`) va `OMEGA-X Boss` (3 faza, `1000 HP`) AI/balans tahlili
- [x] `NeonCity`, `SecretLaboratory` va `FinalBattle` geometriya/resurs auditi + `verify_gameplay_audit_831.gd` avtomatik test paketi (`EXIT=0`)
- [x] Batafsil [GAMEPLAY_AUDIT.md](GAMEPLAY_AUDIT.md) hisoboti va **8.3.2–8.3.8** bosqichlar rejasi shakllantirildi (statistikalar va mexanikalar hali o‘zgartirilmadi)

### 8.3.2-BOSQICH: Professional Player Movement & Controls Polish (Yakunlandi)
- [x] `jump_buffer_time = 0.18 s` + `_dash_buffered_jump` orqali Dash vaqtida bosilgan sakrash 1-kadrda amalga oshishi ta’minlandi (`dash_jump_lost=false`; Pause/Death/Respawn da buferlar tozalanadi)
- [x] `HealthComponent` ga `0.16 s` jangovar Dash i-frames (`_dash_invincibility_timer`) qo‘shildi; `FallZone`, `ToxicLiquid`, `LaserTrap` va `ElectricTrap` `bypass_dash_invincibility=true` orqali Dash exploit dan himoyalandi
- [x] `knockback_lock_duration = 0.12 s` qilib yumshatildi (sakrash/harakat/qurol statistikasi saqlandi)
- [x] `PlasmaPistol.recover_checkpoint_ammo()` orqali Checkpoint Retry ammo floor tiklash (`12/24`, Boss `12/48`), anti-farming va eskirgan `reload_timer`/tween bekor qilish joriy qilindi
- [x] Mobile HUD & Drag-to-Aim: Desktop HUD saqlangan holda Mobile `BossPanel` yuqori markazga ko‘chirildi, `VirtualJoystick` (`pivot_offset` + transform) va `RightArea` (`>=14 px` bo‘shliq) to‘qnashuvsiz qilindi (`5×5` matritsa `EXIT:0`), `FIRE` Drag-to-Aim 360° nishon va PC Mobile Preview/touch ajratilishi qo‘shildi
- [x] `verify_player_movement_832.gd` va yangilangan `verify_gameplay_audit_831.gd` testlari `EXIT=0` bilan o‘tdi (*foydalanuvchi `F5` orqali amaliy sinab tasdiqladi; real Android qurilma sinovi hali kutilmoqda*)

### 8.3.3-BOSQICH: Professional Combat & Weapon Balance (Yakunlandi)
- [x] `PlasmaPistol`: zarar `20 -> 18` (`0.25 s`, `12/48`, `72.0` Burst / `54.68` Sustained DPS), `_play_sfx()` va `_play_shoot_fx()` ajratilib reload tilt va `muzzle_fx` xatoligi tuzatildi (`reload_anim_overwritten=false`)
- [x] `CyberBlade`: zarar `35 -> 45`, cooldown `0.50 -> 0.45 s` (`100.0 DPS`), chap/o‘ng simmetrik offset (`±6 px`), devor ortidan urishni to‘suvchi Wall LOS tekshiruvi (`_has_clear_melee_los`) va `cancel_attack()` qo‘shildi
- [x] `Player`: signal-asosli reload animatsiya sinxronizatsiyasi (Idle/Run bekor qilmaydi; `Death > Hurt > Dash > Melee > Shoot > Reload > DoubleJump > Locomotion`), bir vaqtli `FIRE+SLASH` arbitraji, Pause/Death/Respawn tozalash
- [x] `Projectile`: swept anti-tunneling raycast, bir martalik damage deduplication, friendly-fire himoyasi, freed `_owner_node` himoyasi, va `clear_all_active()` orqali Checkpoint Retry / SceneTransition tozalash
- [x] `verify_combat_balance_833.gd`, yangilangan `verify_gameplay_audit_831.gd` (`reload_anim_overwritten=false`, `CyberBlade = 45`), barcha 8 ta test skripti va 12 ta sahna `EXIT=0` bilan tasdiqlandi (*foydalanuvchi `F5` orqali amaliy sinab tasdiqladi*)

### 8.3.4-BOSQICH: Professional Enemy Intelligence & Difficulty Balance (Yakunlandi)
- [x] `EnemyBase`: Kengaytirilgan `State` enum (`ALERT=6`, `SEARCH=7`, `RETURN=8`, `ATTACK_WINDUP=9`, `RECOVERY=10`), yo‘nalishli FOV + yaqin orqa sezish (`_passes_vision_cone`), `Camera2D` + `±280 px` off-screen adolat chegarasi, cheklangan LOS kesh + hujum oldidan real-vaqt `_has_clear_los_now()`, zarba manbaiga devor cheatisiz burilish (`_on_damaged`) va `_ai_serial` async himoyasi
- [x] `PatrolRobot` (`120°`/`60 px`, `1.8 s` xotira, `ATTACK_WINDUP 0.15s -> ATTACK 0.22s -> RECOVERY 0.18s`) va `EliteRobot` (`140°`/`80 px`, `2.6 s` xotira, `0.38 s` warn hyper-armor + `0.75 s` stun-lock himoyasi + `0.24 s` recovery) — barcha statistikalar (`60/15/100`, `120/25/300`) saqlangan
- [x] `AttackDrone` (360° + off-screen `280 px` guard, `180..260 px` optimal masofa boshqaruvi, `RETURN` + devordan qaytish, `0.55 s` LOS bekorli warn) va `SecurityTurret` (360° + off-screen guard, `0.60 s` warn + yopilgan `SecurityDoor`/devorda otishni bekor qilish + `0.18 s` recovery) — statistikalar (`40/10/150`, `80/20/200`) saqlangan
- [x] `NeonCity`, `SecretLaboratory` va `FinalBattle`: Faqat `_on_retry_checkpoint_pressed()` da tirik dushmanlarni to‘liq HP, asl `_spawn_origin` va `PATROL`/`IDLE` ga qaytarish (`DEAD` lar tirilmaydi / score farming yo‘q; `FallZone`/Checkpoint va `OMEGA-X` Boss/SummonedDrone alohida saqlandi)
- [x] `verify_enemy_ai_834.gd` (`EXIT=0`), yangilangan `verify_gameplay_audit_831.gd` (`rear=false`, `wall=false`, `offscreen=false`, `cp_recover=true`, `farm=false`) va yangilangan `verify_enemy_boss_sfx_824.gd` barcha 9 ta test skripti + 31 ta sahna bilan tekshirildi (*foydalanuvchi `F5` orqali amaliy sinab tasdiqladi*)

### 8.3.5-BOSQICH: Professional Level Design & Progression (Yakunlandi)
- [x] **One-Way Platforma Tizimi:** [`neon_city_tileset.tres`](resources/neon_city_tileset.tres) (`Sources 8–9`), [`lab_tileset.tres`](resources/lab_tileset.tres) (`0:3..2:3`) va [`tower_tileset.tres`](resources/tower_tileset.tres) (`Sources 3–4` koridor catwalklari) `one_way = true` qilindi; solid devorlar va Boss `ArenaCatwalk1/2` (`Sources 1–2`) `8.3.6` uchun saqlandi
- [x] **Secret Laboratory `HIGH-2` To‘liq Tuzatish:** `SecurityDoor (6144)` ustiga `_fill_security_bulkhead(191, 193, -4, 14)` qurildi (`door_bypassed=false`), `Checkpoint2 (5664)` dan Keycard (`5180, 330`) ga qaytish uchun One-Way qadam catwalk `(167..171 @ y=480)` qo‘shildi, `Catwalk 126..131` `y=13 (416)` ga ko‘tarilib `MovingPlatform1` (`3940, 520`, `+376 px`) to‘qnashuvsiz qilindi (`mp1_catwalk_overlap=false`), `MovingPlatform3` `y=530` ga tushirildi
- [x] **Darajalar Polishi & Balans:** `NeonCity` Industrial hududga `ElectricTrap1 (6008, 576)` va `LaserTrap1 (6632, 320)` qo‘shildi; `SecretLab` da `PatrolRobot2 (3030)`, `EliteRobot1 (6710)` joylashuvi xavfsizlantirildi va `PatrolRobot4 (9440)` (`12` dushman / `880 HP`) qo‘shildi; `FinalBattle` koridori (`One-Way` catwalklar va kirish chiroqlari) yaxshilandi
- [x] `LEVEL_DESIGN_REPORT.md` hamda yangilangan `GAMEPLAY_AUDIT.md`, `GAME_DESIGN.md`, `ROADMAP.md`, `HANDOFF.md` yozildi; `verify_level_design_835.gd`, yangilangan `verify_gameplay_audit_831.gd` va barcha 10 ta test skripti + 35 ta sahna tekshiruvdan o‘tkazildi (*avtomatik verifikatsiya — alohida `F5` tasdig‘isiz*)

### 8.3.6-BOSQICH: Professional OMEGA-X Boss Fight Polish (Yakunlandi)
- [x] **ArenaCatwalk1/2 Safe-Zone Bartaraf Etish:** [`final_battle.gd`](scripts/levels/final_battle.gd) da `ArenaCatwalk1/2` (`117..124` va `136..143`, `y=14`) `Sources 3–4` orqali `one_way = true` qilindi; [`omega_x.gd`](scripts/enemies/boss/omega_x.gd) da adaptiv standoff (`effective_stop = 205.0`), yelka balandligidagi Plasma (`floor_y - 144.0`), telegraf boshida burchakka qulflanuvchi halol `LaserArea` (`scale = Vector2.ONE`) va faza hujumlarining adaptiv tanlovi joriy etildi (`catwalk_safe=false`)
- [x] **Death Cleanup & Anti-Softlock:** [`omega_x.gd`](scripts/enemies/boss/omega_x.gd) (`_on_died` + `boss_death_started`), [`attack_drone.gd`](scripts/enemies/attack_drone.gd) (`disarm_for_encounter_cleanup`) va [`final_battle.gd`](scripts/levels/final_battle.gd) (`_on_boss_death_started`) orqali HP `0` bo‘lgan kadrning o‘zida barcha chaqirilgan dronlar (score farmingsiz), lazer ovoz halqalari va aktiv snaryad/zarba to‘lqinlari darhol tozalanadi (`drones_during_death=0`, `boss_projectiles_during_death=0`)
- [x] **Boss Retry Resurs Qaytarish & Anti-Farming:** [`final_battle.gd`](scripts/levels/final_battle.gd) (`_record_arena_pickup_defs`, `_restore_arena_pickups`, `_pre_boss_ammo_total`) va [`plasma_pistol.gd`](scripts/weapons/plasma_pistol.gd) (`apply_boss_retry_ammo`) orqali Boss Retry paytida `ArenaAmmo1`, `ArenaAmmo2`, `ArenaHealth1` duplikatsiz tiklanadi hamda `+48` o‘q yig‘ib o‘lish farmingi bloklandi (`arena_ammo_recovery=true`, `arena_ammo_duplicate=false`, `boss_retry_ammo_farming=false`)
- [x] **Pause Xavfsizligi & Verifikatsiya:** `ActionTimer` (`TIMER_PROCESS_PHYSICS`) va barcha `create_timer(..., false)` taymerlari Pause rejimida to‘xtaydi; [BOSS_FIGHT_REPORT.md](BOSS_FIGHT_REPORT.md) yozildi hamda `verify_boss_fight_836.gd` va to‘liq regressiya to‘plami (`EXIT:0`) tekshirildi (*foydalanuvchi amaliy sinab tasdiqladi*)

### 8.3.7-BOSQICH: Professional Game Feel & Visual Feedback (Yakunlandi)
- [x] **Markazlashgan `GameFeelManager`:** [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) (`class_name GameFeelManager`) autoload qo‘shmasdan `/root/SceneTransition/GameFeelManager` sifatida joriy etildi (`5` ta autoload saqlandi, siklik bog‘lanish yo‘q, `MAX_DASH_GHOSTS = 12`, `MAX_BURST_POOL = 12` pooling, Retry/`SceneTransition`/Pause tozalash)
- [x] **Xavfsiz Hitstop va Markazlashgan Camera Shake:** `CyberBlade` (`0.035 s` / `2.8 px`, 1 zarbada max 1 marta, havo/devor/daxlsiz nishonda `0`), `PlayerHurt` (`0.025 s` / `3.6 px`), `EnemyDeath` (`0.030 s` / `2.5 px`), `PlasmaFire` (`0 s` hitstop / `1.4 px`), `OMEGA-X` Slam (`0.040 s` / `6.0 px`), Phase (`5.0 px`), Laser (`2.2 px`), Melee (`2.6 px`), BossDeath (`0.060 s` / `9.0 px`, `<= 0.065 s` va `<= 10.0 px` shipi)
- [x] **Harakat, Dushman, Boss va HUD Visual Feedback:** Dash afterimage ghosting (`LOW: 0`, `MEDIUM: 3`, `HIGH: 5`), sakrash/`DoubleJump` va devorda spam qilmaydigan qadam changi, `respawn_at` `_suppress_next_land_vfx`, `Projectile` timeout (`0` VFX) vs zarba uchqunlari, `EliteRobot` hyper-armor uchqunlari, Boss shader `hit_flash` (`reduced_flash <= 0.42`) va `CombatHUD` tween/cleanup yaxshilanishlari
- [x] **Sozlamalar va `[LOW-4]` `AudioManager` Shutdown (`0` Leak):** [`settings_manager.gd`](scripts/autoload/settings_manager.gd) & [`settings_menu.gd`](scripts/ui/settings_menu.gd) ga `camera_shake_enabled` va `reduced_flash` (`user://settings.cfg`) qo‘shildi; [`audio_manager.gd`](scripts/autoload/audio_manager.gd) & [`main_menu.gd`](scripts/ui/main_menu.gd) da `shutdown_for_exit()` orqali `0` ObjectDB/resource sizishi ta’minlandi
- [x] `GAME_FEEL_REPORT.md`, yangilangan audit/design hujjatlar, `verify_game_feel_837.gd` va yangilangan `verify_gameplay_audit_831.gd` (`AUDIT_5_GAME_FEEL_837 OK`, `EXIT:0`) tayyorlandi (*foydalanuvchining `F5` jonli sinovi kutilmoqda*)

### 8.3.8-BOSQICH: Professional Final Gameplay Testing & Quality Assurance (Yakunlandi — F5 Tasdiqlandi)
- [x] **Qayta Yuzaga Chiqarilgan Xatolar Tuzatildi:** [`final_battle.gd`](scripts/levels/final_battle.gd) da Boss Retry paytida chaqirilgan dron score/kill farmingi (`_boss_summon_score_gained`, `_boss_summon_kills_gained`) bartaraf etildi; [`settings_manager.gd`](scripts/autoload/settings_manager.gd) & [`level_progress_manager.gd`](scripts/autoload/level_progress_manager.gd) da corrupt config himoyasi (`_safe_float`/`_safe_int`/`_safe_bool`) va `game_completed` (`SECTOR // 03  [COMPLETED]`) saqlanishi qo‘shildi; [`scene_transition.gd`](scripts/autoload/scene_transition.gd) sahna almashgandan keyin qayta tozalash qo‘shdi; [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) (`476`, `631`, `671`, `721`) dagi freed ghost `is` xatosi tuzatildi
- [x] **13 Test Guruhi & Regressiya:** `verify_final_gameplay_838.gd` (`241/241` assert), barcha `15` ta avtomatik skript (`EXIT:0`) va `35/35` `.tscn` sahna (`0` skript xato, `0` leak), `25` ta Mobile Viewport×Scale kombinatsiyasi (`overlaps=0 oob=0`), `20×` `SceneTransition` + `20×` Pause + `10×` Boss Retry stress (`orphans=0`) va `probe_baseline_838.gd` CPU/xotira o‘lchovlari yakunlandi (*foydalanuvchi yakuniy `F5` sinovini tasdiqladi*)
- [x] **Hisobotlar:** [FINAL_GAMEPLAY_TEST_REPORT.md](FINAL_GAMEPLAY_TEST_REPORT.md) va [MOBILE_OPTIMIZATION_READINESS.md](MOBILE_OPTIMIZATION_READINESS.md) yaratildi

### 8.4.1-BOSQICH: Professional Mobile Performance Audit & Analysis (Yakunlandi — 8.4.2 Tasdig‘i Kutilmoqda)
- [x] **24-Kombinatsiyali Benchmark & Desktop GPU Probe:** `probe_mobile_performance_841.gd` (`4` sahna × `3` VFX × `2` FPS limit) + OpenGL Compatibility GPU/DrawCall tekshiruvi (`NeonCity 247` draw call vs `SecretLab 32` / `FinalBattle 27` topildi, `15` TileSet source sababli)
- [x] **Diagnostika & Hujjatlar:** `verify_mobile_audit_841.gd` (`53/53` assert `PASS`), [MOBILE_PERFORMANCE_AUDIT.md](MOBILE_PERFORMANCE_AUDIT.md) va [MOBILE_PERFORMANCE_BASELINE.md](MOBILE_PERFORMANCE_BASELINE.md) yaratildi; `8.2.5–8.2.7 DEFERRED` saqlandi

### 8.4.2-BOSQICH: Professional Graphics & Texture Optimization (Yakunlandi — F5 Tasdiqlandi)
- [x] **A/B Diagnostika & `HIGH-841-1` Yechimi:** `probe_ab_842.gd` orqali `15` ta `TileSetAtlasSource` draw calllarning **87.1%** ini (`256 -> 33`) yuzaga keltirayotgani isbotlandi; `assets/tilesets/neon_city_atlas.png` (`144×144`, lossless `compress/mode=0`, `mipmaps=false`, `2px` padding) yaratilib [`neon_city_tileset.tres`](resources/neon_city_tileset.tres) (`1` source) va [`neon_city.gd`](scripts/levels/neon_city.gd) (`_set_city_tile`) ga xavfsiz remap qilindi
- [x] **Natija & Verifikatsiya:** `NeonCity` draw calls `247–266 -> 32–40` (`-85.8%..88.0%`), `20s × 3` rendered testda `60.0 FPS / dc=33`, headless cold load `1594.81 -> 406.06 ms`, `75/75` `verify_graphics_optimization_842.gd` `PASS`, `verify_player_weapon_sfx_823.gd` footstep RNG testi deterministik barqarorlashtirildi; [GRAPHICS_OPTIMIZATION_REPORT.md](GRAPHICS_OPTIMIZATION_REPORT.md) yaratildi (*foydalanuvchi `F5` amaliy sinovda tasdiqladi*)

### 8.4.3-BOSQICH: Professional CPU, Physics & Enemy AI Optimization (Yakunlandi — Avtomatik Verifikatsiya `EXIT:0`; Alohida F5 Tasdig‘isiz)
- [x] **AimAssist & Raycast Qayta Ishlatish:** [`aim_assist.gd`](scripts/components/aim_assist.gd) da `node_added`/`node_removed` + `250 ms` TTL guruh keshi, bir o‘tishda ranged+melee skan va Desktop `_process(false)` joriy etildi (`MICRO_AIM` `36.22 -> 1.77 µs`, `-95.1%`); [`projectile.gd`](scripts/weapons/projectile.gd) va [`cyber_blade.gd`](scripts/weapons/cyber_blade.gd) da `_ray_query` / `_melee_ray_query` qayta ishlatildi (`MICRO_PROJ` `-25.8%`)
- [x] **Enemy AI Tiering & Bo‘sh Loop O‘chirish:** [`enemy_base.gd`](scripts/enemies/enemy_base.gd) + 4 subclass (`patrol_robot.gd`, `elite_robot.gd`, `attack_drone.gd`, `security_turret.gd`) da gisterezisli `AITier` (`ACTIVE` `<=820/940 px`, `WARM` `1/3`, `DISTANT` `1/12` — `Boss` va chaqirilgan dronlar istisnosiz `ACTIVE`), on-demand `force_raycast_update()` (`rays: 14 -> 0`), frame LOS keshi va o‘limda `set_physics_process(false)` (`MICRO_AI`: `-51.8%..-79.2%`)
- [x] **Off-Screen Visuallar, Tuzoqlar & Komponentlar:** [`pickup.gd`](scripts/levels/pickup.gd), [`toxic_liquid.gd`](scripts/hazards/toxic_liquid.gd) va [`keycard_pickup.gd`](scripts/hazards/keycard_pickup.gd) `VisibleOnScreenNotifier2D` bilan off-screen da to‘xtatildi; [`laser_trap.gd`](scripts/hazards/laser_trap.gd), [`electric_trap.gd`](scripts/hazards/electric_trap.gd), [`health_component.gd`](scripts/components/health_component.gd), [`energy_component.gd`](scripts/components/energy_component.gd) va [`player.gd`](scripts/player/player.gd) da bo‘sh kadr xarajatlari qisqartirildi (`proc_nodes` `-76.5%..-88.9%`)
- [x] **Verifikatsiya & Hujjatlar:** [CPU_OPTIMIZATION_REPORT.md](CPU_OPTIMIZATION_REPORT.md), yangilangan [MOBILE_PERFORMANCE_BASELINE.md](MOBILE_PERFORMANCE_BASELINE.md) va `verify_cpu_optimization_843.gd` (`74/74 PASS`) — jami `18/18` test skripti va `35/35` sahna `EXIT:0`, `0` leak (*alohida `F5` amaliy tasdig‘i berilmagan; real Android qurilma sinovi hali kutilmoqda*)

### 8.4.4-BOSQICH: Professional Audio & Memory Optimization (Yakunlandi — F5 Tasdiqlandi)
- [x] **Spatial Player/Camera Cache (`MEDIUM-841-2` Yakuni):** [`audio_manager.gd`](scripts/autoload/audio_manager.gd) da `SceneTree` lifecycle (`node_added`/`node_removed`/`on_scene_changing`) asosidagi `_cached_camera` / `_cached_player` va zero-alloc `_update_spatial_reference_vec()` joriy etildi (`1000×` chaqiruvda group lookup `1000 → 0/1`, `-50.3%..-71.0%`), `play_sfx_at`/`start_loop_2d` da spatial pre-culling va `_loop_owner_slot` (`O(1)` loop yangilash) qo‘shildi
- [x] **AudioStream Cache & Common Retention Policy:** [`audio_registry.gd`](scripts/audio/audio_registry.gd) da `_variant_paths_cache` va `_missing_paths` orqali takroriy `ResourceLoader.exists()` skanlari olib tashlandi (`MICRO_RESOLVE` `-30.8%`, `99.38%` hit rate), Common Player/Weapon SFX lar sahna almashishida saqlanib Enemy/Boss SFX lar tozalanadigan qilindi
- [x] **Scene Load & Lifecycle Xavfsizligi:** Godot `4.7.2` headless rejimida `load_threaded_request` `12` `RefCounted` `ObjectDB` ogohlantirishi bergani isbotlanib, toza sinxron [`scene_transition.gd`](scripts/autoload/scene_transition.gd) (`0` leak) saqlandi; `78` WAV (`0.66 MB` QOA / `2.32 MB` PCM16) va `3` OGG streaming auditi yakunlandi
- [x] **Verifikatsiya & Hujjatlar:** [AUDIO_MEMORY_OPTIMIZATION_REPORT.md](AUDIO_MEMORY_OPTIMIZATION_REPORT.md), `verify_audio_memory_optimization_844.gd` (`155/155 PASS`), barcha `19/19` skript va `35/35` sahna `EXIT:0` (*foydalanuvchi `F5` amaliy sinovini tasdiqladi; `8.2.5–8.2.7 DEFERRED`*)

### 8.4.5-BOSQICH: Professional Particle & VFX Optimization (Yakunlandi — Avtomatik Verifikatsiya `EXIT:0`; Alohida F5 Tasdig‘isiz)
- [x] **A/B & Rendered Diagnostika (`probe_vfx_performance_845.gd`):** `5` sahna holati × `3` sifat (`LOW/MEDIUM/HIGH`) + `Rain`/`Fog`/`OffscreenGate`/`BossDORMANT` A/B o‘lchovlari va `Before/After` `1280×720` OpenGL skrinshot taqqoslovi (`95.53%–100%` piksel saqlanishi) bajarildi
- [x] **Event-Driven `GameFeelManager` & Off-Screen Culling:** [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) da bo‘sh holatda `_process`/`_physics_process` o‘chirildi (`0` bo‘sh kadr chaqiruvi; bevosita `_process` mikro-benchmark `-27.0%`) va kamera tashqarisidagi optional burstlar chetlandi (`-67.2%` off-screen xarajat; Boss/onscreen saqlangan)
- [x] **`SecurityGate`, `OMEGA-X` `DORMANT` & `LOW` Sifat Tozalash:** [`security_gate.tscn`](scenes/levels/security_gate.tscn)/[`.gd`](scripts/levels/security_gate.gd) (`ScreenNotifier` off-screen `PortalParticles` `0`, `NeonCity`/`SecretLab` `-1` DC), [`omega_x.gd`](scripts/enemies/boss/omega_x.gd) (`DORMANT`/`DEAD` `CoreAura` + `_process` o‘chiq, `FinalBattle` `-1` DC), [`neon_city.gd`](scripts/levels/neon_city.gd)/[`cyber_background.gd`](scripts/ui/cyber_background.gd) (`LOW` da `_process` + `FlickerTimer` o‘chiq) va zarracha `.visible` sinxronizatsiyasi joriy etildi
- [x] **Verifikatsiya & Hujjatlar:** [VFX_OPTIMIZATION_REPORT.md](VFX_OPTIMIZATION_REPORT.md), `verify_vfx_optimization_845.gd` (`53/53 PASS`, `peak_ws_mb = 178.72`), `19/19` `verify_*.gd` skripti, `35/35` sahna, `24/24` mobil kombinatsiya (`orphans=0`, `0` leak; *alohida `F5` amaliy tasdig‘i berilmagan*)

### 8.4.6-BOSQICH: Professional Mobile UI, Touch & Screen Adaptation (Yakunlandi — F5 Tasdig‘i Kutilmoqda)
- [x] **Landscape & Yagona Safe Area Konvertatsiyasi:** [`project.godot`](project.godot) da `window/handheld/orientation=4` (`Sensor Landscape`) yoqildi; [`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd) ga `safe_area_changed`, fizik displey -> viewport -> UI koordinata konvertatsiyasi va `300`-kombinatsiyali simulyatsiya (`set_safe_area_override`) qo‘shildi
- [x] **Touch Ownership, Multi-Touch & Effective Scale:** [`virtual_joystick.gd`](scripts/ui/mobile/virtual_joystick.gd), [`mobile_action_button.gd`](scripts/ui/mobile/mobile_action_button.gd) va [`mobile_controls.gd`](scripts/ui/mobile/mobile_controls.gd) da `touch.canceled`, `DEVICE_ID_EMULATION` filtri, `set_input_as_handled()`, resize touch-release, dinamik pivot hamda user qiymatini buzmaydigan `effective_touch_scale` fallback (`50/50` & `300/300` `overlaps=0, safe_oob=0`, `Before 942 -> After 0`) joriy etildi
- [x] **HUD & Menyu Responsive Moslashuvi:** [`combat_hud.gd`](scripts/ui/combat_hud.gd) (Safe Area + tor ekranda stack qilinuvchi `BossPanel` + overlaylar), [`main_menu.gd`](scripts/ui/main_menu.gd) (`20:9` Hero joylashuvi, compact spacing), [`level_select.gd`](scripts/ui/level_select.gd)/[`.tscn`](scenes/ui/level_select.tscn) (`260 px` min kenglik, `0` safe_oob), [`settings_menu.gd`](scripts/ui/settings_menu.gd), [`credits_menu.gd`](scripts/ui/credits_menu.gd) va [`pause_menu.gd`](scripts/ui/pause_menu.gd) moslashtirildi
- [x] **Verifikatsiya & Hujjatlar:** [MOBILE_UI_ADAPTATION_REPORT.md](MOBILE_UI_ADAPTATION_REPORT.md), `verify_mobile_ui_846.gd` (`44/44 PASS`, `peak_ws_mb = 180.51`), `15+15` OpenGL skrinshot, **`21/21`** skript (`probe_wm_close.gd` bilan birga), **`35/35`** sahna, `24/24` mobil kombinatsiya (`orphans=0`, `0` leak; *alohida `F5` tasdig‘i berilmagan*)

### 8.4.7-BOSQICH: Professional Mobile Lifecycle & Performance Profiles (Yakunlandi — F5 Tasdig‘i Kutilmoqda)
- [x] **Lifecycle State Machine & Avto-Pauza:** [`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd) (`AppLifecycleState`, `set_quit_on_go_back(false)`, `consume_android_back_event`, background vaqtinchalik `max_fps = 10`), [`combat_hud.gd`](scripts/ui/combat_hud.gd) (`request_lifecycle_pause`), [`pause_menu.gd`](scripts/ui/pause_menu.gd) (`can_resume_gameplay()` bilan himoyalangan Manual Resume) hamda [`main_menu.gd`](scripts/ui/main_menu.gd)/[`level_select.gd`](scripts/ui/level_select.gd)/[`credits_menu.gd`](scripts/ui/credits_menu.gd) Android Back siyosati joriy etildi
- [x] **Touch, Audio, VFX, Boss & SceneTransition Xavfsizligi:** [`audio_manager.gd`](scripts/autoload/audio_manager.gd) da `-6 dB` oddiy Pause dan mustaqil `suspend_for_background()`/`resume_from_background()`, [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) da hitstop (`time_scale = 1.0`) va camera shake (`Vector2.ZERO`) tiklanishi, [`scene_transition.gd`](scripts/autoload/scene_transition.gd) da `TWEEN_PAUSE_PROCESS` va transition/background sinxronizatsiyasi hamda [`mobile_controls.gd`](scripts/ui/mobile/mobile_controls.gd) da Resume dan keyingi `SafeMargin` sortlash (`oob=0, ov=0`) qo‘shildi
- [x] **Performance Profiles & Persistence:** [`settings_manager.gd`](scripts/autoload/settings_manager.gd) & [`settings_menu.tscn`](scenes/ui/settings_menu.tscn)/[`.gd`](scripts/ui/settings_menu.gd) da `LOW (30)`, `MEDIUM (60)`, `HIGH (60)`, `CUSTOM` (`60 Hz` Physics saqlangan), eski `settings.cfg` migratsiyasi va atomik `.tmp` yozuv; [`level_progress_manager.gd`](scripts/autoload/level_progress_manager.gd) da `best_score` va atomik yozuv qo‘shildi (`5` autoload saqlandi)
- [x] **Verifikatsiya & Hujjatlar:** [MOBILE_LIFECYCLE_REPORT.md](MOBILE_LIFECYCLE_REPORT.md), `verify_mobile_lifecycle_847.gd` (`132/132 PASS`), `probe_lifecycle_profiles_847.gd` (`BG_LOOP_AUDIT bg_proc=0 bg_phys=0 bg_tmr=0`), **`22/22`** skript, **`35/35`** sahna, `24/24` benchmark, `50/50` + `300/300` Safe Area (`orphans=0`, `0` leak; *`8.4.7` `F5` tasdig‘i kutilmoqda; real Android sinovi `PENDING DEVICE TEST`*)

### 8.4.8-BOSQICH: Professional Final Mobile Readiness Testing (Yakunlandi — F5 Tasdig‘i Kutilmoqda; Android `CONDITIONALLY READY`)
- [x] **To‘liq Loyiha, Gameplay, Combat, AI, Daraja, VFX, Audio, UI & Lifecycle Auditi:** `verify_final_mobile_readiness_848.gd` (**`20/20` guruh, `834/834` assert `PASS`**, `0` orphan node) — loyiha inventarizatsiyasi (`46` `.gd`, `35` `.tscn`, `7` `.tres`, `1` `.gdshader`, `178` PNG, `78` WAV, `3` OGG, `5` autoload), one-shot particle lifetime xavfsizligi, `SettingsMenu` scroll yetib borishi, atomic `.tmp` saqlash va uzoq sessiya stress testi (`30× Transition`, `10× Boss Retry`, `10× Restart`, `30× Pause`, `20× AppPause/Focus/Profile`, `100× Dash`, `200× Fire`, `100× Slash`) tasdiqlandi
- [x] **Minimal Bug Tuzatish (`LOW-848-1`):** [`toxic_liquid.gd`](scripts/hazards/toxic_liquid.gd) da sahnadan chiqishdagi `is_inside_tree()` tekshiruvi qo‘shilib `get_node_or_null("/root/SettingsManager")` xatosi bartaraf etildi
- [x] **Yakuniy Benchmarklar & To‘liq Regressiya:** `probe_final_mobile_readiness_848.gd` (headless mikro-benchmarklar + `10` OpenGL skrinshot + `7` ta rendered OpenGL ssenariy va `MainMenu`/`NeonCity_Intro` `3×20s`, `OMEGA_X_Phase03` `1×20s`), **`23/23` skript (`EXIT=0`)**, **`35/35` sahna**, **`24/24` benchmark**, **`50/50` + `300/300` Safe Area** (`0` leak)
- [x] **Read-Only Eksport & Test Hujjatlari:** [FINAL_MOBILE_READINESS_REPORT.md](FINAL_MOBILE_READINESS_REPORT.md), [FINAL_MOBILE_BENCHMARK_REPORT.md](FINAL_MOBILE_BENCHMARK_REPORT.md), [ANDROID_EXPORT_READINESS.md](ANDROID_EXPORT_READINESS.md) (**`CONDITIONALLY READY`**), [ANDROID_DEVICE_TEST_PLAN.md](ANDROID_DEVICE_TEST_PLAN.md) (`PENDING DEVICE TEST`) hamda Snake litsenziya (`GitHub qayta tarqatish ochiq`) va `21` unused PNG / `8192`-baytlik fayl gigiyenasi qayd etildi

### 8.5-BOSQICH: Professional Project Cleanup & Pre-Export Preparation
- [x] **8.5.1-BOSQICH: Unused Asset Cleanup (`Yakunlandi — Avtomatik/OpenGL Verifikatsiya EXIT:0; F5 Kutilmoqda`):**
  - Pre-cleanup to‘liq backup (`D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_851_20261203_201656`, `1,768` fayl, `36,412,263` B, `0` SHA-256 nomuvofiqlik), real `user://progress.cfg` himoyasi, `ResourceLoader` + `.gd`/`.tscn`/`.tres`/`.import` + decoded `RGBA8` piksel dublikat auditi (`OMEGA-X` `4` guruh / `11` faol dublikat kadr himoyalandi)
  - **`30` ta `CONFIRMED_UNUSED` PNG** (`21` eski/placeholder + `9` unused `assets/tilesets/neon_city/*.png` atlas manbasi; `6` ta faol `IndustrialTile_02/55/56/57/74/75` saqlandi) va `30` `.png.import` sidecari tashqi arxivga (`D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657`, `240,976` B) ko‘chirildi: **`178 -> 148` PNG** (`604,401 -> 392,299` B diskda, `34.26 -> 15.26 MiB` decoded `RGBA8`)
  - [ASSET_CLEANUP_MANIFEST.md](ASSET_CLEANUP_MANIFEST.md), [PRE_CLEANUP_BACKUP_REPORT.md](PRE_CLEANUP_BACKUP_REPORT.md), [ASSET_RESTORE_GUIDE.md](ASSET_RESTORE_GUIDE.md), [UNUSED_ASSET_CLEANUP_REPORT.md](UNUSED_ASSET_CLEANUP_REPORT.md), `verify_unused_asset_cleanup_851.gd` (`15/15`, `1003/1003` assert `PASS`), `12` OpenGL skrinshot pariteti, `24/24` skript, `35/35` sahna, `24/24` benchmark, `50/50` + `300/300` UI matritsasi
- [x] **8.5.2-BOSQICH: Dead Code & Debug Cleanup (`Yakunlandi — Avtomatik/OpenGL Verifikatsiya EXIT:0; F5 Kutilmoqda`):**
  - Pre-cleanup snapshot (`D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_852_20261204_212313`, `1,766` fayl, `39,842,643` B, `0` SHA-256 nomuvofiqlik, real `%APPDATA%\...\progress.cfg` himoyalangan)
  - Barcha `46` GDScript (`410,656 -> 410,623` B, `12,448 -> 12,447` qator), `27` `_`-parametr, `3/3` himoyalangan `push_error()` va `0` `print()`/`assert()` tekshirildi; haqiqiy o‘lik private o‘zgaruvchi `_last_back_msec` ([mobile_input_manager.gd](scripts/autoload/mobile_input_manager.gd)) olib tashlandi; git-tracked `8,192`-baytlik terminal diff-stat fayli (`U+F022`, `SHA-256: 47B7A75D...`) va `169` ta eskirgan `scratch/` konsol logi (`46,817` B) tashqi arxivga (`D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REMOVED_FILES_852_20261204_212905`, jami `170` fayl / `55,009` B) ko‘chirildi
  - Godot `--headless --import` sandbox ichida `os_windows.cpp:2502` (`get_system_dir`) da `SIGSEGV (-1073741819)` berishi aniqlandi, real Windows muhitida fresh `--import` **`EXIT=0` (`228` qadam, `460` `.imported` fayl)** bilan muvaffaqiyatli o‘tishi isbotlandi; nested Git (`160000` gitlink + embedded `.git`) read-only qayd etildi (`8.5.3` uchun)
  - [DEAD_CODE_DEBUG_CLEANUP_REPORT.md](DEAD_CODE_DEBUG_CLEANUP_REPORT.md), [CODE_CLEANUP_MANIFEST.md](CODE_CLEANUP_MANIFEST.md), [DEVELOPMENT_TEST_INVENTORY.md](DEVELOPMENT_TEST_INVENTORY.md), [PRE_EXPORT_EXCLUSION_CANDIDATES.md](PRE_EXPORT_EXCLUSION_CANDIDATES.md), `verify_dead_code_debug_cleanup_852.gd` (`15/15`, `191/191 PASS`), `25` regressiya skripti, `35/35` sahna, `24/24` benchmark, `50/50` + `300/300` UI matritsasi va `stress_852` (`0` orphan) bajarildi
- [x] **8.5.3-BOSQICH: License & Repository Cleanup (`Yakunlandi — Avtomatik/Clean-Clone Verifikatsiya EXIT:0; F5 Kutilmoqda`):**
  - Pre-cleanup snapshot + verify qilingan Git bundlelar (`CYBER_RUNNER_PRE_CLEANUP_853_20261204_215308`, `1,628` fayl, `40,534,595` B), tashqi nested `.git` arxivi (`CYBER_RUNNER_OUTER_GIT_ARCHIVE_853_20261204_215908`, `28` fayl, `29,557` B) va `7` ta Snake WAV arxivi (`CYBER_RUNNER_REPLACED_AUDIO_853_20261204_215543`, `134,036` B)
  - `7` ta `Snake / F8 Studios` Plasma Pistol / Shared WAV **CC0 Kenney** hosilalari (`44.1 kHz` mono 16-bit PCM WAV, `127,426` B, `0` clipping) bilan almashtirildi ([credits_menu.tscn](scenes/ui/credits_menu.tscn), [ASSET_CREDITS.md](ASSET_CREDITS.md)); endi barcha `78` ta WAV (`2,434,292` B) **100% CC0**
  - `D:\Tizim\Cyber Runner\cyberrunner` yagona kanonik Git repository (`HEAD 37aa5e3`, `origin/main`) sifatida konsolidatsiya qilindi; [.gitignore](.gitignore) build/keystore/secret/log qoidalari bilan kengaytirildi (`SECRET_HITS=0`); `clean_clone_853` fresh `--import` **`EXIT=0` (`460` `.imported`)** + `verify_final_gameplay_838.gd` **`241/241 PASS`**; `848` izolyatsiyada `3/3` **`804/804 PASS`**
  - [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md), [ASSET_LICENSE_MANIFEST.md](ASSET_LICENSE_MANIFEST.md), [AUDIO_REPLACEMENT_REPORT.md](AUDIO_REPLACEMENT_REPORT.md), [GIT_REPOSITORY_AUDIT.md](GIT_REPOSITORY_AUDIT.md), [GIT_MIGRATION_RECOVERY_GUIDE.md](GIT_MIGRATION_RECOVERY_GUIDE.md), [LICENSE_REPOSITORY_CLEANUP_REPORT.md](LICENSE_REPOSITORY_CLEANUP_REPORT.md) yaratildi; `verify_license_repository_cleanup_853.gd` (`13/13`, `433/433` assert), `26/26` skript, `35/35` sahna, `24`-combo va `50/300` Safe Area `PASS` (*Public GitHub Source: `NOT READY` [CraftPix]; Private Repo: `READY`; Android Binary: `CONDITIONALLY READY`; Real Device: `PENDING DEVICE TEST`*)
- [x] **8.5.4-BOSQICH: Export Resource Filtering (`Yakunlandi — Avtomatik/Staging/PCK Verifikatsiya EXIT:0`):**
  - Pre-filtering snapshot (`CYBER_RUNNER_PRE_FILTERING_854_20261204_234439`, `1,936` fayl / `28,212,596` B inside project, `MISMATCH=0`, real `user://progress.cfg` himoyalangan)
  - To‘liq inventar + dinamik bog‘liqlik grafi (`analyze_export_854.gd`: `319` statik, `315` dinamik, `76` `AudioRegistry` ID, `0` `.gd -> .md` o‘qish) va [EXPORT_RESOURCE_MANIFEST.csv](EXPORT_RESOURCE_MANIFEST.csv), [EXPORT_REQUIRED_FILES.txt](EXPORT_REQUIRED_FILES.txt), [EXPORT_EXCLUDED_FILES.txt](EXPORT_EXCLUDED_FILES.txt), [EXPORT_LICENSE_FILES.txt](EXPORT_LICENSE_FILES.txt), [EXPORT_DYNAMIC_RESOURCES.txt](EXPORT_DYNAMIC_RESOURCES.txt) yaratildi
  - Godot Engine `Engine.get_license_text()` & `Engine.get_copyright_info()` (`102` komponent) dan haqiqiy [licenses/GODOT_LICENSE.txt](licenses/GODOT_LICENSE.txt), [licenses/CC_BY_4_0.txt](licenses/CC_BY_4_0.txt), [licenses/THIRD_PARTY_NOTICES.txt](licenses/THIRD_PARTY_NOTICES.txt) (`107,280 B`) hamda [ANDROID_EXPORT_FILTER_BLUEPRINT.md](ANDROID_EXPORT_FILTER_BLUEPRINT.md) (`export_filter=0`, `include_filter="licenses/*.txt"`, to‘qnashuvsiz `exclude_filter`), [EXPORT_SIZE_ESTIMATION.md](EXPORT_SIZE_ESTIMATION.md), [EXPORT_VALIDATION_GUIDE.md](EXPORT_VALIDATION_GUIDE.md), [EXPORT_RESOURCE_FILTERING_REPORT.md](EXPORT_RESOURCE_FILTERING_REPORT.md) yaratildi
  - Izolyatsiyalangan staging (`CYBER_RUNNER_EXPORT_SIMULATION_854_20261204_235200`) fresh `--import` (`460` `.imported`, `EXIT=0`), runtime tekshiruv (`148` PNG, `78` WAV, `3` OGG, `35` sahna, `3` lic, `0` md) va vaqtinchalik staging `.pck` (`644` yozuv, `10,165,276 B`, `lic=3`, `md=0`, `git_or_keep=0`) muvaffaqiyatli o‘tdi; `verify_export_resource_filtering_854.gd` (`16/16`, `699/699` PASS), `27/27` skript (`848: 804/804`), `35/35` sahna, `24`-kombo va `50/300` Safe Area `PASS` (*production `export_presets.cfg` yaratilmadi*)
- [x] **8.5.5-BOSQICH: Post-Cleanup Regression Testing (`Yakunlandi — To‘liq Integratsion & PCK Verifikatsiya EXIT:0; F5 Kutilmoqda`):**
  - Pre-export snapshot (`CYBER_RUNNER_PRE_EXPORT_855_20261205_000645`, `1,948` fayl / `29,119,482 B` inside project, `2,184` total, `MISMATCH=0`, `MISSING=0`, real `user://progress.cfg` [`4F99E602...`] himoyalangan)
  - Read-only Android toolchain & Git auditi (`4.7.2.stable.mono`, `.cs/.csproj/.sln = 0`, `ANDROID_HOME`/`JAVA_HOME`/`adb`/`export_templates` o‘rnatilmagan, `export_presets.cfg=False`, kanonik Git `cyberrunner/` `HEAD 37aa5e3`, `OUTER_DOTGIT=False`, `git fsck` toza)
  - Haqiqiy full-source filtr sinovi (`CYBER_RUNNER_FILTER_TEST_855_20261205_000919`): **`LOW-855-1`** regressiyasi (CSV importer `9` `.translation` / `+919,096 B`) topildi va `*.translation, EXPORT_*` bilan tuzatildi; `final_855.pck` (`10,165,276 B`, `644` yozuv, `trans=0`, `md=0`) + manba-fayllarsiz standalone `.pck` runtime (`33/33`, `sfx_resolved=60`, `EXIT=0`) tasdiqlandi
  - `verify_post_cleanup_regression_855.gd` (`20/20`, `186/186` PASS, `0` orphan — dastlab `_g13` `score_value` -> `score_reward` tuzatildi), `28/28` regressiya skripti, `35/35` sahna, `24`-combo benchmark, `50/300` Safe Area, `13` OpenGL `1280×720` skrinshot, `6` OpenGL render benchmark (`969.7–1484.9 FPS`) va `2`-siklli stress test (`81.77 -> 81.91 MB`, `0` orphan) o‘tdi
  - [PRE_EXPORT_BACKUP_REPORT.md](PRE_EXPORT_BACKUP_REPORT.md), [ANDROID_TOOLCHAIN_PREPARATION.md](ANDROID_TOOLCHAIN_PREPARATION.md), [FINAL_EXPORT_RESOURCE_VALIDATION.md](FINAL_EXPORT_RESOURCE_VALIDATION.md), [FINAL_PROJECT_CLEANUP_REPORT.md](FINAL_PROJECT_CLEANUP_REPORT.md), [POST_CLEANUP_REGRESSION_REPORT.md](POST_CLEANUP_REGRESSION_REPORT.md) yaratildi va barcha `EXPORT_*` manifestlari yangilandi

### Keyingi Bosqichlar (Reja)
- [x] **9.1-BOSQICH: Professional Android Toolchain Setup (`Yakunlandi — Standard + JDK 17 + Android SDK + Export Templates + 29/29 Regressiya PASS`):**
  - Pre-toolchain snapshot (`CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209`, `1,973` fayl / `30,074,101 B`, `MISMATCH=0`, `editor_settings-4.7.tres`, `env_vars_before_911.json`, real `progress.cfg` himoyalangan); mavjud Godot Mono (`D:\Tizim\Gadot\...`) saqlandi
  - `Godot v4.7.2-stable` Standard (`D:\DevelopmentTools\Godot\4.7.2-standard\`, `SHA-512` mos, `4.7.2.stable.official.ed1daf0bf`), Eclipse Adoptium Temurin OpenJDK `17.0.21.1+2` (`D:\DevelopmentTools\Java\jdk-17.0.21.1+2\`, `SHA-256` mos), Android Command-line Tools `22.0` + `platform-tools` (`37.0.3` / `adb`), `build-tools;35.0.1`, `platforms;android-35`, `cmake;3.10.2.4988404`, `ndk;28.1.13356709` (`D:\DevelopmentTools\Android\Sdk\`, `LICENSES_EXIT=0`) va `4.7.2.stable` Standard Export Templates (`%APPDATA%\Godot\export_templates\4.7.2.stable\`, `android_debug.apk` / `android_release.apk` / `android_source.zip`, `SHA-512` mos) o‘rnatildi
  - User `JAVA_HOME`, `ANDROID_HOME`, `ANDROID_SDK_ROOT`, `PATH` va `editor_settings-4.7.tres` (`java_sdk_path`, `android_sdk_path`) sozlandi; [project.godot](project.godot) dan foydalanilmayotgan `[dotnet]` metadatasi olib tashlandi; [licenses/THIRD_PARTY_NOTICES.txt](licenses/THIRD_PARTY_NOTICES.txt) ga Standard Android template `AndroidX`/`Kotlin` notices qo‘shildi
  - Godot Standard ostida `verify_android_toolchain_911.gd` (`47/47`), `29/29` skript, `35/35` sahna, `24/24` benchmark, `50/300` Safe Area va izolyatsiyalangan Android preset `.pck` (`10,165,276 B`, `STANDALONE_STD_PCK_EXIT=0`, `33/33`, `sfx=60`) o‘tdi (*`ADB`: `NO_DEVICE_CONNECTED`; production `export_presets.cfg` va APK/AAB yaratilmadi — `9.2` kutilmoqda*)
  - [ANDROID_TOOLCHAIN_SETUP_REPORT.md](ANDROID_TOOLCHAIN_SETUP_REPORT.md), [ANDROID_TOOLCHAIN_VERIFICATION.md](ANDROID_TOOLCHAIN_VERIFICATION.md), [GODOT_STANDARD_COMPATIBILITY_REPORT.md](GODOT_STANDARD_COMPATIBILITY_REPORT.md), [ANDROID_ENVIRONMENT_RECOVERY_GUIDE.md](ANDROID_ENVIRONMENT_RECOVERY_GUIDE.md) yaratildi
- [x] **9.2-BOSQICH: Android Export Configuration (`Yakunlandi — export_presets.cfg BOM-siz UTF-8 + ARM64 + Debug Keystore + PCK & 30/30 Regressiya PASS`):**
  - Incremental backup (`CYBER_RUNNER_INCREMENTAL_921_20261206_214632`, `12` fayl / `907,481 B`), tashqi build katalogi (`D:\Tizim\Cyber Runner_Builds\Android\`) va repo tashqarisidagi PKCS12 `debug.keystore` (`2,666 B`, `RSA 2048`) yaratildi
  - Production [export_presets.cfg](export_presets.cfg) (`Android Debug ARM64`, BOM-siz UTF-8 `5B 70 72`, `com.oripov.cyberrunner`, `1.0.0`/`1`, `arm64-v8a=true`, `use_gradle_build=false`, `app_category=2`, `19` permission `false`, `edge_to_edge=true`, `immersive_mode=true`, `exclude_filter` + `licenses/*.txt`, bo‘sh keystore/credentials) tuzildi
  - Godot `4.7.2` Standard `--export-pack "Android Debug ARM64"` (`10,167,036 B`, `644` entry, `0` leak, yangilangan `THIRD_PARTY_NOTICES.txt` `93,664 B` `SHA-256` mos) + standalone runtime (`33/33`, `sfx=60`, `EXIT=0`) va vaqtinchalik `.pck` tozalash o‘tdi
  - `verify_android_export_configuration_921.gd` (`14/14`, `105/105` PASS), **`30/30` regressiya skripti**, **`35/35` sahna**, **`24/24` benchmark**, **`50/50` + `300/300` Safe Area** `PASS`; ARM64 APK hajm taxmini (`Debug ~37.9–39.6 MiB`, `Release ~33.7–35.3 MiB`) hisoblandi
  - [ANDROID_EXPORT_CONFIGURATION_REPORT.md](ANDROID_EXPORT_CONFIGURATION_REPORT.md), [ANDROID_EXPORT_PRESET_VERIFICATION.md](ANDROID_EXPORT_PRESET_VERIFICATION.md), [ANDROID_APK_SIZE_ESTIMATION.md](ANDROID_APK_SIZE_ESTIMATION.md), [ANDROID_DEBUG_SIGNING_GUIDE.md](ANDROID_DEBUG_SIGNING_GUIDE.md) yaratildi (*production APK/AAB va `9.3` boshlanmadi*)
- [x] **9.3-BOSQICH: Application Icon, Splash & Final App Identity (`Yakunlandi — Cyborg Helmet Brending, Monochrome Icon, Boot Splash, PCK & 31/31 Regressiya PASS`):**
  - Incremental backup (`CYBER_RUNNER_INCREMENTAL_931_20261206_220415`, `15` fayl / `941,400 B`) yaratildi; original `100%` geometrik *Cyborg Helmet* vektor manba (`app_icon_master.svg`) hamda `app_icon.png` (`512×512`), `adaptive_foreground/background/monochrome.png` (`432×432`) va `boot_splash.png` (`1280×720`) `assets/branding/` ichiga yaratildi (`6` fayl / `311,690 B`)
  - [project.godot](project.godot) (`config/version="1.0.0"`, `config/icon`, `boot_splash/*` `#080B19` + `Keep`) va [export_presets.cfg](export_presets.cfg) (`launcher_icons/*`, `adaptive_monochrome_432x432`, `app_icon_master.svg` excluded) yangilandi; `icon.svg` diskda saqlandi; desktop/scripted preview renders (`scratch/branding_previews_931/`) yaratildi va vizual tekshirildi
  - `--export-pack "Android Debug ARM64"` (`10,558,800 B` = `10.07 MiB`, `655` entry, `0` leak) + standalone runtime (`33/33`) + desktop OpenGL render (`1280×720`, `EXIT=0`) va **`31/31` regressiya skripti (`verify_application_identity_931.gd` `16/16` PASS)**, `35/35` sahna, `24/24` benchmark, `50/300` Safe Area o‘tdi (*real APK `9.4` ga va real Android launcher/splash sinovi `9.5` ga qoldirildi*)
  - [APPLICATION_IDENTITY_REPORT.md](APPLICATION_IDENTITY_REPORT.md), [BRANDING_DESIGN_GUIDE.md](BRANDING_DESIGN_GUIDE.md) va [ANDROID_ICON_VERIFICATION.md](ANDROID_ICON_VERIFICATION.md) yaratildi
- [x] **9.4-BOSQICH: First Debug APK Build (`Yakunlandi — CYBER_RUNNER_v1.0.0_arm64_debug.apk [38,869,336 B / 37.07 MiB] + apksigner + aapt2 + 16 KB ELF + 32/32 Regressiya PASS`):**
  - Incremental backup (`CYBER_RUNNER_INCREMENTAL_941_20261206_223752`, `11` fayl / `146,778 B`), `Main Menu` versiya mosligi ([main_menu.tscn](scenes/ui/main_menu.tscn) / [main_menu.gd](scripts/ui/main_menu.gd) -> `v1.0.0`) va `Audio Reference` `646` vs `644` auditi (`2` ta hidden `desktop.ini`, `0` yo‘qolgan fayl) bajarildi
  - 1-build urinishida `ETC2/ASTC` preflight xatosi (`BUILD_EXIT=1`) qayd etildi va [project.godot](project.godot) ga `textures/vram_compression/import_etc2_astc=true` qo‘shilgach (`lossless` `compress/mode=0` saqlandi) `2`-build toza `BUILD_EXIT=0` (`13.19 s`) bilan `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.0_arm64_debug.apk` (`38,869,336 B` / `38.87 MB` / `37.07 MiB`, `755` yozuv, `SHA-256: A05DC325...`) yaratildi
  - `apksigner verify` `EXIT=0` (`v2+v3`), `aapt2 dump` (`com.oripov.cyberrunner`, `minSdk=24`, `targetSdk=36`, `0` `uses-permission`, `arm64-v8a`), `zipalign -c -P 16` `EXIT=0`, NDK `llvm-readelf` (`libc++_shared.so` & `libgodot_android.so` `0x4000` `16 KB` `PT_LOAD`), `3` litsenziya SHA-256 mos (`GODOT_LICENSE`, `CC_BY_4_0`, `THIRD_PARTY_NOTICES`), `0` excluded leak, `verify_first_debug_apk_941.ps1` (`14/14`, `49/49` PASS), **`32/32` regressiya skripti (`844` deterministic seed)**, `35/35` sahna, `24/24` benchmark va `50/300` Safe Area `PASS` (*real qurilma sinovi `9.5` ga, Release APK/AAB `9.7` ga qoldirildi*)
  - [FIRST_DEBUG_APK_BUILD_REPORT.md](FIRST_DEBUG_APK_BUILD_REPORT.md), [ANDROID_APK_VERIFICATION_REPORT.md](ANDROID_APK_VERIFICATION_REPORT.md), [ACTUAL_APK_SIZE_REPORT.md](ACTUAL_APK_SIZE_REPORT.md), [DEBUG_APK_INSTALLATION_GUIDE.md](DEBUG_APK_INSTALLATION_GUIDE.md) yaratildi
- [x] **9.5–9.6-BOSQICH: Real Device UX Audit & Mobile Controls UX + Uzbek Localization (`9.6 Yakunlandi — Katta Ergonomik Touch Tugmalar + To‘liq O‘zbekcha UI + 32/32 Regressiya PASS; Yangi APK Qayta Qurilmadi`):**
  - Xiaomi Redmi Note 11 (`2201117TG`, Android `13`, `20:9` + `93 px` notch) real o‘rnatish va startup (`Cold 3,647 ms / 1,436 ms`, `Adreno 610 OpenGL ES 3.2`) sinovidan so‘ng aniqlangan kichik mobil tugmalar muammosi `9.6` da hal qilindi
  - `VirtualJoystick` (`150×150 -> 188×188 px`, `max_radius 56 -> 74`, `deadzone 0.2 -> 0.15`, `hit_margin=20 px`), Action tugmalar (`OTISH 104×104`, `SAKRA 100×100`, `TEZLAN 88×88`, `KESISH 88×88`, `QAYTA 80×80`, `PAUZA 76×72`, `hit_margin=8–10 px`) va default `touch_scale = 1.15` ([settings_manager.gd](scripts/autoload/settings_manager.gd)) yangilandi
  - Barcha foydalanuvchiga ko‘rinadigan UI matnlari (`MainMenu`, `LevelSelect`, `SettingsMenu`, `CreditsMenu`, `PauseMenu`, `CombatHUD`, `Plazma To‘pponcha`, `OMEGA-X` `1–3` faza, daraja bannerlari, `O‘YIN TUGADI` / `G‘ALABA`) o‘zbekchalashtirildi; gameplay balans, physics, AI, audio va APK pipeline o‘zgarmadi
- [x] **9.7-BOSQICH: Professional Release APK Build (`Yakunlandi — CYBER_RUNNER_v1.0.1_arm64_release.apk [37,058,425 B / 35.34 MiB] + RSA 4096 Release Keystore + 41/41 & 32/32 Regressiya PASS; Real Release Device Test = PENDING`):**
  - Incremental backup (`CYBER_RUNNER_INCREMENTAL_971_20261207_202943`, `7` fayl / `92,820 B`) va repodan tashqarida shaxsiy PKCS12 release keystore (`D:\DevelopmentTools\SigningKeys\CYBER_RUNNER\cyber_runner_release.jks`, `RSA 4096-bit`, `SHA256withRSA`, `50 yil`, alias `cyber_runner_release`, parolsiz [export_presets.cfg](export_presets.cfg) + [.gitignore](.gitignore) `*.dpapi`) yaratildi
  - Alohida `[preset.1]` (**`Android Release ARM64`**, `version/name="1.0.1"`, `version/code=3`, `com.oripov.cyberrunner`) orqali `--export-release` bilan **`BUILD_EXIT=0` (`11 s`)** da [CYBER_RUNNER_v1.0.1_arm64_release.apk](file:///D:/Tizim/Cyber%20Runner_Builds/Android/CYBER_RUNNER_v1.0.1_arm64_release.apk) (`37,058,425 B` / `35.34 MiB`, Debug `v1.0.1` ga nisbatan `-1.81 MB` / `-4.66%`, `SHA-256: 002AC77D...`) qurildi
  - `apksigner` `EXIT=0` (`v2+v3`, release cert `6e0b563a...`), `aapt2` (`debuggable` o‘chirilgan, `profileable enabled=true`, `minSdk=24`, `targetSdk=36`, `0` permission, `arm64-v8a`), `zipalign -P 16` + `16 KB` ELF `PT_LOAD`, `3/3` litsenziya `SHA-256` mos, `missing_in_release=0`, `verify_release_apk_971.ps1` (**`41/41 PASS`**), **`32/32` regressiya skripti** (`33/33` jami), `35/35` sahna, `24/24` benchmark, `50/300` Safe Area `PASS`
  - [PROFESSIONAL_RELEASE_APK_REPORT.md](PROFESSIONAL_RELEASE_APK_REPORT.md), [RELEASE_APK_VERIFICATION_REPORT.md](RELEASE_APK_VERIFICATION_REPORT.md), [RELEASE_SIGNING_RECOVERY_GUIDE.md](RELEASE_SIGNING_RECOVERY_GUIDE.md), [FINAL_APK_SIZE_REPORT.md](FINAL_APK_SIZE_REPORT.md), [RELEASE_INSTALLATION_GUIDE.md](RELEASE_INSTALLATION_GUIDE.md), [RELEASE_CHANGELOG.md](RELEASE_CHANGELOG.md) yaratildi (*AAB / Google Play = `10-BOSQICH`; Public GitHub Source = `NOT READY`; Real Release Device Test = `PENDING`*)
- [x] **10-BOSQICH: Final Release & Project Delivery (`10.2–10.5, 10.7, 10.9–10.10 COMPLETE`; `10.1` Real Release Device Validation = `PENDING`; `10.6` Public GitHub = `NOT READY`; `10.8` Google Play `AAB` = `OPTIONAL / PENDING`; `8.2.5–8.2.7` = `DEFERRED`):**
  - **1–10-bosqichlar yakuniy holati:**
    - `1–7`, `8.1–8.1.9`, `8.2.1–8.2.4`, `8.3.1–8.3.8`, `8.4.1–8.4.8`, `8.5.1–8.5.5`, `9.1–9.4`, `9.6`, `9.7`, `10.2–10.5`, `10.7`, `10.9–10.10`: **`COMPLETE`**
    - `8.2.5–8.2.7` (`Ambience`, `UI Audio`, `Final Audio Polish`): **`DEFERRED`**
    - `9.5` & `9.6.1` (Redmi Note 11 Debug `v1.0.0` / `v1.0.1` foydalanuvchi amaliy sinovi & `progress.cfg` saqlangan, biroq `v1.0.1` instrumental FPS/PSS/thermal yo‘q): **`PARTIAL`**
    - `10.1` (Haqiqiy Android qurilmada Release APK `v1.0.1` `code=3` sinovi): **`PENDING`** (`progress.cfg` `66 B` xavfsiz read-only zaxiralangan; avtomatik uninstall qilinmadi)
    - `10.6` (`Private GitHub Repo = READY`; `Public GitHub Source = NOT READY` — `oripovabduqodir/cyberrunner` hozir `HTTP 200` Public & `37aa5e3` tarixida `61` CraftPix PNG bor -> Private qilish tavsiya etiladi)
    - `10.8` (Google Play `AAB` & Store): **`OPTIONAL / PENDING`**
  - Yaratilgan yakuniy hujjatlar va to‘plam: [README.md](README.md), [FINAL_PROJECT_REPORT.md](FINAL_PROJECT_REPORT.md), [USER_GUIDE_UZ.md](USER_GUIDE_UZ.md), [TECHNICAL_DOCUMENTATION.md](TECHNICAL_DOCUMENTATION.md), [GAME_DESIGN_DOCUMENT.md](GAME_DESIGN_DOCUMENT.md), [FINAL_TEST_REPORT.md](FINAL_TEST_REPORT.md), [FINAL_RELEASE_CHECKLIST.md](FINAL_RELEASE_CHECKLIST.md), [PROJECT_DELIVERY_REPORT.md](PROJECT_DELIVERY_REPORT.md), `screenshots/` (`13` curated rasm + `.gdignore`) va `D:\Tizim\Cyber Runner_Builds\Final_Release\` (`21` fayl, Release APK `SHA-256: 002AC77D...` 100% mos)

## 8.2-BOSQICH: Audio, Eksport va Yakuniy Release
- [ ] Cyberpunk audio va SFX integratsiyasi
- [ ] Yengil neon shaderlar va zarracha effektlari
- [ ] Mobil unumdorlikni profillash va optimizatsiya
- [ ] Android (APK/AAB) va Windows eksport sozlamalari
