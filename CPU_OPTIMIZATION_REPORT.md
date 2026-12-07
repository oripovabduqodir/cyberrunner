# CPU_OPTIMIZATION_REPORT.md — 8.4.3-BOSQICH CPU, Physics va Enemy AI Optimallashtirish Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Target:** `Godot Engine v4.7.2.stable.mono` (`gl_compatibility`, `1280×720`, `60 Hz` Physics)  
**Bosqich:** `8.4.3 — Professional CPU, Physics & Enemy AI Optimization`  
**Holat:** **TEXNIK JIHATDAN YAKUNLANDI (`74/74` CPU assert, `18/18` test skripti, `35/35` sahna `EXIT=0`, `0` leak; foydalanuvchining `F5` amaliy tasdig‘i kutilmoqda).**

---

## 1. Executive Summary
- **Maqsad:** `60 Hz` fizika aniqligini, jangovar balansni, `8.4.2` grafika/draw-call (`35/32/40`) natijalarini va `OMEGA-X` boss jangi sifatini saqlagan holda `MEDIUM-841-2` (`AimAssist` + `EnemyBase` CPU/AI xarajati) va `LOW-841-1` (`Pickup`/`ToxicLiquid`/`KeycardPickup` off-screen `_process()`) muammolarini bartaraf etish.
- **Asosiy O‘lchangan Natijalar (`probe_cpu_baseline_843.gd`, Before -> After):**
  - **`AimAssist` (`400` juft chaqiruv):** `36.22 µs` -> **`1.77 µs`** (**`-95.1%` / `20.5×` tezroq**).
  - **`Projectile` swept raycast (`12` faol snaryad × `150` tick):** `34.56 µs` -> **`25.65 µs`** (**`-25.8%`**, per-tick `PhysicsRayQueryParameters2D.create()` va `[RID]` ajratishlari nolga tushirildi).
  - **Enemy AI step (`120` physics tick mikro-benchmark):**
    - `NeonCity` (Spawn, barcha `14` dushman uzoq): `116.72 µs` -> **`25.35 µs`** (**`-78.3%`**).
    - `NeonCity` (Mid, `3` yaqin + `11` uzoq): `126.93 µs` -> **`61.20 µs`** (**`-51.8%`**).
    - `SecretLaboratory` (Mid, `2` yaqin + `10` uzoq): `107.53 µs` -> **`22.33 µs`** (**`-79.2%`**).
  - **Sahna bo‘yicha faol `_process()` node’lari (`proc_nodes`):** `NeonCity` `29 -> 4` (**`-86.2%`**), `SecretLaboratory` `27 -> 3` (**`-88.9%`**), `FinalBattle` `17 -> 4` (**`-76.5%`**).
  - **Fonsiz doimiy `RayCast2D` polling (`rays`):** `NeonCity` `14 -> 0`, `SecretLaboratory` `14 -> 0`, `FinalBattle` `4 -> 0` (endilikda faqat kerakli kadrda `force_raycast_update()` chaqiriladi).
  - **Qo‘shimcha fizika/tuzoq tejamkorligi:** `LaserTrap` va `ElectricTrap` o‘yinchi ichkarida bo‘lmaganda `set_physics_process(false)` qilindi; `HealthComponent` (`invincibility_duration=0` bo‘lgan barcha dushmanlar) va to‘lgan `EnergyComponent` bo‘sh `_process()` siklidan chiqarildi.
- **Cheklov:** Barcha natijalar Windows ishlab chiqish mashinasida (Headless + Desktop OpenGL Compatibility) o‘lchangan; real Android qurilma CPU/thermal natijalari hali **`PENDING DEVICE TEST`**.

---

## 2. Test Muhiti va Baseline Hujjatlari
- **OS / CPU / RAM:** `Windows 11 Pro 10.0.26300`, `11th Gen Intel(R) Core(TM) i7-11600H @ 2.90GHz (12 threads)`, `15.74 GB` (`16,122.8 MB`).
- **GPU (Rendered regressiya):** `NVIDIA GeForce RTX 3050 Laptop GPU` (`OpenGL 3.3.0 NVIDIA 610.91 Compatibility`).
- **Metodologiya:** `probe_cpu_baseline_843.gd` (`Before` va `After` bir xil sahnalar, hududlar va mikro-benchmarklar), `probe_mobile_performance_841.gd` (`24` kombinatsiya + Mobile UI `25` + Lifecycle), `probe_post_842.gd` (Rendered OpenGL Draw Calls) va `verify_cpu_optimization_843.gd` (`74` assert).

---

## 3. Audit Topilmalari (Kod Bo‘yicha Haqiqiy CPU/Physics Nuqtalari)

| Tizim / Fayl | Aniqlangan Ortiqcha Yuk | Ta’sir Darajasi | Yechim Strategiyasi |
|---|---|---|---|
| `scripts/components/aim_assist.gd` | Har physics kadrda `2×` `get_nodes_in_group(&"enemies")`, bir kadrda `2×` to‘liq dushman+LOS sikli; Desktop rejimda ham `_process()` | **Yuqori (`MEDIUM-841-2`)** | `node_added`/`node_removed` + `250 ms` TTL guruh keshi, bitta o‘tishda ranged+melee skan (`50 ms` / `24 px` / freed himoyasi), `set_process(enabled)` |
| `scripts/enemies/enemy_base.gd` + 4 subclass | `14` (`NeonCity`) va `12` (`SecretLab`) dushman har `60 Hz` tickda to‘liq AI/raycast (`FloorCheckRay`, `WallCheckRay`, `LineOfSightRay`), bir tickda `2×` `intersect_ray`, o‘lgandan keyin ham `_physics_process` | **Yuqori (`MEDIUM-841-2`)** | Gisterezisli `AITier` (`ACTIVE` `<=820/940 px`, `WARM` `<=1500/1650 px` `1/3`, `DISTANT` `1/12`), on-demand `force_raycast_update()`, `frame` darajali LOS keshi, zarar olganda tezkor uyg‘onish, Boss/summoned drone istisnosiz `ACTIVE` |
| `scripts/weapons/projectile.gd` & `cyber_blade.gd` | Har aktiv snaryad har `60 Hz` tickda `PhysicsRayQueryParameters2D.create()` va `[RID]` massivi yaratadi | **O‘rta** | `_ray_query` / `_melee_ray_query` va `_exclude_rids` obyektlarini qayta ishlatish |
| `scripts/levels/pickup.gd`, `toxic_liquid.gd`, `keycard_pickup.gd` | Ekrandan `2000–7000 px` uzoqdagi `Pickup` (`9/7/6`), `ToxicLiquid` (`2`) va `Keycard` (`1`) har kadr `_process()` + bubble zarralarini yuritadi | **Past (`LOW-841-1`)** | `VisibleOnScreenNotifier2D` bilan `_process()` va zarrachalarni faqat ekranda ko‘ringanda yoqish (`Area2D` yig‘ish va zarar signallari o‘zgarmaydi) |
| `scripts/hazards/laser_trap.gd`, `electric_trap.gd` | O‘yinchi tuzoq ichida bo‘lmasa ham har `60 Hz` `_physics_process()` ishlaydi | **O‘rta-Past** | Faqat `body_entered` (`Player`) dan `body_exited` gacha `set_physics_process(true)` |
| `scripts/components/health_component.gd`, `energy_component.gd`, `player.gd` | `invincibility_duration=0` bo‘lgan barcha dushmanlar `_process()` yuritadi; to‘lgan `EnergyComponent` ham tekshiradi; `Player` har tick `modulate = Color.WHITE` yozadi | **O‘rta-Past** | Talab bo‘lganda `set_process(true)` yoqish (`spend`/i-frames), `modulate != Color.WHITE` tekshiruvi |
| `scripts/autoload/audio_manager.gd:700` | Har 2D SFX ijrosida `get_nodes_in_group(&"player")` | **Keyingi bosqich (`8.4.4`)** | Audit jadvaliga muvofiq `8.4.4 Audio & Memory Optimization` ga qoldirildi |

---

## 4. `AimAssist` Optimallashtirishi ([aim_assist.gd](scripts/components/aim_assist.gd))
- **`node_added` / `node_removed` + TTL (`250 ms`) guruh keshi:** `_enemy_cache` faqat `EnemyBase` yoki `OmegaXBoss` qo‘shilganda/o‘chirilganda yoki `250 ms` o‘tganda yangilanadi; `_exit_tree()` signallarni toza uzadi.
- **Bir o‘tishda Ranged + Melee skan:** `player.gd:174-175` ketma-ket `get_aim_direction()` va `get_melee_aim_direction()` chaqirganda bitta `_scan_best_targets()` ikkala nishonni birga topadi; o‘sha kadr (`Engine.get_physics_frames()`) yoki `50 ms` / `24 px` oynasida va nishon tirik bo‘lsa qayta raycast/tsikl bajarilmaydi. Yo‘nalish vektori esa har kadr jonli qayta hisoblanadi.
- **Desktop zero-overhead:** `set_enabled(false)` da `set_process(false)` va `los_ray.enabled = false` qo‘llanadi.
- **Natija:** `MICRO_AIM` (`400` juft chaqiruv): `36.22 µs` -> **`1.77 µs`** (`-95.1%`).

---

## 5. Enemy AI Tiering va Raycast Jadvali ([enemy_base.gd](scripts/enemies/enemy_base.gd) + 4 Subclass)
- **Uch bosqichli `AITier` (Gisterezis bilan):**
  - `ACTIVE (0)`: kirish `<= 820 px`, chiqish `> 940 px` — to‘liq `60 Hz` AI, harakat va LOS (`detection_range <= 440 px` dan deyarli 2× keng bufer).
  - `WARM (1)`: kirish `<= 1500 px`, chiqish `> 1650 px` — deterministik staggered har `3`-tickda (`20 Hz`, `step_delta <= 0.06 s`) xavfsiz patrul va aniqlash.
  - `DISTANT (2)`: `> 1650 px` — deterministik staggered (`_ai_stagger_slot = abs(get_instance_id())`) har `12`-tickda (`5 Hz`); yerga qo‘ngan (`_ground_settled_frames >= 2`) bo‘sh patrul/turret/dronlar `move_and_slide()` va raycastlarni o‘tkazib yuboradi (`Velocity = 0`, `step_delta` clamplangan).
- **Qat'iy Qoidalar va Istisnolar:**
  - **Jang / Ta’qib / Zarar:** `ALERT`, `CHASE`, `SEARCH`, `ATTACK_WINDUP`, `ATTACK`, `RECOVERY`, `RETURN`, `HURT` va `take_damage()` (`_wake_lock_timer = 1.5 s`) har doim majburiy `ACTIVE` rejimda ishlaydi.
  - **Boss va Boss Chaqirgan Dronlar:** `OmegaXBoss` (`EnemyBase` dan meros olmagan) va `AttackDrone` (`_is_boss_summoned_unit() -> is_boss_summoned`) hech qachon `WARM`/`DISTANT` ga tushirilmaydi (`ACTIVE`).
  - **On-Demand Raycast & Frame LOS Keshi:** `FloorCheckRay`, `WallCheckRay` va `LineOfSightRay` da `enabled = false` qo‘yilib, faqat harakat/LOS kerak bo‘lgan tickda `force_raycast_update()` bajariladi; `_has_clear_los_now()` bir xil kadr va pozitsiyada qayta `intersect_ray()` chaqirmaydi (`2× -> 1×`).
  - **O‘limda To‘xtatish:** `_on_died()` darhol `set_physics_process(false)` qiladi (`reset_to_checkpoint_state()` esa tiriklarni tiklaydi).

---

## 6. Fizika, Snaryad, Tuzoq va Off-Screen Obyekt Optimallashtirishlari
- **`Projectile` & `CyberBlade`:** Har tickda `PhysicsRayQueryParameters2D.create()` o‘rniga `_ray_query` / `_melee_ray_query` va oldindan ajratilgan `_exclude_rids` ishlatildi (`MICRO_PROJ`: `34.56 µs -> 25.65 µs`, `-25.8%`). Swept raycast har kadrda to‘liq saqlandi (`anti-tunneling` 100%).
- **`LaserTrap` & `ElectricTrap`:** `_ready()` da `set_physics_process(false)`; faqat `Player` `body_entered`/`body_exited` oralig‘ida ishlaydi (`SecretLab` tuzoqlari bo‘sh paytda `0` physics tick).
- **`Pickup`, `ToxicLiquid`, `KeycardPickup`:** `VisibleOnScreenNotifier2D` orqali off-screen paytda `_process()` (va `ToxicLiquid.BubbleParticles`) to‘xtatiladi (`pickups_proc`: `9/9 -> 0/9`, `7/7 -> 0/7`, `6/6 -> 0/6`; `toxic_proc`: `2/2 -> 0/2`). Yig‘ish va zarar berish `Area2D` signallari o‘zgarishsiz qoldi.
- **`HealthComponent`, `EnergyComponent`, `Player`:** Bo‘sh i-frames / to‘liq energiya holatida `_process(false)` va `modulate != Color.WHITE` tekshiruvi.

---

## 7. Before vs After Miqdoriy Jadval (`probe_cpu_baseline_843.gd`)

| O‘lchov / Hudud | Before (`8.4.2`) | After (`8.4.3`) | Farq (`%`) |
|---|---|---|---|
| `MICRO_AIM` (`400×` ranged+melee jufti) | `36.22 µs` | **`1.77 µs`** | **`-95.1%`** |
| `MICRO_PROJ` (`12` snaryad × `150` tick) | `34.56 µs` | **`25.65 µs`** | **`-25.8%`** |
| `MICRO_AI` `NeonCity_SpawnAI` (`14` dushman) | `116.72 µs` | **`25.35 µs`** | **`-78.3%`** |
| `MICRO_AI` `NeonCity_MidAI` (`14` dushman) | `126.93 µs` | **`61.20 µs`** | **`-51.8%`** |
| `MICRO_AI` `SecretLab_MidAI` (`12` dushman) | `107.53 µs` | **`22.33 µs`** | **`-79.2%`** |
| `NeonCity` (`Intro` / `Rooftops` / `Industrial`) `proc_nodes` | `29` | **`4`** | **`-86.2%`** |
| `NeonCity_Rooftops` `phys_avg` (`ms`) | `16.855` | **`2.756`** | **`-83.6%`** |
| `NeonCity_Industrial` `phys_avg` (`ms`) / `max_ms` | `14.458 / 33.75` | **`2.964 / 19.29`** | **`-79.5%`** |
| `SecretLab_Spawn` `proc_nodes` / `act_phys` | `27 / 14` | **`3 / 5`** | **`-88.9% / -64.3%`** |
| `FinalBattle_BossP1` `phys_avg` (`ms`) / `max_ms` | `19.986 / 31.78` | **`2.152 / 18.97`** | **`-89.2%`** |
| `FinalBattle_BossP2` `phys_avg` (`ms`) / `max_ms` | `18.014 / 45.23` | **`1.640 / 19.15`** | **`-90.9%`** |
| `FinalBattle_BossP3` `phys_avg` (`ms`) / `max_ms` | `20.507 / 17.17` | **`2.279 / 16.90`** | **`-88.9%`** |
| Doimiy polling `RayCast2D` (`NeonCity` / `SecretLab` / `FinalBattle`) | `14 / 14 / 4` | **`0 / 0 / 0`** | **`-100%`** |
| Off-screen `pickups_proc` / `toxic_proc` / `keycards_proc` | `9,7,6 / 2 / 1` | **`0,0,0 / 0 / 0`** | **`-100%`** |
| Scene Load (`NeonCity` / `SecretLab` / `FinalBattle`, `probe_cpu`) | `770.30 / 316.13 / 263.68 ms` | **`637.05 / 258.18 / 237.08 ms`** | **`-17.3% / -18.3% / -10.1%`** |

*(Izoh: `TIME_PHYSICS_PROCESS` va `TIME_PROCESS` ba’zi `MainMenu` / scene yuklashdan darhol keyingi oynalarda Godot monitorining yuklash piki tufayli baland chiqishi mumkin; mikro-benchmarklar (`MICRO_*`) va steady-state hududlar (`Rooftops`, `Industrial`, `SecretLab_Mid`, `BossP1–P3`) haqiqiy ishchi CPU sarfini aks ettiradi).*

---

## 8. `24`-Kombinatsiyali Benchmark & Rendered OpenGL Regressiya Tekshiruvi
- **`probe_mobile_performance_841.gd` (`8.4.3` After):** Barcha `24` kombinatsiya (`4` sahna × `3` VFX × `2` FPS limit), **`25/25` Mobile UI** (`overlaps=0 oob=0`) va **Lifecycle** (`base_nodes=102 -> peak=442 -> end=102`, `orphans=0`) muvaffaqiyatli o‘tdi (`EXIT:0`). Steady-state `NeonCity vfx=0 fps=60`: `phys_ms=0.358`, `proc_ms=0.151`, `med=16.67 ms`, `fps=60.0`.
- **Rendered OpenGL Regressiya (`probe_post_842.gd`, `NVIDIA RTX 3050`):**
  - `main_menu`: `dc=33`, `tex_mb=9.93`, `vram_mb=16.14`
  - `secret_laboratory`: `dc=32`
  - `final_battle` (Corridor / Arena): `dc=30 / 35`
  - `neon_city` (`Intro / Rooftops / Industrial`): `dc=37 / 35 / 43`, `tex_mb=16.19`, `1442` tile cell, `1` TileSet source, `Nearest` saqlandi (`8.4.2` yutuqlari saqlangan).

---

## 9. Verifikatsiya, Avtomatik Testlar va Regressiya Natijalari
1. **`verify_cpu_optimization_843.gd` (`7` guruh):** **`74/74` assert `PASS` (`failed=0`, `orphans=0`, `EXIT:0`)** — `60 Hz` va `5` autoload, `Health/Energy` idle sleep, `EnemyBase` `DISTANT/ACTIVE` gisterezisi va zarar uyg‘onishi, Boss summoned drone `ACTIVE` istisnosi, `Projectile`/`CyberBlade` query qayta ishlatish, `LaserTrap`/`ElectricTrap` enter/exit wake, `AimAssist` single-pass va freed himoya, off-screen `Pickup`/`ToxicLiquid`/`Keycard` + to‘plash/zarar saqlanishi, `10×` Boss Retry va `20×` SceneTransition (`0` leak).
2. **To‘liq Avtomatik Suite (`18/18` Skript `EXIT=0`):**
   - `verify_cpu_optimization_843.gd` (`74/74`), `verify_graphics_optimization_842.gd` (`75/75`), `verify_mobile_audit_841.gd` (`53/53`), `verify_final_gameplay_838.gd` (`241/241`), `verify_game_feel_837.gd`, `verify_boss_fight_836.gd`, `verify_level_design_835.gd`, `verify_enemy_ai_834.gd`, `verify_combat_balance_833.gd`, `verify_player_movement_832.gd`, `verify_gameplay_audit_831.gd`, `verify_enemy_boss_sfx_824.gd`, `verify_player_weapon_sfx_823.gd`, `verify_soundtrack_822.gd`, `verify_audio_arch.gd`, `verify_omega_combat.gd`, `verify_omega_x.gd`, `probe_wm_close.gd`.
3. **Sahna Yuklash To‘plami:** **`35/35` `.tscn` sahna `EXIT=0`** (`0` script/parse error, `0` leak/orphan).

---

## 10. O‘zgartirilgan Fayllar Ro‘yxati va Qolgan Ishlar
- **Kod o‘zgarishlari (`16` skript):** `aim_assist.gd`, `enemy_base.gd`, `patrol_robot.gd`, `elite_robot.gd`, `attack_drone.gd`, `security_turret.gd`, `projectile.gd`, `cyber_blade.gd`, `pickup.gd`, `toxic_liquid.gd`, `keycard_pickup.gd`, `laser_trap.gd`, `electric_trap.gd`, `health_component.gd`, `energy_component.gd`, `player.gd`. *(Jami `16` ta skript fayli yaxshilandi; `178` PNG, `78` WAV, `3` OGG, `5` autoload va barcha jangovar/harakat/boss statistikalari o‘zgarmadi).*
- **Keyingi Bosqich (`8.4.4`):** Foydalanuvchi `F5` orqali dushman AI uyg‘onishi, jang, tuzoqlar va `OMEGA-X` boss jangini amaliy tasdiqlaganidan so‘ng **8.4.4 Audio & Memory Optimization** boshlanadi. **Real Android qurilma testi va APK eksporti (`9-bosqich`) hali bajarilmagan.**
