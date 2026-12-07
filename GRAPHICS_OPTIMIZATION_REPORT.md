# GRAPHICS_OPTIMIZATION_REPORT.md — 8.4.2-BOSQICH Grafik va Tekstura Optimizatsiyasi Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Renderer:** `Godot Engine v4.7.2.stable.mono`, `gl_compatibility` (`1280×720`, `canvas_items` / `expand`, `Nearest`)  
**Bosqich:** `8.4.2 — Professional Graphics & Texture Optimization`  
**Holat:** **`HIGH-841-1` BARTARAF ETILDI (`NeonCity` Draw Calls `247–266 -> 32–40`, `-85.8%..88.0%`); `75/75` grafik tekshiruv `PASS`; `8.4.3` uchun foydalanuvchi tasdig‘i kutilmoqda.**

---

## 1. Rendering Baseline (8.4.1 -> 8.4.2)
8.4.1-bosqichdagi Desktop OpenGL `3.3.0 Compatibility` (`NVIDIA GeForce RTX 3050 Laptop GPU`) bazasi:
- `main_menu.tscn`: `33` Draw Calls, `2658` Primitives, `9.93 MB` tex, `16.14 MB` VRAM.
- `neon_city.tscn`: **`247` Draw Calls** (Intro `247`, Rooftops `266`, Industrial `95`), `2950` Primitives, `16.15 MB` tex, `24.38 MB` VRAM.
- `secret_laboratory.tscn`: `32` Draw Calls, `2708` Primitives, `19.12 MB` tex, `25.31 MB` VRAM.
- `final_battle.tscn`: `28–32` Draw Calls, `2616–2638` Primitives, `24.99 MB` tex, `31.19 MB` VRAM.

---

## 2. `HIGH-841-1` Root Cause Analysis (A/B Diagnostikasi — `probe_ab_842.gd`)
`neon_city.tscn` Intro zonasida (`Vector2(320, 512)`) faqat bitta omilni o‘chirib o‘lchangan A/B natijalari:

| Holat | Draw Calls (`dc`) | Farq (`Δ dc`) | Primitives | Izoh |
|---|---:|---:|---:|---|
| `AB_BASELINE` | `256` | `—` | `2970` | To‘liq sahna (`15` TileSet source) |
| `AB_NO_RAIN` | `242` | `-14` | `2580` | `RainParticles` o‘chirilgan |
| `AB_NO_FOG` | `246` | `-10` | `2924` | `FogBand1/2` o‘chirilgan |
| `AB_NO_PROPS_AND_LIGHTS` | `245` | `-11` | `2904` | `PropsContainer` + `NeonLights` |
| `AB_NO_PARALLAX` | `240` | `-16` | `2854` | `ParallaxLayers` (`5` qatlam) |
| `AB_NO_ENEMIES` | `246` | `-10` | `2906` | `Enemies` yashirilgan |
| **`AB_NO_TILEMAP`** | **`33`** | **`-223` (`-87.1%`)** | `2474` | **`TileMapLayer` o‘chirilgan** |
| `AB_QUADRANT_32` | `321` | `+65` | `3050` | Kattaroq quadrant batchingni yomonlashtirdi |
| `AB_QUADRANT_64` | `321` | `+65` | `3050` | `32/64` da o‘xshash |
| `AB_QUADRANT_128` | `560` | `+304` | `3662` | Ko‘p alohida source tufayli ko‘paydi |

**Haqiqiy sabab:** `neon_city_tileset.tres` ichidagi **`15` ta alohida `32×32` `TileSetAtlasSource` PNG teksturalari** har `16×16` TileMap quadrantida alohida batchlarga bo‘linib, barcha draw calllarning **87.1%** ini yuzaga keltirgan.

---

## 3. Texture Inventory & `21` ta Unused PNG Tahlili
- `assets/` da oldingi `177` PNG + yangi `neon_city_atlas.png` (`2,055` bayt) = **`178` PNG** (`604,401` bayt diskda, `34.26 MB` nazariy `RGBA8`).
- `8.4.1` da aniqlangan **`21` ta PNG** `.tscn`, `.tres`, `.gd`, `.gdshader` va `.import` UID bo‘yicha tekshirilib **`CONFIRMED UNUSED`** deb tasniflandi (`lab_bg.png`, `neon_city_sky.png`, `skyline_far.png`, `skyline_mid.png`, `tower_bg.png`, `player_cyber_warrior.png`, `player_placeholder.png`, `attack_drone.png`, `elite_robot.png`, `omega_x.png`, `patrol_robot.png`, `security_turret.png`, `lab_tileset.png`, `neon_city_props.png`, `neon_city_tileset.png`, `plasma_pistol.png`, `plasma_projectile.png`, `enemy-shot-2/3.png`, `shot-hit-2/3.png`). Qat’iy talabga ko‘ra **o‘chirilmadi** (`9`-eksportdan oldin eksport filtridan chiqarish yoki o‘chirish tavsiya etiladi).

---

## 4. Texture Atlas Optimization & Old-to-New Tile Mapping
- **Yaratilgan atlas:** `res://assets/tilesets/neon_city_atlas.png` (`144×144` px, lossless RGBA8, `2,055` bayt diskda, `0.08 MB` decoded RGBA8, `compress/mode=0`, `mipmaps/generate=false`, `Nearest`).
- **Padding / Bleed himoyasi:** `4×4` panjara (`36×36` katak = `2 px` margin + `32×32` tile + `4 px` separation).
- **Old-to-New Mapping ([neon_city_tileset.tres](resources/neon_city_tileset.tres) & [neon_city.gd](scripts/levels/neon_city.gd) `_set_city_tile()`):**

| Eski Source ID | Eski Fayl | Yangi Source ID | Yangi Atlas Koord (`col:row`) | Collision / One-Way Holati |
|---|---|---|---|---|
| `0..7` | `IndustrialTile_04/05/06/02/11/55/56/57` | `0` | `(0,0)`..`(3,1)` | Solid `(-16,-16)..(16,16)` saqlangan |
| **`8`, `9`** | `IndustrialTile_74/75` | **`0`** | **`(0,2)`, `(1,2)`** | **`one_way = true`**, `(-16,-16..16,-2)` saqlangan |
| `10..13` | `IndustrialTile_79/80/03`, `Box1` | `0` | `(2,2)`..`(1,3)` | Solid `(-16,-16)..(16,16)` saqlangan |
| **`14`** | `Fence1` | **`0`** | **`(2,3)`** | Narrow `(-10,-16)..(10,16)` saqlangan |

---

## 5. Sprite Batching, TileMap Rendering, Parallax, Import, Shader & Overdraw
- **Sprite Batching:** `AB_NO_PROPS_AND_LIGHTS` faqat `-11` draw call farqini bergani va atlasdan keyin sahna `32–40` draw call ga tushgani uchun `47` ta propni murakkab `MultiMesh2D`/atlasga o‘tkazishga hojat qolmadi (pozitsiya/Z-index/neon chiroqlar to‘liq saqlandi).
- **TileMap Rendering:** `rendering_quadrant_size = 16` (default) eng yaxshi natijani berdi; `SecretLaboratory` (`32` dc) va `FinalBattle` (`28–33` dc) ga tegilmadi.
- **Parallax & Import:** `5` ta parallax qatlam, `178/178` lossless `compress/mode=0`, `mipmaps=false` va `Nearest` saqlandi.
- **OMEGA-X Shader & Overdraw:** [`omega_x_cyber.gdshader`](shaders/omega_x_cyber.gdshader) o‘zgartirilmadi; Particle/VFX byudjetlari `8.4.5` ga qoldirildi.

---

## 6. Visual Fidelity Verification
- `probe_ab_842.gd` (`screenshots_before_842/`) va `probe_post_842.gd` (`screenshots_after_842/`) orqali `7` ta ssenariyda (`Main Menu`, `Neon City Intro/Rooftops/Industrial`, `Secret Laboratory`, `Final Battle Corridor`, `OMEGA-X Arena`) screenshot olindi.
- Statik `02_neon_city_intro` piksel farqi faqat **`0.21%`** (yomg‘ir/player idle kadri), `05_secret_laboratory` `0.10%`, `06_final_battle_corridor` `0.09%`. Vizual inspeksiyada texture bleeding, yo‘qolgan plitka, siljish yoki xiralashish (`blur`) **yo‘q**.

---

## 7. Before / After Natijalari (`Draw Calls`, `VRAM`, `Frame Time`, `Cold Load`)

| Metrika | Oldin (`8.4.1`) | Keyin (`8.4.2`) | O‘zgarish |
|---|---|---|---|
| `NeonCity` Intro Draw Calls | `247` | **`35`** | **`-85.8%`** |
| `NeonCity` Rooftops Draw Calls | `266` | **`32`** | **`-88.0%`** |
| `NeonCity` Industrial Draw Calls | `95` | **`40`** | **`-57.9%`** |
| `NeonCity` Sustained (`20s × 3` Rendered) Draw Calls | `247` | **`33`** | **`-86.6%`** (`60.0 FPS`, `med=16.66 ms`, `p95=16.78–16.94 ms`, `p99=16.90–17.16 ms`) |
| `NeonCity` Texture Memory / VRAM (OpenGL probe) | `16.15 / 24.38 MB` | `16.19 / 24.43 MB` | `+0.04 / +0.05 MB` (`~41 KB`) |
| `NeonCity` Cold Load (Headless) | `1594.81 ms` | **`406.06 ms`** | **`-74.5%`** |
| `NeonCity` Peak Static Memory (Headless) | `81.62 MB` | `81.53 MB` | `-0.09 MB` |
| `SecretLaboratory` / `FinalBattle` Draw Calls | `32` / `28–32` | `32` / `28–33` | Regressiya yo‘q |

- **24-kombinatsiyali headless benchmark** (`probe_mobile_performance_841.gd`) qayta o‘lchandi (`orphans=0`, `MOBILE_25_AUDIT overlaps=0 oob=0`, `LIFECYCLE_AUDIT base=102 end=102 orphans=0`). To‘liq jadval [MOBILE_PERFORMANCE_BASELINE.md](MOBILE_PERFORMANCE_BASELINE.md) ga qo‘shildi.

---

## 8. Flaky Regression Test Tahlili (`verify_player_weapon_sfx_823.gd`)
- **Sabab:** Testning 140-qatorida `player_footstep` (`4` ta tasodifiy takrorlanmas variant) uchun atigi `16` marta tasodifiy chaqirish qilingan ($4 \times (2/3)^{15} \approx 0.91\%$ ehtimol bilan 1 ta variant tushib qolishi mumkin — haqiqiy audio bug emas).
- **Yechim:** Test skriptiga deterministik `RandomNumberGenerator` (`seed = 82301`, `24` chaqiruv) qo‘yildi; production audio kodi va `.wav` fayllar o‘zgartirilmadi.

---

## 9. Test Natijalari va Qolgan Masalalar
- **`verify_graphics_optimization_842.gd`:** `75/75 PASS` (`EXIT=0 ERR=0`).
- **To‘liq regressiya (`17` skript + `35` sahna):** Barcha post-edit test natijalari yakuniy tekshiruvda tasdiqlanadi.
- **Qolgan masalalar (keyingi bosqichlarga):** `8.4.3` (CPU, Physics, Enemy AI), `8.4.4` (Audio/Cache), `8.4.5` (VFX/Particles), `8.4.6–8.4.8` (Mobile UI, Lifecycle, Real Android Hardware profiling), `21` unused PNG tozalash qarori va `Snake (F8 Studios)` GitHub open-repo litsenziya tekshiruvi.
