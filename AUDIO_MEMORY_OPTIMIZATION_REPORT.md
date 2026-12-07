# AUDIO_MEMORY_OPTIMIZATION_REPORT.md — 8.4.4-BOSQICH Audio va Xotira Optimallashtirish Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Target:** `Godot Engine v4.7.2.stable.mono` (`gl_compatibility`, `1280×720`, `60 Hz` Physics)  
**Bosqich:** `8.4.4 — Professional Audio & Memory Optimization`  
**Holat:** **TEXNIK JIHATDAN YAKUNLANDI (`155/155` Audio/Mem assert, `19/19` test skripti, `35/35` sahna `EXIT=0`, `0` leak; foydalanuvchining `F5` amaliy tasdig‘i kutilmoqda).**

---

## 1. Executive Summary
- **Maqsad:** `78` WAV (`2.33 MB`) va `3` OGG (`7.92 MB`) audio resurslari sifatini pasaytirmasdan, `8.2.5–8.2.7` ni `DEFERRED` holda qoldirib, `MEDIUM-841-2` (`AudioManager._get_spatial_reference_pos` takroriy `get_nodes_in_group(&"player")`), `AudioRegistry.resolve_stream()` takroriy `ResourceLoader.exists()` skanlari, `update_loop_2d_position()` O(N) loopi va sahnalararo audio cache siyosatini optimallashtirish.
- **Asosiy O‘lchangan Natijalar (`probe_audio_memory_844.gd`, Before -> After):**
  - **Spatial Reference Lookup (`1000×` chaqiruv):**
    - `NeonCity` (`Camera2D` faol): `1.149 ms` → **`0.571 ms`** (**`-50.3%`**, `group_lookups=0`).
    - `NeonCity` (`Player` fallback): `1.956 ms` → **`0.837 ms`** (**`-57.2%`**, `group_lookups: 1000 → 0`).
    - `MainMenu` (`Player` yo‘q): `1.764 ms` → **`0.511 ms`** (**`-71.0%`**, `group_lookups: 1000 → 1`).
  - **`AudioRegistry.resolve_stream()` (`1500×` chaqiruv):** `18.916 ms (12.611 µs/call)` → **`13.085 ms (8.723 µs/call)`** (**`-30.8%`**, `hits=1118`, `misses=7`, **`99.38%`** cache hit darajasi).
  - **Spatial Pre-Culling:** `play_sfx_at()` va `start_loop_2d()` endi `has_audio_file()` dan so‘ng darhol `_is_within_spatial_range()` ni tekshiradi; uzoqdagi dushman tovushlari `resolve_stream()`/`ResourceLoader.load()` ga yetib bormaydi.
  - **Cache Lifetime Policy:** Sahnalar almashishda **Common Audio** (`sfx/player/` va `sfx/weapons/`) va joriy musiqa oqimi cache da saqlanadi; sahnaga xos Enemy/Boss (`boss_death`, `enemy_attack` va h.k.) va eski musiqa OGG lari tozalanadi; dastur yopilishida `shutdown_for_exit()` 100% bo‘shatadi.
  - **Managed Loops `O(1)` (`_loop_owner_slot`):** `update_loop_2d_position()` va `stop_loop_2d()` endi `str(owner_key)` + massiv sikli o‘rniga `O(1)` slot jadvali bilan ishlaydi.
  - **Threaded Scene Load Baholashi (`SceneTransition`):** Tajribaviy `ResourceLoader.load_threaded_request` + `change_scene_to_packed()` Godot `4.7.2` headless chiqishda `12` ta `RefCounted` `ObjectDB` ogohlantirishi bergani uchun rad etildi (`0`-leak qoidasi ustuvor); mavjud toza sinxron `change_scene_to_file()` (`warm res_ms = 16.75–125.98 ms`) saqlandi.
- **Cheklov:** Windows ishlab chiqish muhitida o‘lchandi (`DisplayServerDummy`); real Android qurilma audio mixer/latency va RAM qiymatlari **`PENDING DEVICE TEST`**.

---

## 2. AudioManager Arxitekturasi va Pool Inventarizatsiyasi ([audio_manager.gd](scripts/autoload/audio_manager.gd))
- **Autoload:** Yagona global `/root/AudioManager` (`process_mode = PROCESS_MODE_ALWAYS`, jami `5` ta autoload saqlangan).
- **Audio Buslar ([default_bus_layout.tres](default_bus_layout.tres)):** `Master` (`AudioEffectLimiter` `-0.3 dB` ceiling / `-1.5 dB` threshold) ← `Music`, `SFX`, `UI`, `Ambience`.
- **Audio Player Node’lari (`18 + 19 = 37` doimiy bola node):**

| Pool / Tizim | Tip | Initial / Capacity | Desktop Limit | Mobile Limit | Process Mode |
|---|---|---|---|---|---|
| `MusicPlayerA / B` | `AudioStreamPlayer` | `2` | `2` (A/B crossfade) | `2` | `ALWAYS` |
| `AmbiencePlayerA / B` | `AudioStreamPlayer` | `2` | `2` | `2` | `PAUSABLE` |
| `_sfx_pool` | `AudioStreamPlayer` | `10` (`MAX_SFX_POOL`) | `8` | `5` | `PAUSABLE` |
| `_ui_pool` | `AudioStreamPlayer` | `4` (`MAX_UI_POOL`) | `4` | `4` | `ALWAYS` |
| `_sfx_2d_pool` | `AudioStreamPlayer2D` | `14` (`MAX_SFX_2D_POOL`) | `12` | `8` | `PAUSABLE` |
| `_loop_2d_pool` | `AudioStreamPlayer2D` | `5` (`MAX_LOOP_2D_POOL`) | `4` | `2` | `PAUSABLE` |

- **Voice Priority & Stealing:** `_acquire_pool_slot` va `_acquire_loop_slot` bir xil `id` uchun `max_polyphony` nazoratini (eng uzoq/eski ovozni almashtirish) va pool to‘lganda `incoming_priority >= victim_priority` asosida stealing bajaradi (`player_death=10`, `boss_death/explosion=10`, `player_hurt=8`, `plasma_fire=7`, `footsteps=1..2`). Stress testda `peak_sfx_voices=10`, `loops_active=2`.

---

## 3. Spatial Player Reference Cache (`MEDIUM-841-2` Yakuniy Yechim)
- **Oldingi holat:** `_get_spatial_reference_pos()` har bir spatial SFX / loop tekshiruvida yangi `Dictionary` yaratib, `get_viewport().get_camera_2d()` yoki `get_tree().get_nodes_in_group(&"player")` chaqirar edi.
- **Yangi Mexanizm:**
  - `_cached_camera: Camera2D`, `_cached_player: Node2D`, `_cached_viewport: Viewport` va `_player_lookup_exhausted: bool`.
  - `SceneTree.node_added` / `node_removed` signallari hamda `on_scene_changing()` (`invalidate_spatial_cache()`) cache ni avtomatik yangilaydi va tozalaydi (`shutdown_for_exit()` signallarni uzadi).
  - Har doim `is_instance_valid()` va `is_inside_tree()` tekshiriladi — freed `Player` yoki `Camera2D` hech qachon ishlatilmaydi.
  - Camera2D (`get_screen_center_position()`) → `Player` (`global_position`) fallback → `MainMenu` (`valid=false`, `_player_lookup_exhausted=true`) tartibi saqlandi.
  - Ichki issiq yo‘lda `_update_spatial_reference_vec()` `Dictionary` ajratmasdan `_spatial_ref_pos` (`Vector2`) yangilaydi.

---

## 4. AudioStream Cache & Cache Lifetime Policy ([audio_registry.gd](scripts/audio/audio_registry.gd))
- **Candidate Path Cache (`_variant_paths_cache`, `_missing_paths`):**
  - Oldin `resolve_stream()` har chaqiruvda `_collect_valid_paths()` orqali yangi `Array[String]` ajratib `ResourceLoader.exists()` chaqirar edi.
  - Endi yakka `"path"` yozuvlari to‘g‘ridan-to‘g‘ri `_stream_cache` / `_missing_paths` orqali o‘tadi, ko‘p variantli `"paths"` yozuvlari esa bir marta `_variant_paths_cache[cache_key]` da saqlanadi. Non-repeat random variatsiya va `SFX_ALIASES` to‘liq saqlandi.
- **Cache Lifetime Policy (Common / Enemy / Boss / Music):**
  - **Common Audio (`sfx/player/` + `sfx/weapons/` — `582,250` bayt diskda):** Sahnalar almashganda `_is_common_audio_path()` orqali cache da saqlanadi (ilk qadam/o‘q otishdagi disk kechikishi yo‘qoladi).
  - **Enemy Audio (`798,014` bayt diskda) va Boss Audio (`1,060,638` bayt diskda):** Sahnaga chiqishda (`on_scene_changing`) tozalanadi.
  - **Music OGG:** Faqat joriy ijro etilayotgan musiqa treki saqlanadi (`MainMenu` -> `LevelSelect` o‘tishida uzilmaydi). Ortiqcha murakkab LRU kiritilmadi.

---

## 5. Audio Format, Import & Decoded Memory Tahlili (`78` WAV + `3` OGG)
- **`78` WAV fayl (barchasi `44,100 Hz` Mono, jami `27.64 s`):**
  - Diskdagi manba `.wav` hajmi: **`2,440,902` bayt (`2.33 MB`)** (`Common: 582,250 B`, `Enemy: 798,014 B`, `Boss: 1,060,638 B`).
  - Godot QOA `.import` (`compress/mode=2`, `76` ta QOA `fmt3` + `2` ta kichik PCM16 `fmt1`, `loop_mode=0`): import qilingan disk hajmi **`721,023` bayt (`0.69 MB`)**.
  - RAM dagi siqilgan `AudioStreamWAV.data` hajmi: **`692,024` bayt (`0.66 MB`)** — *oldingi `MOBILE_PERFORMANCE_AUDIT.md` dagi `0.66 MB` qiymati aynan shu QOA siqilgan `data` o‘lchamidir*.
  - Nazariy to‘liq dekodlangan `PCM16` (`27.64 s × 44100 × 1 × 2`): **`2,437,470` bayt (`2.32 MB`)**.
- **`3` OGG Soundtrack (`544.04 s`, `loop=true`, `oggvorbisstr`):**
  - Diskda **`8,304,332` bayt (`7.92 MB`)**, `.import` stream **`8,536,908` bayt (`8.14 MB`)**. Streaming holda saqlangan; to‘liq PCM ga ochilmaydi.
- **Music Crossfade (`AudioPlayer A/B`):** Crossfade boshlanishida `1` → kesishishda `2` → yakunida `1` faol stream (`outgoing.stop(); outgoing.stream = null`), xotira `58.13 → 63.83 → 63.82 MB` (`~5.70 MB` birlamchi oqim warm-up dan so‘ng barqaror).

---

## 6. Scene Loading va Memory Lifecycle Tahlili (`3` takror: `COLD`, `WARM_1`, `WARM_2`)

| Sahna | Phase Breakdown (`WARM_2`: `res / inst / ready / first ms`) | Cold Load (`Before → After ms`) | Warm Load (`WARM_2 ms`) | `MEMORY_STATIC` (`MB`) | Nodes / Orphans |
|---|---|---|---|---|---|
| `main_menu.tscn` | `16.75 / 0.81 / 7.55 / 83.21` | `75.62 → 75.23` | `16.75` (`inst+ready=8.36`) | `64.29–76.50` | `102 / 0` |
| `neon_city.tscn` | `59.50 / 2.26 / 19.84 / 136.87` | `614.27 → 576.58` | `59.50` (`inst+ready=22.10`) | `82.39–83.38` | `419 / 0` |
| `secret_laboratory.tscn` | `72.35 / 2.68 / 20.04 / 152.39` | `232.08 → 214.02` | `72.35` (`inst+ready=22.72`) | `88.06–89.22` | `442 / 0` |
| `final_battle.tscn` | `125.98 / 2.09 / 5.70 / 187.91` | `236.03 → 224.76` | `125.98` (`inst+ready=7.79`) | `87.56–91.71` | `305 / 0` |

- **Long-Session & `probe_mobile_performance_841.gd` Lifecycle (`20× transition + 10× Boss Retry + 5× Restart`):** `base_nodes=102 → peak=442 → end=102`, `base_mb=80.31 → peak=92.81 → end_mb=80.44`, `orphans=0`.
- **Windows Engine Process Memory (`verify_audio_memory_optimization_844.gd`):** `peak_ws_mb = 181.97 MB` (`WorkingSet64`), `peak_pm_mb = 129.57 MB` (`PrivateMemorySize64`).
- **AudioManager Shutdown (`shutdown_for_exit`):** Takror chaqiriqqa chidamli, `18+19` playerning barcha `.stream` havolalari `null`, `registry = null`, `_cached_player/_cached_camera = null`, `0` ObjectDB leak.

---

## 7. Verifikatsiya, Regressiya va Qolgan Ishlar
- **`verify_audio_memory_optimization_844.gd` (`8` guruh):** **`155/155` assert `PASS`**, `orphans=0`, `0` ObjectDB leak (`EXIT:0`).
- **To‘liq Avtomatik Suite (`19/19` skript `EXIT=0`):** `844` (`155/155`), `843` (`74/74`), `842` (`75/75`), `841` (`53/53`), `838` (`241/241`), `837`, `836`, `835`, `834`, `833`, `832`, `831`, `audio_arch`, `822`, `823`, `824`, `omega_combat`, `omega_x`, `probe_wm_close`.
- **Sahnalar & 24-Kombinatsiyali Benchmark:** **`35/35` `.tscn` sahna `EXIT=0`**; `probe_mobile_performance_841.gd` barcha `24` kombinatsiya + `25/25` Mobile UI (`overlaps=0 oob=0`) `PASS`.
- **Qolgan Muammolar va Real Android Talablari:** Real Android Audio mixer latency, OpenSL ES/AAudio uzluksizligi, background/qo‘ng‘iroq focus pauza (`MEDIUM-841-3`, `8.4.7`) va real RSS/thermal o‘lchovi **`PENDING DEVICE TEST`**. Snake (`F8 Studios`) audio qayta tarqatish huquqi public GitHub release dan oldin tekshirilishi kerak.
