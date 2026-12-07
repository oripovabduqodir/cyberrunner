# MOBILE_PERFORMANCE_BASELINE.md — 8.4.1 O‘lchangan Boshlang‘ich Baseline

**Yaratilgan bosqich:** `8.4.1 — Professional Mobile Performance Audit & Analysis`  
**Maqsad:** `8.4.2–8.4.8` optimallashtirishlaridan oldingi aniq solishtirish bazasi.  
**Test Muhiti:** `Windows 11 Pro 10.0.26300`, `i7-11600H (12 threads)`, `15.74 GB RAM`, `NVIDIA RTX 3050 Laptop GPU (4095 MB)`, `Godot v4.7.2-stable Mono`, `gl_compatibility`.

---

## 1. Sahna Inventarizatsiyasi (CPU, Physics, TileMap, VFX)

| Sahna | Cold Load (ms) | Nodes | CanvasItem | CB2D | SB2D | Area2D | CS2D | RC2D | CPUParticles | Sprite2D | Parallax2D | TileMap Cells (Used/Col) | TileSet Sources | Enemies |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `main_menu.tscn` | `313.72` | `58` *(tree: 102)* | `56` | `0` | `0` | `0` | `0` | `0` | `1` | `10` | `2` | `0 / 0` | `0` | `0` |
| `neon_city.tscn` | `1594.81` | `366` *(tree: 410)* | `324` | `15` | `2` | `24` | `41` | `29` | `8` | `47` | `5` | `1442 / 1442` | **`15`** | `14` |
| `secret_laboratory.tscn` | `538.36` | `388` *(tree: 432)* | `345` | `13` | `6` | `31` | `50` | `27` | `9` | `37` | `5` | `1604 / 1604` | `1` | `12` |
| `final_battle.tscn` | `675.29` | `255` *(tree: 299)* | `234` | `6` | `4` | `16` | `26` | `9` | `8` | `23` | `5` | `777 / 777` | `5` | `5` |

---

## 2. 24-Kombinatsiyali Headless Benchmark (`probe_mobile_performance_841.gd`)
*(Warm-up: `0.35 s`, Measurement Window: `1.05 s`, `orphans=0` barcha qatorlarda. `phys_ms` va `proc_ms` ayrim kadr oynalarida sahna yuklash pikini o‘z ichiga oladi).*

| Sahna | VFX | FPS Lim | Frames | Warm (ms) | Avg (ms) | Med (ms) | P95 (ms) | P99 (ms) | Max (ms) | Phys (ms) | Proc (ms) | Peak Static (MB) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `main_menu.tscn` | Low (0) | 30 | 32 | 33.30 | 33.33 | 33.33 | 33.48 | 33.48 | 33.48 | 0.075 | 0.146 | 64.27 |
| `main_menu.tscn` | Low (0) | 60 | 64 | 17.83 | 16.66 | 16.66 | 16.72 | 17.25 | 17.25 | 0.215 | 17.851 | 64.27 |
| `main_menu.tscn` | Med (1) | 30 | 32 | 33.29 | 33.33 | 33.33 | 33.42 | 33.53 | 33.53 | 0.202 | 16.182 | 64.28 |
| `main_menu.tscn` | Med (1) | 60 | 64 | 18.42 | 16.67 | 16.67 | 16.70 | 16.89 | 16.89 | 0.185 | 0.380 | 64.28 |
| `main_menu.tscn` | High (2) | 30 | 32 | 33.30 | 33.33 | 33.33 | 33.51 | 33.52 | 33.52 | 0.191 | 16.722 | 64.28 |
| `main_menu.tscn` | High (2) | 60 | 63 | 17.11 | 16.78 | 16.66 | 16.76 | 41.15 | 41.15 | 0.233 | 0.576 | 64.28 |
| `neon_city.tscn` | Low (0) | 30 | 32 | 55.65 | 33.34 | 33.30 | 34.18 | 34.24 | 34.24 | 13.564 | 54.423 | 81.59 |
| `neon_city.tscn` | Low (0) | 60 | 63 | 79.00 | 16.67 | 16.66 | 16.88 | 17.15 | 17.15 | 0.888 | 0.301 | 81.59 |
| `neon_city.tscn` | Med (1) | 30 | 32 | 49.56 | 33.33 | 33.33 | 33.67 | 33.83 | 33.83 | 11.763 | 48.414 | 81.61 |
| `neon_city.tscn` | Med (1) | 60 | 63 | 49.69 | 16.67 | 16.66 | 16.82 | 16.99 | 16.99 | 0.661 | 0.220 | 81.62 |
| `neon_city.tscn` | High (2) | 30 | 32 | 50.23 | 33.33 | 33.35 | 33.57 | 33.60 | 33.60 | 0.664 | 49.118 | 81.61 |
| `neon_city.tscn` | High (2) | 60 | 63 | 50.29 | 16.67 | 16.67 | 16.80 | 16.82 | 16.82 | 0.630 | 0.211 | 81.61 |
| `secret_laboratory.tscn` | Low (0) | 30 | 32 | 53.07 | 33.33 | 33.33 | 33.63 | 33.70 | 33.70 | 34.246 | 52.046 | 88.36 |
| `secret_laboratory.tscn` | Low (0) | 60 | 64 | 62.38 | 16.66 | 16.66 | 16.86 | 17.18 | 17.18 | 0.787 | 0.230 | 88.35 |
| `secret_laboratory.tscn` | Med (1) | 30 | 32 | 53.63 | 33.33 | 33.34 | 33.49 | 33.61 | 33.61 | 0.670 | 52.537 | 88.35 |
| `secret_laboratory.tscn` | Med (1) | 60 | 64 | 52.35 | 16.66 | 16.66 | 16.80 | 17.02 | 17.02 | 0.951 | 0.267 | 88.36 |
| `secret_laboratory.tscn` | High (2) | 30 | 32 | 51.52 | 33.33 | 33.35 | 33.58 | 33.81 | 33.81 | 0.764 | 0.230 | 88.35 |
| `secret_laboratory.tscn` | High (2) | 60 | 64 | 52.29 | 16.66 | 16.66 | 16.85 | 16.94 | 16.94 | 0.652 | 51.504 | 88.35 |
| `final_battle.tscn` | Low (0) | 30 | 32 | 72.91 | 33.33 | 33.34 | 33.60 | 33.65 | 33.65 | 4.629 | 72.052 | 92.37 |
| `final_battle.tscn` | Low (0) | 60 | 63 | 70.74 | 16.67 | 16.67 | 16.92 | 17.01 | 17.01 | 0.751 | 70.222 | 92.37 |
| `final_battle.tscn` | Med (1) | 30 | 32 | 72.25 | 33.34 | 33.35 | 33.57 | 33.59 | 33.59 | 0.478 | 0.207 | 92.39 |
| `final_battle.tscn` | Med (1) | 60 | 64 | 73.30 | 16.66 | 16.66 | 16.79 | 16.87 | 16.87 | 0.591 | 72.798 | 92.43 |
| `final_battle.tscn` | High (2) | 30 | 32 | 69.81 | 33.34 | 33.33 | 33.55 | 33.63 | 33.63 | 0.605 | 0.169 | 92.43 |
| `final_battle.tscn` | High (2) | 60 | 64 | 72.69 | 16.66 | 16.66 | 16.81 | 16.89 | 16.89 | 0.455 | 0.170 | 92.43 |

---

## 3. Desktop Rendered GPU Baseline (`OpenGL 3.3 Compatibility`, `NVIDIA RTX 3050`)

| Sahna | Draw Calls (`dc`) | Primitives (`prim`) | Texture Memory (`tex_mb`) | Video Memory (`vram_mb`) |
|---|---|---|---|---|
| `main_menu.tscn` | `33` | `2658` | `9.93 MB` | `16.14 MB` |
| `neon_city.tscn` | **`247`** | `2950` | `15.95 MB` | `24.19 MB` |
| `secret_laboratory.tscn` | `32` | `2708` | `19.18 MB` | `27.40 MB` |
| `final_battle.tscn` | `27` | `2600` | `25.09 MB` | `33.32 MB` |

---

## 4. Resurs, Audio, Lifecycle va Mobile UI Baseline
- **Teksturalar:** `177` PNG (`602,346` bayt diskda; `34.18 MB` nazariy `RGBA8`; `161` alpha; `177/177` `compress/mode=0` va `mipmaps=false`; `21` ta unused PNG).
- **Audio:** `78` WAV (`2,440,902` bayt diskda, `0.66 MB` PCM, `44100 Hz` mono) + `3` OGG (`8,304,332` bayt diskda, `544.0 s`, `loop=true`), `5` bus.
- **Lifecycle Stress (`20× transition + 5× restart + 10× Boss Retry`):** `base_nodes=102 -> peak=432 -> end=102`, `base_mb=79.86 -> peak=92.33 -> end_mb=80.00`, `orphans=0`.
- **Mobile UI (`5` o‘lcham × `5` scale = `25` kombinatsiya):** `overlaps=0 oob=0`.

---

## 5. 8.4.2 Post-Optimization Natijalari (`neon_city_atlas.png` Integratsiyasidan Keyin)

| Sahna / Zona | Old Draw Calls (`8.4.1`) | New Draw Calls (`8.4.2`) | O‘zgarish | Tex / VRAM (`8.4.2`) | Cold Load (`8.4.2` Headless) | Peak Static (`8.4.2` Headless) |
|---|---|---|---|---|---|---|
| `main_menu.tscn` | `33` | `33` | `0%` | `9.93 / 16.14 MB` | `66.89 ms` | `64.27–64.28 MB` |
| `neon_city.tscn` (Intro) | `247` | **`35`** | **`-85.8%`** | `16.19 / 24.43 MB` | **`406.06 ms`** | `81.49–81.53 MB` |
| `neon_city.tscn` (Rooftops) | `266` | **`32`** | **`-88.0%`** | `16.19 / 24.43 MB` | `—` | `—` |
| `neon_city.tscn` (Industrial) | `95` | **`40`** | **`-57.9%`** | `16.19 / 24.43 MB` | `—` | `—` |
| `secret_laboratory.tscn` | `32` | `32` | `0%` | `19.12 / 25.31 MB` | `155.82 ms` | `88.34–88.35 MB` |
| `final_battle.tscn` (Corridor / Arena) | `28 / 32` | `28 / 33` | `~0%` | `24.99 / 31.19 MB` | `141.40 ms` | `92.37–92.43 MB` |

- **Sustained Rendered (`5 s` warm-up + `20 s × 3` takror, `neon_city.tscn` Intro, `HIGH` VFX, `NVIDIA RTX 3050` OpenGL 3.3):** `1201` kadr/takror, `fps=60.0`, `avg=16.67 ms`, `med=16.66 ms`, `p95=16.78–16.94 ms`, `p99=16.90–17.16 ms`, `max=17.11–17.92 ms`, `dc=33`, `prim=2874`, `tex=14.71 MB`, `vram=22.94 MB`.
- **8.4.2 Tekstura & Lifecycle:** `178` PNG (`604,401` bayt diskda, `34.26 MB` nazariy `RGBA8`), `orphans=0`, `base_nodes=102 -> end_nodes=102`.

---

## 6. 8.4.3 Post-Optimization Natijalari (CPU, Physics & Enemy AI Optimization)
*(Battle-to-battle solishtirish `probe_cpu_baseline_843.gd` orqali bir xil ishchi muhitda o‘lchandi; batafsil hisobot: [CPU_OPTIMIZATION_REPORT.md](CPU_OPTIMIZATION_REPORT.md)).*

| Ko‘rsatkich | Before (`8.4.2`) | After (`8.4.3`) | O‘zgarish |
|---|---|---|---|
| `MICRO_AIM` (`400×` ranged+melee jufti) | `36.22 µs` | **`1.77 µs`** | **`-95.1%`** |
| `MICRO_PROJ` (`12` snaryad × `150` tick) | `34.56 µs` | **`25.65 µs`** | **`-25.8%`** |
| `MICRO_AI` `NeonCity_SpawnAI` (`14` dushman) | `116.72 µs` | **`25.35 µs`** | **`-78.3%`** |
| `MICRO_AI` `NeonCity_MidAI` (`14` dushman) | `126.93 µs` | **`61.20 µs`** | **`-51.8%`** |
| `MICRO_AI` `SecretLab_MidAI` (`12` dushman) | `107.53 µs` | **`22.33 µs`** | **`-79.2%`** |
| `NeonCity_Rooftops` `phys_avg` / `proc_nodes` | `16.855 ms` / `29` | **`2.756 ms` / `4`** | **`-83.6% / -86.2%`** |
| `NeonCity_Industrial` `phys_avg` / `max_ms` | `14.458 ms` / `33.75 ms` | **`2.964 ms` / `19.29 ms`** | **`-79.5%`** |
| `SecretLab_Spawn` `proc_nodes` / `act_phys` | `27 / 14` | **`3 / 5`** | **`-88.9% / -64.3%`** |
| `FinalBattle_BossP1 / P2 / P3` `phys_avg` | `19.986 / 18.014 / 20.507 ms` | **`2.152 / 1.640 / 2.279 ms`** | **`-89.2%..-90.9%`** |
| Polling `RayCast2D` (`NeonCity` / `SecretLab` / `FinalBattle`) | `14 / 14 / 4` | **`0 / 0 / 0`** | **`-100%`** |
| Off-screen `Pickup / Toxic / Keycard` `_process()` | `22 / 2 / 1` | **`0 / 0 / 0`** | **`-100%`** |

- **8.4.3 `24`-Kombinatsiya & Lifecycle (`probe_mobile_performance_841.gd`):** `25/25` Mobile UI (`overlaps=0 oob=0`), `orphans=0`, `base_nodes=102 -> peak=442 -> end=102`, `base_mb=80.25 -> peak=92.75 -> end=80.38`.
- **8.4.3 Rendered GPU Regressiya (`probe_post_842.gd`, `NVIDIA RTX 3050`):** `main_menu dc=33`, `secret_lab dc=32`, `final_battle dc=30/35`, `neon_city Intro/Rooftops/Industrial dc=37/35/43`, `1442` cell, `1` TileSet source, `Nearest` filtrlash o‘zgarishsiz saqlandi.

---

## 7. 8.4.4 Post-Optimization Natijalari (Audio & Memory Optimization)
*(Bir xil ishchi muhitda `probe_audio_memory_844.gd` va `probe_mobile_performance_841.gd` orqali o‘lchandi; batafsil hisobot: [AUDIO_MEMORY_OPTIMIZATION_REPORT.md](AUDIO_MEMORY_OPTIMIZATION_REPORT.md)).*

| Ko‘rsatkich | Before (`8.4.3`) | After (`8.4.4`) | O‘zgarish |
|---|---|---|---|
| `MICRO_SPATIAL` `NeonCity_Camera` (`1000×`) | `1.149 ms` (`1.149 µs`) | **`0.571 ms`** (`0.571 µs`) / `0` lookup | **`-50.3%`** |
| `MICRO_SPATIAL` `NeonCity_PlayerFallback` (`1000×`) | `1.956 ms` (`1.956 µs`) | **`0.837 ms`** (`0.837 µs`) / **`0`** group lookup | **`-57.2%`** (`1000 → 0` lookup) |
| `MICRO_SPATIAL` `MainMenu_NoPlayer` (`1000×`) | `1.764 ms` (`1.764 µs`) | **`0.511 ms`** (`0.511 µs`) / **`1`** group lookup | **`-71.0%`** (`1000 → 1` lookup) |
| `AudioRegistry.resolve_stream` (`1500×`) | `18.916 ms` (`12.611 µs`) | **`13.085 ms`** (`8.723 µs`) (`99.38%` hit rate) | **`-30.8%`** |
| `COLD Load` (`NeonCity` / `SecretLab` / `FinalBattle`) | `614.27 / 232.08 / 236.03 ms` | **`576.58 / 214.02 / 224.76 ms`** | **`-4.0%..-7.8%`** |
| `WARM_2 res_ms` (`MainMenu/NC/SecretLab/FinalBattle`) | `17.90 / 63.58 / 78.93 / 138.63 ms` | **`16.75 / 59.50 / 72.35 / 125.98 ms`** | **`-6.4%..-9.1%`** |
| Audio Nodes / Pools (`1D / 2D`) | `18 / 19` | `18 / 19` | `0%` (o‘zgarishsiz) |
| Audio Assets & QOA/PCM (`78` WAV + `3` OGG) | `2.33 MB` WAV / `0.66 MB` QOA `data` / `7.92 MB` OGG | `2.33 MB` WAV / `0.66 MB` QOA `data` / `7.92 MB` OGG | Nazariy `PCM16 = 2.32 MB` |

- **8.4.4 `24`-Kombinatsiya & Lifecycle (`probe_mobile_performance_841.gd`):** `25/25` Mobile UI (`overlaps=0 oob=0`), `orphans=0`, `base_nodes=102 -> peak=442 -> end=102`, `base_mb=80.31 -> peak=92.81 -> end=80.44`.
- **8.4.4 Process Working Set (`verify_audio_memory_optimization_844.gd`):** `peak_ws_mb = 181.97 MB`, `peak_pm_mb = 129.57 MB`, `0` ObjectDB leak.

---

## 8. 8.4.5 Post-Optimization Natijalari (Particle & VFX Optimization)
*(Bir xil ishchi muhitda `probe_vfx_performance_845.gd` (`headless` + Rendered OpenGL `3.3.0`, `1280×720`, VSync OFF) va `probe_mobile_performance_841.gd` orqali o‘lchandi; batafsil hisobot: [VFX_OPTIMIZATION_REPORT.md](VFX_OPTIMIZATION_REPORT.md)).*

| Ko‘rsatkich | Before (`8.4.4`) | After (`8.4.5`) | O‘zgarish |
|---|---|---|---|
| `GameFeelManager` idle `_process` (`5000×` to‘g‘ridan-to‘g‘ri) | `4185 µs` (`0.837 µs`) / doimiy faol | **`3054 µs`** (`0.611 µs`) / bo‘shda `set_process(false)` | **`-27.0%`** (bo‘shda `0` avto-kadr) |
| `GameFeelManager` off-screen burst (`500×`) | `4346 µs` (`pool` band qiladi) | **`1426 µs`** (`0` pool sarfi) | **`-67.2%`** |
| `NeonCity` Spawn (`HIGH`, Rendered OpenGL) | `dc=35`, `prim=2950`, `emit=2/182` | **`dc=34`**, **`prim=2906`**, **`emit=1/160`** | **`-1 DC`, `-44 prim`, `-22` off-screen zarra** |
| `SecretLab` Spawn (`HIGH`, Rendered OpenGL) | `dc=30`, `prim=2668`, `emit=1/22` | **`dc=29`**, **`prim=2624`**, **`emit=0/0`** | **`-1 DC`, `-44 prim`, `-100%` idle zarra** |
| `FinalBattle_Dormant` (`HIGH`, Rendered OpenGL) | `dc=28`, `prim=2616`, `emit=1/8` | **`dc=27`**, **`prim=2600`**, **`emit=0/0`** | **`-1 DC`, `-16 prim`, Boss `_process` pauzada** |
| `FinalBattle_P3Active` (`HIGH`, Rendered OpenGL) | `emit=2/28` (`CoreAura 12 + Sparks 16`) | `emit=2/28` (`0.65 s / 0.52 s` telegraph saqlangan) | `100%` vizual paritet |

- **8.4.5 `24`-Kombinatsiya & Lifecycle (`probe_mobile_performance_841.gd`):** `25/25` Mobile UI (`overlaps=0 oob=0`), `orphans=0`, `base_nodes=102 -> peak=443 -> end=102`, `base_mb=80.35 -> peak=92.83 -> end=80.48`.
- **8.4.5 Process Working Set (`verify_vfx_optimization_845.gd`):** `peak_ws_mb = 178.72 MB`, `peak_pm_mb = 125.74 MB`, `53/53 PASS`, `0` ObjectDB leak.

---

## 9. 8.4.6 Post-Adaptation Natijalari (Mobile UI, Touch & Screen Adaptation)
*(Bir xil ishchi muhitda `probe_mobile_ui_846.gd` (`headless` + `15+15` Rendered OpenGL skrinshot), `verify_mobile_ui_846.gd` va `probe_mobile_performance_841.gd` orqali o‘lchandi; batafsil hisobot: [MOBILE_UI_ADAPTATION_REPORT.md](MOBILE_UI_ADAPTATION_REPORT.md)).*

| Ko‘rsatkich | Before (`8.4.5`) | After (`8.4.6`) | O‘zgarish |
|---|---|---|---|
| `MATRIX_50` (`10` viewport × `5` Touch Scale) | `50/50`, `ov=0`, `oob=0` | **`50/50`**, **`ov=0`**, **`oob=0`** | `4:3`–`21:9` + `960×540` to‘liq qamrov |
| `MATRIX_300` (`10×5×6` Safe Area simulyatsiyasi) | `safe_oob = 942` | **`300/300`**, **`ov=0`**, **`vp_oob=0`**, **`safe_oob=0`** | **`-100%` (`942 -> 0` Safe Area chiqishi)** |
| `MENU_AUDIT` (`MainMenu` / `LevelSelect` Safe Area) | `safe_oob = 17 / 20` | **`0 / 0`** (`Settings`/`Credits` ham `0`) | **`-100%` menyu kesilishi** |
| `window/handheld/orientation` (`project.godot`) | Yo‘q (`0` Landscape) | **`4` (`Sensor Landscape`)** | Landscape Left+Right (Portrait bloklangan; Android `PENDING DEVICE TEST`) |

- **8.4.6 `24`-Kombinatsiya & Lifecycle (`probe_mobile_performance_841.gd`):** `MOBILE_25_AUDIT combos=25 overlaps=0 oob=0`, `LIFECYCLE_AUDIT`: `base_nodes=102 -> peak_nodes=443 -> end_nodes=102`, `base_mb=80.52 -> peak_mb=93.02 -> end_mb=80.65`, `orphans=0`.
- **8.4.6 Process Working Set (`verify_mobile_ui_846.gd`):** `peak_ws_mb = 180.51 MB`, `peak_pm_mb = 127.88 MB`, **`44/44 PASS`**, `0` ObjectDB leak.
- **8.4.6 Regressiya:** **`21/21` skript** (`probe_wm_close.gd` bilan birga) va **`35/35` sahna `PASS`**.

---

## 10. 8.4.7 Post-Lifecycle & Profile Natijalari (Mobile Lifecycle & Performance Profiles)
*(Bir xil ishchi muhitda `probe_lifecycle_profiles_847.gd` (`headless` + Rendered OpenGL `3.3.0`), `verify_mobile_lifecycle_847.gd`, `probe_mobile_performance_841.gd` va `probe_mobile_ui_846.gd` orqali o‘lchandi; batafsil hisobot: [MOBILE_LIFECYCLE_REPORT.md](MOBILE_LIFECYCLE_REPORT.md)).*

| Ko‘rsatkich | Before (`8.4.6`) | After (`8.4.7`) | O‘zgarish / Izoh |
|---|---|---|---|
| `APP_PAUSED` / `FOCUS_OUT` Gameplay | `tree_paused=false`, `hitstop` qotardi | **`tree_paused=true`, `PauseMenu`, `time_scale=1.0`, `offset=(0,0)`** | Avto-pauza + Manual Resume |
| Background Active Loops (`NeonCity`) | `proc=3..4`, `phys=15`, `tmr=3`, `music=true` | **`proc=0`, `phys=0`, `tmr=0`, `max_fps=10`, `music_paused=true`, `muted=true`** | Foreground da `60` ga tiklanadi |
| `quit_on_go_back` & `MainMenu` Back | `true` (silent exit xavfi) | **`false`** (`ExitOverlay` tasdiq + dedupe) | Android gesture: `PENDING DEVICE TEST` |
| `OmegaX_Phase03` (`LOW` / `MED` / `HIGH`) | Yakka `visual_effects` | **`dc=34/35/35`, `p_emit=0/27/48`, `30/60/60 FPS`, `60 Hz` phys** | `LOW` / `MEDIUM` / `HIGH` / `CUSTOM` |
| `MATRIX_50` / `MATRIX_300` (`SettingsMenu` Profile bilan) | `50/50`, `300/300` (`ov=0 safe_oob=0`) | **`50/50`, `300/300` (`ov=0 vp_oob=0 safe_oob=0`)** | Barcha `4` menyu `0` kesilish |

- **8.4.7 `24`-Kombinatsiya & Lifecycle (`probe_mobile_performance_841.gd`):** `MOBILE24_847_EXIT=0`, `MOBILE_25_AUDIT combos=25 overlaps=0 oob=0`, `LIFECYCLE_AUDIT base_nodes=102 -> peak=443 -> end=102`, `80.84 -> 93.34 -> 80.97 MB`, `orphans=0`.
- **8.4.7 Process Working Set:** `WIN_HEADLESS_PROC_847` (`verify_mobile_lifecycle_847.gd`): `peak_ws_mb = 187.21 MB`, `peak_pm_mb = 133.93 MB`; `WIN_ENGINE_PROC_847` (`Rendered OpenGL`): `peak_ws_mb = 303.93 MB`, `peak_pm_mb = 352.09 MB`.
- **8.4.7 Regressiya:** **`132/132` (`verify_mobile_lifecycle_847.gd`)**, **`22/22` skript (`EXIT=0`, `0` leak)** va **`35/35` sahna `PASS`**.

---

## 11. 8.4.8 Yakuniy Tekshiruv va Benchmark Natijalari (Final Mobile Readiness Testing)
*(Batafsil hisobot: [FINAL_MOBILE_BENCHMARK_REPORT.md](FINAL_MOBILE_BENCHMARK_REPORT.md) va [FINAL_MOBILE_READINESS_REPORT.md](FINAL_MOBILE_READINESS_REPORT.md)).*

- **Yakuniy Regressiya (`run_all_848.ps1`):** `verify_final_mobile_readiness_848.gd` **`834/834` (`20/20` guruh `PASS`)**, **`23/23` skript (`EXIT=0`)**, **`35/35` sahna (`PASS`)**, **`24/24` mobil benchmark (`MOBILE24_848_EXIT=0`)**, **`MOBILE_25_AUDIT` (`25/25`, `ov=0, oob=0`)**, **`MATRIX_50` (`50/50`)**, **`MATRIX_300` (`300/300`, `ov=0, vp_oob=0, safe_oob=0`)**, `LIFECYCLE_AUDIT` (`102 -> 443 -> 102` node, `80.84 -> 93.34 -> 80.97 MB`, **`orphans=0`**).
- **8.4.8 Rendered OpenGL (`1280×720`, VSync OFF, `RTX 3050`):**
  - `MainMenu` (`3×20s`): `avg_fps=144.9–145.0` *(Windows DWM `144 Hz` sinxron)*, `dc=34.0`, `proc=0.401–0.478 ms`, `phys=0.044–0.071 ms`; `NeonCity_Intro` (`3×20s`): `avg_fps=1401.9–1516.7`, `med=0.62–0.65 ms`, `dc=33.0–34.1`, `p_emit=160`; `OMEGA_X_Phase03` (`1×20s`): `avg_fps=1074.3`, `med=0.79 ms`, `dc=49.3`, `p_emit=28`; barcha `7` ssenariy (`1s`): `617.6–1641.5 FPS`, `dc=30.6–48.0`, `orphans=0`.
- **8.4.8 Mikro-benchmarklar (`probe_final_mobile_readiness_848.gd --mode=headless`):** `MICRO_848_AIM = 6.08 µs`, `MICRO_848_PROJ = 7.75 µs`, `MICRO_848_AI (NeonCity_Spawn) = 10.71 µs`, `MICRO_848_AUDIO spatial = 1.506 ms`, `resolve_stream = 4.277 µs` (`1499` hit).
- **8.4.8 Windows Jarayon Xotirasi:** `WIN_HEADLESS_PROC_848` (`verify_final_mobile_readiness_848.gd`): `peak_ws_mb = 170.32 MB`, `peak_pm_mb = 125.30 MB`; `WIN_ENGINE_PROC_848` (Rendered OpenGL): `peak_ws_mb = 288.43–303.34 MB`, `peak_pm_mb = 335.65–362.03 MB`.
