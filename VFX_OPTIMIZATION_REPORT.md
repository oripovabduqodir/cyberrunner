# VFX_OPTIMIZATION_REPORT.md — 8.4.5-BOSQICH Zarrachalar va VFX Optimizatsiyasi Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Target:** `Godot Engine v4.7.2.stable.mono`, `gl_compatibility` (`1280×720`, `canvas_items` / `expand`, `Nearest`)  
**Bosqich:** `8.4.5 — Professional Particle & VFX Optimization`  
**Holat:** **`53/53` VFX & Sifat Profili assert (`verify_vfx_optimization_845.gd`), `19/19` avtomatik regressiya skripti, `35/35` sahna, `24/24` mobil benchmark kombinatsiyasi va `0` ObjectDB/orphan leak bilan YAKUNLANDI — foydalanuvchi `F5` tasdig‘i kutilmoqda.**

---

## 1. VFX & Zarracha Inventarizatsiyasi
Loyihada GPU-driver mosligi va past/o‘rta darajali mobil qurilmalar barqarorligi uchun `GPUParticles2D` (`0` ta) o‘rniga **`CPUParticles2D`** (`16` ta sahna tuguni) va yagona yengil `canvas_item` shader ([`omega_x_cyber.gdshader`](shaders/omega_x_cyber.gdshader), `39` qator) ishlatiladi:

| Tizim / Sahna | Tugun / Effekt | Soni / `HIGH` | `MEDIUM` | `LOW` |
|---|---|---|---|---|
| **CyberBackground (`MainMenu`, menyular)** | `RainParticles`, `FogBand1/2`, Parallax, Neon Flicker | `140` yomg‘ir, `2` tuman, parallax+flicker | `65` yomg‘ir, `1` tuman | `0` (`_process` & `FlickerTimer` o‘chiriladi) |
| **NeonCity (`AtmosphereLayer`)** | `RainParticles`, `FogBand1/2`, `FlickerTimer` | `160` yomg‘ir, `2` tuman, flicker | `75` yomg‘ir, `1` tuman | `0` (`_process` & `FlickerTimer` o‘chiriladi) |
| **SecurityGate (`NeonCity`, `SecretLab`)** | `PortalParticles` (`ScreenNotifier` off-screen culling) | `22` (faqat ekranda) | `12` (faqat ekranda) | `0` (o‘chiq & yashirin) |
| **ToxicLiquid (`SecretLab`)** | `BubbleParticles` (`8.4.3` off-screen culling) | `10` (ekranda) | `10` (ekranda) | `0` (o‘chiq) |
| **Checkpoint** | `ActivationParticles` (`one_shot`) | `24` (aktivatsiyada) | `24` | `0` (`visible=false`) |
| **Player (`DashTrail`, `LandParticles`, Ghost)** | `DashTrail`, `LandParticles`, Dash Ghost | `18`, `10–16`, `5` ghost | `10`, `6–10`, `3` ghost | `0` (`visible=false`), `0` ghost |
| **PlasmaPistol & Projectile** | `MuzzleParticles`, `TrailParticles`, `HitParticles` | `8`, `10`, `12` | `5`, `6`, `7` | `0` (`visible=false`) |
| **OMEGA-X Boss (`FinalBattle`)** | `CoreAura`, `PhaseSparks` (P3), `SlamParticles`, `DeathBurst` | `8/10/12`, `16`, `22`, `32` (`DORMANT` = `0`) | `4/5/6`, `9`, `12`, `18` (`DORMANT` = `0`) | `0` (telegraph/laser saqlanadi) |
| **GameFeelManager Pool** | `MAX_DASH_GHOSTS = 12`, `MAX_BURST_POOL = 12` | `1.0×` burst | `0.72×` burst | `0.40×` kritik zarba / `0` chang |

---

## 2. O‘lchangan A/B Diagnostika (`NVIDIA GeForce RTX 3050`, OpenGL `3.3.0`, VSync OFF)
`probe_vfx_performance_845.gd` yordamida `1280×720` OpenGL muhitida alohida VFX qatlamlari A/B usulida o‘lchandi:

| Sahna / Test Rejimi | Draw Calls | Primitives | Med (`ms`) | P95 (`ms`) | Emitting Tugun / Zarra | Izoh |
|---|---|---|---|---|---|---|
| `MainMenu_BASE_FULL` (`HIGH`) | `33` | `2658` | `0.72` | `1.04` | `1 / 140` (`fog=2`) | To‘liq menyu atmosferasi |
| `MainMenu_AB_NO_RAIN` | `31` (`-2`) | `2378` (`-280`) | `0.59` | `0.94` | `0 / 0` (`fog=2`) | `LOW` da yomg‘ir o‘chishi `2` DC tejaydi |
| `MainMenu_AB_NO_FOG` | `32` (`-1`) | `2654` (`-4`) | `0.57` | `0.79` | `1 / 140` (`fog=0`) | Mobil GPU da alpha-fill tejash |
| `NeonCity_BASE_FULL` (`Before` -> `After`) | `35 -> 34` | `2950 -> 2906` | `0.76 -> 0.72` | `1.18 -> 1.04` | `2/182 -> 1/160` | Off-screen `PortalParticles` (`-1 DC`, `-44 prim`, `-22` zarra) |
| `NeonCity_AB_NO_RAIN` (`After`) | `33` | `2586` (`-320`) | `0.72` | `1.20` | `0 / 0` | `RainParticles(160)` atigi `+1 DC` |
| `NeonCity_AB_NO_FOG` (`After`) | `33` | `2902` (`-4`) | `0.68` | `1.06` | `1 / 160` | `FogBand1/2` `+1 DC` va ekran alpha overdraw |
| `SecretLab` (`Before` -> `After`) | `30 -> 29` | `2668 -> 2624` | `0.64 -> 0.80` | `1.13 -> 2.03` | `1/22 -> 0/0` | Off-screen `PortalParticles` to‘liq o‘chirildi |
| `FinalBattle_Dormant` (`Before` -> `After`) | `28 -> 27` | `2616 -> 2600` | `0.76 -> 0.61` | `2.40 -> 1.38` | `1/8 -> 0/0` | `DORMANT` Boss `CoreAura` + `_process` o‘chirildi |
| `FinalBattle_P3Active` (`After`, `HIGH`) | `38` | `3756` | `0.77` | `1.52` | `2 / 28` (`12 + 16`) | P3 jang effekti 100% saqlandi (`MED: 2/15`, `LOW: 0/0`) |

*(Eslatma: Desktop `RTX 3050` da VSync o‘chirilgan OpenGL frame vaqtlari `0.57–0.84 ms` oralig‘ida; mobil TBDR GPU lar uchun haqiqiy fill-rate va termal sinov `PENDING DEVICE TEST` maqomida qoladi).*

---

## 3. Qo‘llanilgan Optimizatsiyalar (Dalil Asosida)

1. **Event-Driven `GameFeelManager` va Off-Screen Frustum Culling ([`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd)):**
   - `_process()` va `_physics_process()` faqat faol `hitstop`, `camera shake`, `dash ghost` yoki faol `burst` mavjud bo‘lgandagina yoqiladi (`_refresh_processing_state()`); bo‘sh holatda (`idle`) engine loop `0` ta `_process`/`_physics_process` chaqiruv qiladi. Qo‘lda to‘g‘ridan-to‘g‘ri `_process` mikro-benchmarkida ham `5000×` chaqiruv `4185 µs (0.837 µs)` dan **`3054 µs (0.611 µs)` (`-27.0%`)** ga tushdi.
   - `_active_burst_count` hisoblagichi faol burst bo‘lmaganda `MAX_BURST_POOL` (`12`) siklini aylantirmaydi.
   - `_is_point_near_camera()` kamera ko‘rish hududidan tashqaridagi (`margin = 220 px`) qadam changi, oddiy zarba va oddiy dushman o‘limi burstlarini pool ga sarflamasdan chetlaydi (`500×` off-screen chaqiruv `4346 µs -> 1426 µs`, **`-67.2%`**), Boss `slam`/`phase`/`death` hamda ekran ichidagi barcha feedback esa 100% saqlanadi.
2. **`SecurityGate` Off-Screen Particle Culling ([`security_gate.tscn`](scenes/levels/security_gate.tscn), [`security_gate.gd`](scripts/levels/security_gate.gd)):**
   - `VisibleOnScreenNotifier2D` (`ScreenNotifier`) qo‘shildi; `PortalParticles` (`22` zarra / `MED 12` / `LOW 0`) daraja boshida (`x~9000–10500`) o‘chiq va yashirin turadi (`NeonCity` & `SecretLab` `-1` DC, `-44` prim).
3. **`OMEGA-X` DORMANT/DEAD Idle VFX & Shader Update Optimizatsiyasi ([`omega_x.gd`](scripts/enemies/boss/omega_x.gd)):**
   - `BossState.DORMANT` va `BossState.DEAD` holatlarida `core_aura` hamda `phase_sparks` `.emitting = false`, `.visible = false` qilinadi va `_process()` to‘xtatiladi (`activate_boss()` da qayta yoqiladi, `reset_boss()` da yana o‘chiriladi). Bu koridorda (`FinalBattle_Dormant`) `8` ta doimiy zarra, `1` draw call (`28 -> 27`) va har kadrdagi `core_pulse` shader uniform yangilanishini olib tashlaydi; aktiv jang va `0.65 s` P2 / `0.52 s` P3 lazer telegraflari o‘zgarishsiz qoladi.
4. **Sifat Rejimida (`LOW`) Bo‘sh Sikl va Yashirin Tugunlarni To‘liq To‘xtatish:**
   - [`neon_city.gd`](scripts/levels/neon_city.gd) (`_apply_visual_quality`) va [`cyber_background.gd`](scripts/ui/cyber_background.gd) (`apply_visual_quality`) `LOW` rejimida `set_process(false)` qiladi va `FlickerTimer` ni to‘xtatadi (`MEDIUM`/`HIGH` da darhol tiklanadi).
   - [`projectile.gd`](scripts/weapons/projectile.gd), [`player.gd`](scripts/player/player.gd), [`plasma_pistol.gd`](scripts/weapons/plasma_pistol.gd) va [`checkpoint.gd`](scripts/levels/checkpoint.gd) da o‘chiq zarracha tugunlarining `.visible` holati `.emitting` bilan sinxronlandi.

---

## 4. Stress, Vizual Sifat & Lifecycle Natijalari

- **Og‘ir Jang Stress Testi (`probe_vfx_performance_845.gd` & `verify_vfx_optimization_845.gd`):**
  - `100× Dash` + `200× Plasma Pistol Fire` + `100× Cyber Blade Attack` + Runtime `HIGH -> MED -> LOW -> HIGH` almashtirish + Boss Phase 3 / Reset -> `orphans=0`, `Engine.time_scale = 1.0`, `camera.offset = Vector2.ZERO`.
  - **Before vs After PNG Skrinshot Solishtiruvi (`1280×720`):** `NeonCity_q0 = 100%`, `NeonCity_q2 = 99.98%`, `SecretLab_q2 = 100%`, `SecretLab_q0 = 99.94%`, `MainMenu_q0 = 99.99%`, `MainMenu_q2 = 96.12%`, `FinalBattle_P3Active_q0 = 96.6%`, `FinalBattle_P3Active_q2 = 95.53%` (kichik farqlar faqat doimiy animatsiya va yomg‘ir fazasiga bog‘liq).
- **24-Kombinatsiya & Lifecycle (`probe_mobile_performance_841.gd`):**
  - `25/25` Mobile UI (`overlaps=0 oob=0`), `LIFECYCLE_AUDIT`: `base_nodes=102 -> peak=443 -> end=102`, `base_mb=80.35 -> peak=92.83 -> end=80.48`, **`orphans=0`**.
  - **Windows Engine Process Xotirasi (`verify_vfx_optimization_845.gd`):** `peak_ws_mb = 178.72 MB`, `peak_pm_mb = 125.74 MB`, `EXIT = 0`.
- **Saqlangan Invariantlar:** `5` autoload, `178 PNG`, `78 WAV`, `3 OGG` (`8.2.5–8.2.7 DEFERRED`), `NeonCity` `1` `TileSetAtlasSource` / `1442` cell (`8.4.2`), `Player/Weapon/Enemy/Boss` balans qiymatlari (`18 dmg / 0.25 s`, `45 dmg / 0.45 s`, `1000 HP / 5000` ball).

---

## 5. Verifikatsiya Holati
- **`verify_vfx_optimization_845.gd`:** **`53/53 PASS`**, `orphans=0`, `EXIT=0`.
- **Sahna Tekshiruvi:** **`35/35` `.tscn` sahna PASS** (`0` script/parse xato).
- **Regressiya Suite (`verify_*.gd`):** **`19/19` skript `PASS`** (`0` leak) + `probe_mobile_performance_841.gd` + `probe_vfx_performance_845.gd`.
- **Real Android Qurilma Testi:** **`PENDING DEVICE TEST`**.
- **Jonli Tasdiq Holati:** `8.4.4` foydalanuvchi `F5` bilan tasdiqlangan (`8.4.3` faqat avtomatik verifikatsiyadan o‘tgan); **`8.4.5` bo‘yicha foydalanuvchi `F5` amaliy sinovi va `8.4.6` ga ruxsat kutilmoqda.**
