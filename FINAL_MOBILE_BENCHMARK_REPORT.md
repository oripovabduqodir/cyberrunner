# FINAL_MOBILE_BENCHMARK_REPORT.md — 8.4.1–8.4.8 Yakuniy Benchmark Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Muhit:** `Windows 11 Pro 10.0.26300`, `11th Gen Intel(R) Core(TM) i7-11600H @ 2.90GHz (12 threads)`, `16,122.8 MB RAM`, `NVIDIA GeForce RTX 3050 Laptop GPU` (OpenGL `3.3.0 Compatibility`), `Godot v4.7.2-stable Mono`.  
**Cheklov:** Desktop Windows / Headless natijalari haqiqiy Android SoC FPS, termal yoki batareya ko‘rsatkichi emas (**Android: `PENDING DEVICE TEST`**). FPS limiter yoqilgan rejim (`30`/`60 FPS`) apparat maksimal imkoniyatini aks ettirmaydi.

---

## 1. Yakuniy Rendered OpenGL Benchmarklari (`probe_final_mobile_readiness_848.gd`, `1280×720`, VSync OFF, `max_fps = 0`)

### A. Qisqa 7-Ssenariy Qamrovi (`warmup=0.5s, measure=1.0s, rep=1`)
| Ssenariy | Avg FPS | Med (ms) | P95 (ms) | P99 (ms) | Max (ms) | DC | Prim | Static (MB) | Tex / VRAM (MB) | Nodes | Emitting (`p_emit`) | Orphans |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `MainMenu` | `1369.4` | `0.61` | `1.41` | `2.02` | `2.83` | `32.4` | `2230` | `69.77` | `9.93 / 16.12` | `102` | `140` | `0` |
| `NeonCity_Intro` | `648.6` | `1.12` | `4.22` | `5.31` | `6.12` | `34.0` | `2906` | `82.85` | `16.00 / 24.23` | `420` | `160` | `0` |
| `NeonCity_Rooftops` | `1057.7` | `0.83` | `1.66` | `2.18` | `4.53` | `34.2` | `3027` | `83.08` | `16.00 / 24.23` | `423` | `160` | `0` |
| `NeonCity_Industrial` | `1264.5` | `0.71` | `1.26` | `1.84` | `2.51` | `48.0` | `5154` | `83.15` | `16.17 / 26.52` | `421` | `160` | `0` |
| `SecretLab_Combat` | `617.6` | `1.18` | `3.85` | `4.71` | `5.33` | `30.6` | `2569` | `87.40` | `19.34 / 29.60` | `444` | `10` | `0` |
| `FinalBattle_Corridor` | `1458.7` | `0.63` | `1.06` | `1.49` | `10.50` | `35.0` | `2584` | `86.91` | `25.26 / 35.52` | `306` | `0` | `0` |
| `OMEGA_X_Phase03` | `1641.5` | `0.57` | `0.80` | `0.96` | `2.80` | `40.3` | `3671` | `87.07` | `25.26 / 35.55` | `309` | `28` | `0` |

### B. Uzoq Barqaror (`5.0 s warm-up + 20.0 s`) Rendered O‘lchovlar
| Ssenariy | Takrorlar | Avg FPS | Med (ms) | P95 / P99 (ms) | DC | Proc / Phys (ms) | Static / Tex / VRAM (MB) | Izoh |
|---|---|---|---|---|---|---|---|---|
| `MainMenu` | `3× 20s` | `144.9–145.0`* | `6.90` | `6.93–6.94 / 6.96` | `34.0` | `0.401–0.478 / 0.044–0.071` | `70.33 / 9.93 / 18.16` | \*Windows DWM `144 Hz` oyna sinxronlashuvi |
| `NeonCity_Intro` | `3× 20s` | `1401.9–1516.7` | `0.62–0.65` | `0.91–1.06 / 1.21–1.68` | `33.0–34.1` | `1.879–7.551 / 0.690–0.744` | `83.91 / 14.71 / 33.10` | `p_emit=160`, `orphans=0` |
| `OMEGA_X_Phase03` | `1× 20s` | `1074.3` | `0.79` | `1.72 / 3.00` | `49.3` | `4.323 / 1.678` | `82.22 / 24.45 / 38.88` | `p_emit=28`, `orphans=0` |

---

## 2. Headless Mikro-Benchmarklar va `24`-Kombinatsiya (`8.4.8`)
- **`MICRO_848` (`probe_final_mobile_readiness_848.gd --mode=headless`):**
  - `AimAssist` (`400` juft): **`6.08 µs / pair`** (`8.4.1/8.4.2` `36.22 µs` ga nisbatan keshlangan).
  - `Projectile` raycast (`12×150`): **`7.75 µs / tick`**.
  - `NeonCity_Spawn` AI (`14` dushman): **`10.71 µs / step`**.
  - `AudioManager` spatial (`1000×`): **`1.506 ms`**, `AudioRegistry.resolve_stream` (`1500×`): **`6.416 ms` (`4.277 µs / call`)**, `1499` cache hit.
- **`24` Kombinatsiya (`probe_mobile_performance_841.gd`, `MOBILE24_848_EXIT=0`):**
  - `MainMenu` (`cold=111.60 ms`, `58` node): `peak_mb=64.71`, `phys_ms=0.087–5.252`.
  - `NeonCity` (`cold=814.50 ms`, `376` node, `1442` cell, `ts_src=1`): `peak_mb=82.48–82.52`, `phys_ms=0.674–3.614`.
  - `SecretLaboratory` (`cold=271.12 ms`, `399` node, `1604` cell, `ts_src=1`): `peak_mb=89.35–89.37`, `phys_ms=0.701–1.039`.
  - `FinalBattle` (`cold=295.58 ms`, `261` node, `777` cell, `ts_src=5`): `peak_mb=93.38–93.45`, `phys_ms=0.797–2.901`.
  - `MOBILE_25_AUDIT`: `25/25`, `overlaps=0, oob=0`; `LIFECYCLE_AUDIT`: `102 -> 443 -> 102` node, `80.84 -> 93.34 -> 80.97 MB`, `orphans=0`.
- **Windows Jarayon Xotirasi:**
  - Headless QA (`verify_final_mobile_readiness_848.gd`): `peak_ws_mb = 170.32 MB`, `peak_pm_mb = 125.30 MB`.
  - Rendered OpenGL (`probe_final_mobile_readiness_848.gd`): `peak_ws_mb = 288.43–303.34 MB`, `peak_pm_mb = 335.65–362.03 MB`.

---

## 3. `8.4.1` -> `8.4.8` Solishtirma Jadvali (Bir Xil Metodologiyalar Bo‘yicha)

| Metrika (Metodologiya) | `8.4.1` Baza | Oraliq (`8.4.2–8.4.7`) | `8.4.8` Yakuniy | Izoh |
|---|---|---|---|---|
| `NeonCity` Intro Draw Calls (OpenGL) | `247` | `35` (`8.4.2`) / `34` (`8.4.5`) | **`33.0–34.1`** (`5s+20s×3`) | `TileSetAtlasSource` `15 -> 1` |
| `NeonCity` Rooftops Draw Calls (OpenGL) | `266` | `32` (`8.4.2`) / `35` (`8.4.3`) | **`34.2`** (`rep=1`) | Atlas + culling saqlangan |
| `NeonCity` Industrial Draw Calls (OpenGL) | `95` | `40` (`8.4.2`) / `43` (`8.4.3`) | **`48.0`** *(kamera `x=6600`)* | Har xil kamera pozitsiyasida dekor ko‘pligi |
| `SecretLab` / `FinalBattle` Draw Calls | `32 / 27` | `29 / 27` (`8.4.5`, idle) | **`30.6 / 35.0–49.3`** *(jangovar/P3)* | Sahnalararo `SecurityGate`/`DORMANT` culling |
| `TileSetAtlasSource` (`NeonCity`) | `15` | `1` (`8.4.2`) | **`1`** (`144×144` atlas) | `1442` cell o‘zgarishsiz |
| `AimAssist` mikro-benchmark (`400×`) | `36.22 µs` | `1.77 µs` (`8.4.3`) | **`6.08 µs`** *(yuklangan sahna)* | Guruh keshi faol (`0` takror skan) |
| `Projectile` ray query mikro (`12×150`) | `34.56 µs` | `25.65 µs` (`8.4.3`) | **`7.75 µs`** | Qayta ishlatiluvchi `PhysicsRayQueryParameters2D` |
| `AudioRegistry.resolve_stream` (`1500×`) | `12.611 µs` | `8.723 µs` (`8.4.4`) | **`4.277 µs`** | `1499` hit (`99.93%`) |
| Safe Area UI Chiqishlari (`300` ssenariy) | `942` (`8.4.6` before) | `0` (`8.4.6` / `8.4.7`) | **`0`** (`300/300`) | `ov=0, vp_oob=0, safe_oob=0` |
| Regressiya Skriptlari (`verify_*`) | `53/53` (`8.4.1`) | `22/22` (`8.4.7`) | **`23/23`** (`834/834` `8.4.8`) | `35/35` sahna, `0` orphan, `0` leak |

---

## 4. Vizual Skrinshot Pariteti (`screenshots_after_848/`, `1280×720` OpenGL)
- Barcha `10` ta maqsadli hudud olindi (`01_main_menu`..`10_game_completed`) va `read_file` orqali ko‘zdan kechirildi: `Nearest` piksel san’ati tiniq, plitka chetlarida pixel bleeding/seam yo‘q, `OMEGA-X` `Phase 01/02/03` palitralari va `Mission Complete` to‘g‘ri ko‘rinadi.
- `02_neon_city_intro` (`8.4.2` bilan ayni pozitsiyada): **`98.94%`** piksel mosligi; `10_game_completed` (`8.4.6` bilan): **`93.22%`** piksel mosligi; qolgan sahnalarda (`03..06`) esa `32.99%–68.00%` farq kamera koordinatasi, animatsiya kadri va yomg‘ir pozitsiyasi turlichaligidan kelib chiqqan.
