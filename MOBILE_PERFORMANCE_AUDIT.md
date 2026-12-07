# MOBILE_PERFORMANCE_AUDIT.md — 8.4.1-BOSQICH Mobil Unumdorlik Auditi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Renderer:** `Godot Engine v4.7.2.stable.mono`, `gl_compatibility` (`1280×720`, `canvas_items` / `expand`)  
**Bosqich:** `8.4.1 — Professional Mobile Performance Audit & Analysis`  
**Holat:** **AUDIT YAKUNLANDI (0 gameplay/grafik/audio o‘zgarishi kiritildi; `53/53` diagnostika assert `PASS`; `8.4.2` boshlanishi uchun foydalanuvchi tasdig‘i kutilmoqda).**

---

## 1. Executive Summary
- **Umumiy baho:** Loyiha arxitekturasi mobil (`gl_compatibility`, `CPUParticles2D`, `Object Pooling`, `Nearest` filtrlash, `1280×720` `canvas_items/expand`) uchun yaxshi asosga ega.
- **Eng muhim o‘lchangan GPU topilmasi (`[HIGH-841-1]`):** Desktop OpenGL Compatibility (`NVIDIA RTX 3050`, `probe_gpu_841.gd`) sinovida `neon_city.tscn` sahnasi **`247` draw call** berdi, holbuki `secret_laboratory.tscn` (`32` draw call) va `final_battle.tscn` (`27` draw call) bundan **~7.7–9.1× kam** draw call ishlatadi. Sababi: `neon_city.tscn` da **`15` ta alohida `TileSetAtlasSource`** (`ts_src=15`) va ko‘p alohida `Sprite2D` (`47`) batchingni bo‘lib yubormoqda.
- **Eng muhim CPU/Memory topilmalari:**
  - `neon_city.tscn` sovuq yuklanishi headless rejimda **`1594.81 ms`** (`SecretLab 538.36 ms`, `FinalBattle 675.29 ms`, `MainMenu 313.72 ms`).
  - `assets/` ichida **`21` ta** foydalanilmayotgan eski/placeholder PNG fayli mavjud (jumladan eng katta `1440×720` fonlar), barcha `177` ta PNG `compress/mode=0` da saqlangan (~`34.18 MB` nazariy `RGBA8` xotira).
  - Desktop `Godot_v4.7.2-stable_mono` da `project/assembly_name="cyberrunner"` qolgan bo‘lsa-da, barcha `46` ta skript GDScript; Android APK uchun Standard vs Mono eksport qarori `8.4`/`9` dan oldin tasdiqlanishi kerak.
  - Real Android qurilma (GPU fill-rate, thermal throttling, batareya, notch/cutout, background/call lifecycle) hozircha **`PENDING DEVICE TEST`**.

---

## 2. Test Environment
- **OS:** `Microsoft Windows 11 Pro 10.0.26300` (`64-bit`)
- **CPU:** `11th Gen Intel(R) Core(TM) i7-11600H @ 2.90GHz` (`12` logical threads)
- **RAM:** `15.74 GB` (`16,122.8 MB`)
- **GPU (Rendered testda):** `NVIDIA GeForce RTX 3050 Laptop GPU` (`4095 MB VRAM`, OpenGL `3.3.0 NVIDIA 610.91` Compatibility)
- **Godot Executable:** `Godot_v4.7.2-stable_mono_win64_console.exe` (`4.7.2-stable (official)`)
- **Rejimlar:** Headless (`DisplayServerDummy`) 24-kombinatsiyali CPU/Memory benchmark + alohida 4-sahnali Rendered Windows OpenGL GPU/DrawCall probi.

---

## 3. Benchmark Methodology
- Skriptlar: `probe_mobile_performance_841.gd` (`4` sahna × `3` VFX [`0, 1, 2`] × `2` FPS limit [`30, 60`] = **`24` kombinatsiya**) va `verify_mobile_audit_841.gd` (`53` assert).
- Har bir kombinatsiyada: toza sahna yuklash -> `0.35 s` warm-up -> `1.05 s` measurement window (`32–64` kadr, `avg/med/p95/p99/max` frame time, `phys_ms`, `proc_ms`, `nodes`, `objs`, `res`, `orphans`, `peak_mb`). *(Eslatma: `20 s × 3` takror o‘rniga xavfsiz timeout ichida `24` kombinatsiyani qoplash uchun `0.35 s + 1.05 s` oynadan foydalanildi va bu hujjatda ochiq ko‘rsatildi).*
- Headless `peak_mb` (`MEMORY_STATIC`) **Android umumiy RAM sarfi emas**; real Android RSS + VRAM faqat qurilmada o‘lchanadi.

---

## 4. Project Configuration Audit ([project.godot](project.godot))

| Parametr | Amaldagi Qiymat | Android Mosligi | Xavf / Izoh | 8.4 Tavsiyasi |
|---|---|---|---|---|
| Godot Version | `4.7.2.stable.mono` (`features: 4.7, GL Compatibility`) | Mos (Mono APK og‘irroq) | `46` GDScript skript, C# yo‘q; `assembly_name="cyberrunner"` | Standard vs Mono eksport talabini aniqlash |
| Rendering Method (Desktop/Mobile) | `"gl_compatibility"` / `"gl_compatibility"` | Yuqori moslik (OpenGL ES 3.0) | Past; saqlanadi | Saqlash (`renderer` o‘zgarmaydi) |
| Renderer Driver (Windows) | `d3d12` (`rendering_device/driver.windows`) | N/A (Android da OpenGL ES) | Yo‘q | Saqlash |
| Viewport & Stretch | `1280×720`, `canvas_items`, `expand` | Juda yaxshi (`16:9`–`20:9`) | Yon hududlar kengayganda camera/HUD cheti tekshirilishi kerak | `8.4.6` da notch/cutout bilan tekshirish |
| Orientation | Belgilanmagan (default landscape `1280×720`) | Mobil uchun `sensor_landscape` kerak | `9`-eksportda portraitga aylanib qolish xavfi | `8.4.6` / `9` da landscape qulflash |
| Texture Filtering | `default_texture_filter=0` (`Nearest`) | Piksel-art uchun ideal | Yo‘q | Saqlash |
| Physics Tick Rate / Max Steps | `60 Hz` (default), `8` (default), Interpolation `false` (default) | Mos | `60 Hz` saqlanadi; past FPS da interpolation yo‘q | `8.4.3` da AI/raycast yukini tushirish |
| VSync / FPS Limit | Engine default VSync; `SettingsManager.fps_limit` (`0/30/60`, default `60`) | Mos | `60 FPS` past-end qurilmada issiqlik berishi mumkin | `8.4.7` da Low profil `30 FPS` taklifi |
| Anti-Aliasing | Default (2D MSAA o‘chiq) | Mobil uchun yaxshi | Yo‘q | Saqlash |
| Default Clear Color | Engine default (`0.3, 0.3, 0.3, 1.0`) | Mos (Parallax yopadi) | Yo‘q | Ixtiyoriy to‘q rang |
| Audio Config | `default_bus_layout.tres` (`5` bus + `MasterLimiter`) | Mos | `8.4.4` da mobile voice cap profili | `8.4.4` da tekshirish |
| Input Emulation / Mobile | `emulate_touch_from_mouse` default (`false`); `MobileInputManager` | Touch tugmalar ishlaydi | Desktop `Mobile Preview` vs haqiqiy touch | `8.4.6` da real qurilma sinovi |
| Autoloads | `5` ta (`SettingsManager`, `AudioManager`, `SceneTransition`, `LevelProgressManager`, `MobileInputManager`) | Mos | Yangi autoload qo‘shilmaydi | `5` ta saqlash |

---

## 5. CPU Performance Audit
Kod tahlilida aniqlangan asosiy per-frame va tez-tez chaqiriladigan CPU nuqtalar:
- **`aim_assist.gd:23, 83` (`_process`, `get_tree().get_nodes_in_group(&"enemies")`):** Har kadrda `auto_aim` yoqilgan bo‘lsa guruh ro‘yxatini qidirish va masofa hisoblash ehtimoli (`8.4.3` da cache/interval optimallashtirish mumkin).
- **`audio_manager.gd:700` (`_get_spatial_reference_pos`):** Har 2D SFX ijrosida `get_nodes_in_group(&"player")` chaqiriladi (`8.4.4` da Player ref keshlash mumkin).
- **`enemy_base.gd:90`, `patrol_robot.gd`, `elite_robot.gd:58`, `attack_drone.gd:76`, `security_turret.gd`:** Har physics kadrda (`60 Hz`) dushman AI `_physics_process` + `FloorCheckRay`/`WallCheckRay`/`PhysicsRayQueryParameters2D` ishlaydi (`8.4.3` da uzoq/off-screen dushmanlar uchun throttling baholanadi).
- **`projectile.gd:107, 117` (`_physics_process`):** Faol o‘qlar har tickda swept raycast (`PhysicsRayQueryParameters2D.create`) bajaradi (`pool` orqali node yaratish oldi olingan).
- **`omega_x.gd:246`, `game_feel_manager.gd:150, 160` (`_physics_process`, `_process`):** Boss jangi va VFX boshqaruvi (`game_feel_manager` hitstop/shake/ghost/burst ni bitta menejerda yig‘adi).
- **`neon_city.gd:106`, `pickup.gd:33`, `toxic_liquid.gd:35`, `cyber_background.gd:30`, `crosshair.gd:23` (`_process`):** Doimiy vizual tebranish/animatsiya; mobil da yengil, ammo ekrandan tashqaridagi `Pickup`/`ToxicLiquid` ni `VisibleOnScreenNotifier2D` bilan cheklash mumkin.

---

## 6. Physics Performance Audit (`60 Hz`)

| Daraja | CharacterBody2D | StaticBody2D | Area2D | CollisionShape2D | RayCast2D | Used / Collision Tile Cells |
|---|---|---|---|---|---|---|
| `main_menu.tscn` | `0` | `0` | `0` | `0` | `0` | `0 / 0` |
| `neon_city.tscn` | `15` | `2` | `24` | `41` | `29` | `1442 / 1442` |
| `secret_laboratory.tscn` | `13` | `6` | `31` | `50` | `27` | `1604 / 1604` |
| `final_battle.tscn` | `6` | `4` | `16` | `26` | `9` | `777 / 777` |

- `project.godot` dagi `6` ta physics layer (`world`, `player`, `enemies`, `player_projectiles`, `enemy_projectiles`, `pickups`) ortiqcha collision juftliklarini ajratgan.
- Headless `phys_ms`: o‘rtacha `0.45–0.95 ms` (`60 FPS` da). Bir martalik yuklash/30 FPS o‘tish kadrida `34.246 ms` cho‘qqi kuzatilgan (`secret_laboratory.tscn` vfx=0 fps=30).
- `1442` / `1604` / `777` TileMap cellarning barchasi `col_cells == used_cells` (dekorativ va to‘qnashuvli cellarni ajratish yoki tilemap collisionni soddalashtirish `8.4.2`/`8.4.3` da ko‘riladi).

---

## 7. Enemy AI Performance Audit
- Dushmanlar soni: `Neon City = 14`, `Secret Laboratory = 12`, `Final Battle = 4` koridor + `OMEGA-X` + max `2` summoned drone.
- `EnemyBase` off-screen himoyasi (`Camera2D` + `±280 px`) hujumni to‘sadi, lekin uzoq dushmanlar baribir har physics tickda `move_and_slide` / patrul / masofa tekshiruvini bajaradi (`8.4.3` da masofaga bog‘liq `AI` update sekinlashtirish imkoniyati bor — gameplay ta’siri: Boss summoned dronlari `dormant` qilinmasligi shart).

---

## 8. Graphics & Texture Audit (`assets/`)
- **Jami PNG:** **`177` ta** (`602,346` bayt diskda; `161` tasida alpha kanali bor).
- **Nazariy siqilmagan `RGBA8` (`w × h × 4`) xotira bahosi:** **`35,842,272` bayt (`34.18 MB`)**. *(Eslatma: bu nazariy kadr-xotira bahosi; haqiqiy OpenGL texture memory rendered probda `9.93–25.09 MB` o‘lchandi).*
- **Import parametrlari (`177/177`):** `compress/mode=0` (Lossless), `mipmaps/generate=false`, `Nearest` filtrlash.
- **Eng katta teksturalar (`>= 1024 px`):** `skyline_far.png` (`1440×720`), `skyline_mid.png` (`1440×720`), `lab_bg.png` (`1280×720`), `tower_bg.png` (`1280×720`), `neon_city_fg.png` (`1280×360`), `neon_city_sky.png` (`1280×360`). `>= 2048 px` rasm **0 ta**.
- **Foydalanilmayotgan PNG fayllar (`21` ta):** `.tscn`/`.tres`/`.gd` larda matnli `res://` havolasi topilmagan eski/placeholder rasmlar (`player_placeholder.png`, `player_cyber_warrior.png`, `attack_drone.png`, `elite_robot.png`, `omega_x.png`, `patrol_robot.png`, `security_turret.png`, `lab_bg.png`, `skyline_far.png`, `skyline_mid.png`, `tower_bg.png`, `neon_city_sky.png`, `lab_tileset.png`, `neon_city_tileset.png`, `neon_city_props.png`, `plasma_pistol.png`, `plasma_projectile.png`, `enemy-shot-2/3.png`, `shot-hit-2/3.png`) — `8.4.2`/`9` da APK hajmi uchun ko‘rib chiqiladi.

---

## 9. TileMap & Environment Audit
- `NeonCity` (`9216 px`): `1` `TileMapLayer`, `15` `TileSetAtlasSource`, `1442` cell, `5` `Parallax2D`, `47` `Sprite2D`.
- `SecretLaboratory` (`10880 px`): `1` `TileMapLayer`, `1` `TileSetAtlasSource`, `1604` cell, `5` `Parallax2D`, `37` `Sprite2D`.
- `FinalBattle` (`4960 px`): `1` `TileMapLayer`, `5` `TileSetAtlasSource`, `777` cell, `5` `Parallax2D`, `23` `Sprite2D`.
- **Topilma:** `NeonCity` dagi `15` ta alohida `TileSet` manbasi rendered draw call sonini **`247`** gacha oshirgan (`SecretLab` esa `1` manba bilan **`32`** draw call).

---

## 10. GPU, Rendering & OMEGA-X Shader Audit
- **Desktop Rendered GPU (`probe_gpu_841.gd`, `NVIDIA RTX 3050` OpenGL 3.3 Compatibility):**
  - `main_menu.tscn`: `dc=33`, `prim=2658`, `tex_mb=9.93`, `vram_mb=16.14`
  - `neon_city.tscn`: **`dc=247`**, `prim=2950`, `tex_mb=15.95`, `vram_mb=24.19`
  - `secret_laboratory.tscn`: `dc=32`, `prim=2708`, `tex_mb=19.18`, `vram_mb=27.40`
  - `final_battle.tscn`: `dc=27`, `prim=2600`, `tex_mb=25.09`, `vram_mb=33.32`
- **Mobile GPU:** **`PENDING RENDERED/DEVICE TEST`** (Android Adreno/Mali GPU fill-rate va sustained FPS qurilmada o‘lchanadi).
- **`omega_x_cyber.gdshader` tahlili (`39` qator):** Yagona `texture(TEXTURE, UV)` sample, branchsiz `step(0.01, ...)` va `smoothstep`, uchala fazada ham fragment hisoblash xarajati bir xil (faqat uniform ranglar va `core_pulse` o‘zgaradi); `reduced_flash` `hit_flash` intensivligini kamaytiradi. Mobil GPU uchun juda yengil.

---

## 11. Particle, VFX & GameFeelManager Audit
- **Yomg‘ir (`neon_city.tscn/gd`, `cyber_background.gd`):** `NeonCity` (`HIGH = 160`, `MEDIUM = 75`, `LOW = 0` + `FogBand1/2` o‘chiq), `CyberBackground` (`HIGH = 140`, `MEDIUM = 65`, `LOW = 0`). `8.4.5` dan boshlab `LOW` sifatda `neon_city.gd` va `cyber_background.gd` `_process` + `FlickerTimer` ni ham to‘liq to‘xtatadi.
- **Off-Screen Culling (`8.4.5`):** `SecurityGate` (`PortalParticles` `22` zarra, `ScreenNotifier` orqali ko‘rinmaganda o‘chiq) va `OmegaXBoss` (`BossState.DORMANT`/`DEAD` da `CoreAura`/`PhaseSparks` va `_process` o‘chiq).
- **`GameFeelManager`:** `MAX_DASH_GHOSTS = 12`, `MAX_BURST_POOL = 12`; Dash ghostlar `LOW=0`, `MEDIUM=3`, `HIGH=5`. `8.4.5` dan boshlab `GameFeelManager` event-driven (`bo‘shda set_process(false)` + `set_physics_process(false)`) va kamera tashqarisidagi optional burstlarni culling qiladi (`-67.2%` off-screen yuk). `30 FPS` da hitstop (`<= 0.065 s`) real-time `usec` taymeriga bog‘langan, shuning uchun FPS pasaysa ham `Engine.time_scale` `1.0` ga qaytadi.
- Eng og‘ir vizual ssenariy: `NeonCity` `HIGH` (`160` rain + `2` fog band + jang burst) va `OMEGA-X` Phase 3 + Laser + Slam (`CoreAura`, `PhaseSparks`, `SlamParticles`, `DeathBurst`).

---

## 12. Audio, Memory Lifecycle & Projectile Pool Audit
- **Audio resurslar:** `78` ta WAV (`2,440,902` bayt diskda, `692,024` bayt = `0.66 MB` dekodlangan PCM, barchasi mono `44100 Hz`), `3` ta OGG (`8,304,332` bayt diskda, jami `544.0 s` davomiylik, `loop=true`), `5` ta audio bus + `MasterLimiter`.
- **Memory Lifecycle (`LIFECYCLE_AUDIT`):** `20×` transition + `5×` restart + `10×` Boss Retry dan keyin `base_nodes=102 -> peak=432 -> end=102`, `base_mb=79.86 -> peak=92.33 -> end_mb=80.00`, **`orphans=0`**. Memory leak yo‘q.
- **Projectile Pool:** `PlasmaPistol.pool_initial_size = 14`, o‘qlar `recycle_immediately()` bilan qayta ishlatiladi; `OMEGA-X` projectile va `Shockwave` lar ham o‘limda/Retry da tozalanadi.

---

## 13. Mobile UI, Touch & Android Lifecycle Audit
- **Layout & Safe Area (`8.4.6` da kengaytirildi):** `10` ta viewport (`960×540`..`2560×1080`, `4:3` `1920×1440`) × `5` Touch Scale (`0.75–1.35`) = **`50/50`** va `6` ta Safe Area ssenariyi bilan **`300/300`** kombinatsiyada (`Before safe_oob=942` -> **`After overlaps=0, vp_oob=0, safe_oob=0`**), `MOBILE_25_AUDIT` (`25/25`) hamda barcha menyularda (`MainMenu`, `SettingsMenu`, `LevelSelect`, `CreditsMenu`, `PauseMenu`) `0` Safe Area chiqishi tasdiqlandi ([MOBILE_UI_ADAPTATION_REPORT.md](MOBILE_UI_ADAPTATION_REPORT.md)). `Sensor Landscape` (`window/handheld/orientation=4`) sozlandi; real Android notch/cutout va burilish: **`PENDING DEVICE TEST`**.
- **Lifecycle (`_notification`):**
  - `mobile_input_manager.gd`: `NOTIFICATION_APPLICATION_FOCUS_OUT`, `NOTIFICATION_WM_WINDOW_FOCUS_OUT`, `NOTIFICATION_PAUSED` da touch harakatlarni tozalaydi (`release_all_actions()`) hamda `safe_area_changed` koordinata konvertatsiyasi va `DEVICE_ID_EMULATION`/`canceled` himoyasini ta’minlaydi.
  - `player.gd`, `game_feel_manager.gd`: `NOTIFICATION_PAUSED` ni qayta ishlaydi.
  - `combat_hud.gd`: `NOTIFICATION_WM_GO_BACK_REQUEST` (Android Back button).
  - **Yechim (`8.4.7`, simulyatsiya tasdiqlangan / Android `PENDING DEVICE TEST`):** [`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd) dagi `AppLifecycleState` muvofiqlashtiruvchisi, [`audio_manager.gd`](scripts/autoload/audio_manager.gd) `suspend_for_background()`/`resume_from_background()`, [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) hitstop/shake tiklanishi, [`combat_hud.gd`](scripts/ui/combat_hud.gd)/[`pause_menu.gd`](scripts/ui/pause_menu.gd) avto-pauza + Manual Resume va Android Back siyosati bilan kod/simulyatsiya darajasida bartaraf etildi ([MOBILE_LIFECYCLE_REPORT.md](MOBILE_LIFECYCLE_REPORT.md)). Haqiqiy Android qurilma sinovi **`PENDING DEVICE TEST`** bo‘lib qolmoqda.

---

## 14. Repository Hygiene & 8192-Baytli Fayl Tahlili
- **`.gitignore`:** `CYBER_RUNNER_Graphics_Reference/` va `CYBER_RUNNER_Audio_Reference/` tashqi `.gitignore` bilan chiqarilgan; `cyberrunner/.gitignore` `.godot/` va `/android/` ni chiqaradi.
- **G‘alati nomli fayl (`read-only` tekshiruv):**
  - **Nomi:** `sional Graphics and OMEGA-X Boss AIgit push origin main` (`8192` bayt)
  - **Turi:** Oldingi terminal buyruq xatosidan qolgan `git diff --stat` matnli chiqish qismi (`AGENTS.md`, `ASSET_CREDITS.md`, `HANDOFF.md`, `ROADMAP.md` diff statistikasi).
  - **Git / Godot holati:** Untracked (`??` status), `.import` fayli **yo‘q** (`HAS_IMPORT=False`), eksport tarkibiga kirmasligi kerak, ammo repository tozaligi uchun foydalanuvchi ruxsati bilan o‘chirilishi tavsiya etiladi (8.4.1 da tegilmadi).
- **Litsenziya:** `Snake (F8 Studios)` Plasma Pistol audio hosilalarining ochiq GitHub repozitoriyga ruxsati hali tasdiqlanmagan ([ASSET_CREDITS.md](ASSET_CREDITS.md)).

---

## 15. Bottleneck Classification (`8.4.2–8.4.8` Rejasi)

| ID | Daraja | Tizim / Fayl | O‘lchangan Dalil / Sabab | Tavsiya Etilgan Bosqich |
|---|---|---|---|---|
| `HIGH-841-1` | **HAL QILINDI (8.4.2)** | `neon_city.tscn` / `neon_city_tileset.tres` | `neon_city_atlas.png` (`144×144`) ga birlashtirilib Draw Calls `247–266 -> 32–40` (`-85.8%..88.0%`) ga tushirildi ([GRAPHICS_OPTIMIZATION_REPORT.md](GRAPHICS_OPTIMIZATION_REPORT.md)) | `8.4.2` |
| `MEDIUM-841-1` | **MEDIUM (Cold Load)** | `neon_city.tscn` Cold Load & `21` unused PNG | `cold_ms=576.58` (`8.4.4`, `warm=59.50 ms`), `178` PNG, `21` unused legacy PNG (`compress/mode=0`) | Foydalanuvchi ruxsati (`unused` PNG) |
| `MEDIUM-841-2` | **HAL QILINDI (`8.4.3 + 8.4.4`)** | `aim_assist.gd`, `enemy_base.gd` (`8.4.3`); `audio_manager.gd`, `audio_registry.gd` (`8.4.4`) | `AimAssist` `-95.1%`, `Enemy AI` `-51.8%..-79.2%` (`8.4.3`); `AudioManager` spatial ref `1000 → 0/1` lookup (`-50.3%..-71.0%`), `resolve_stream` `99.38%` hit (`-30.8%`) ([AUDIO_MEMORY_OPTIMIZATION_REPORT.md](AUDIO_MEMORY_OPTIMIZATION_REPORT.md)) | Yakunlandi (`8.4.4`) |
| `MEDIUM-841-3` | **HAL QILINDI (Kod/Simulyatsiya `8.4.7`; Android `PENDING DEVICE TEST`)** | `mobile_input_manager.gd`, `audio_manager.gd`, `game_feel_manager.gd`, `scene_transition.gd`, `combat_hud.gd`, `pause_menu.gd` | `AppLifecycleState`, avto-pauza + manual resume, touch cancellation, `-6 dB` pause vs `AudioManager` background suspend, hitstop recovery, Back (`quit_on_go_back=false`) va `LOW/MED/HIGH/CUSTOM` profillar (`132/132 PASS`, [MOBILE_LIFECYCLE_REPORT.md](MOBILE_LIFECYCLE_REPORT.md)); haqiqiy Android qurilma `PENDING DEVICE TEST` | Yakunlandi (`8.4.7`) |
| `LOW-841-1` | **HAL QILINDI (`8.4.3 + 8.4.5`)** | `pickup.gd`, `toxic_liquid.gd`, `keycard_pickup.gd`, `security_gate.gd`, `omega_x.gd`, `game_feel_manager.gd`, `neon_city.gd`, `cyber_background.gd` | `8.4.3`: `VisibleOnScreenNotifier2D` + tuzoq/komponent bo‘sh loop o‘chirildi; `8.4.5`: `GameFeelManager` event-driven + off-screen culling, `SecurityGate` & `DORMANT` Boss zarrachalari va `LOW` sifat timer/`_process` to‘xtatildi ([VFX_OPTIMIZATION_REPORT.md](VFX_OPTIMIZATION_REPORT.md)) | Yakunlandi (`8.4.5`) |
| `LOW-841-2` | **QISMAN HAL QILINDI (`8.4.6` / `8.4.8` audit)** | `project.godot` (`[display]`, `[dotnet]`) | `window/handheld/orientation=4` (`Sensor Landscape`) qo‘shildi (`8.4.6`); `0` C# fayl bilan Mono vs Standard eksport qarori [ANDROID_EXPORT_READINESS.md](ANDROID_EXPORT_READINESS.md) da `9`-bosqichga qo‘yildi | `9` (Eksport) |
| `LOW-848-1` | **HAL QILINDI (`8.4.8`)** | `toxic_liquid.gd` (`_sync_screen_visibility`, `_on_screen_entered`) | Tezkor sahna chiqishida daraxtdan chiqqan tugunda `get_node_or_null("/root/SettingsManager")` xatosi berardi; `if not is_inside_tree(): return` bilan bartaraf etildi ([FINAL_MOBILE_READINESS_REPORT.md](FINAL_MOBILE_READINESS_REPORT.md)) | Yakunlandi (`8.4.8`) |

---

## 16. Keyingi `8.4.2–8.4.8` Reja va Real Android Test Talablari
- **8.4.2 — Graphics & Texture Optimization:** `neon_city_tileset` `15` ta manbani atlasga birlashtirib `247` draw call ni keskin tushirish, `21` unused PNG bo‘yicha qaror (foydalanuvchi ruxsati bilan), `Nearest` saqlash.
- **8.4.3 — CPU, Physics & Enemy AI Optimization:** `aim_assist.gd` guruh keshlash, uzoq dushmanlar uchun masofaviy AI throttling (Boss dronlari bundan mustasno), keraksiz `_process` larni ko‘rinishga bog‘lash (`60 Hz` physics saqlanadi).
- **8.4.4 — Audio & Memory Optimization:** `audio_manager.gd` da `player` keshlash, mobile voice limitlar va sahna preload/warm-up optimallashtirish (`8.2.5–8.2.7 DEFERRED`).
- **8.4.5 — Particle & VFX Optimization:** `RainParticles` / Boss Phase 3 mobil profillari byudjetini tekshirish.
- **8.4.6 — Mobile UI, Touch & Screen Adaptation:** Landscape qulflash, notch/display cutout real test tayyorligi.
- **8.4.7 — Mobile Lifecycle & Performance Profiles:** `APPLICATION_PAUSED`/`FOCUS_OUT` da avtomatik `Pause` va `AudioManager` pauza, `Low` (`30 FPS`), `Medium`/`High` (`60 FPS`) profillar.
- **8.4.8 — Final Mobile Readiness Testing:** `MOBILE_PERFORMANCE_BASELINE.md` bilan Before/After solishtirish va to‘liq regressiya.
- **Real Android Test Protokoli (9-bosqichda majburiy):** `2–3 GB`, `4–6 GB`, `8+ GB` qurilmalarda `5 daqiqa warm-up + 15–30 daqiqa` uzluksiz gameplay (`Low/Med/High`, `30/60 FPS`), issiqlik, batareya, notch va kiruvchi qo‘ng‘iroq testi.
