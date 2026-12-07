# AUDIO_ASSET_REQUIREMENTS.md — CYBER RUNNER Audio Resurslar Talablari (8.2.2–8.2.6 Bosqichlar)

Ushbu hujjat **CYBER RUNNER — THE LAST RESISTANCE** o‘yini uchun 8.2.1-bosqichda yaratilgan `AudioManager` va `AudioRegistry` tizimlariga keyingi bosqichlarda integratsiya qilinadigan barcha musiqa, muhit (ambience) va ovoz effektlari (SFX/UI) talablarini belgilaydi.

- **Badiiy uslub:** Cyberpunk, Dark Synthwave, Industrial Sci-Fi, Retro-Futuristic Electronics.
- **Litsenziya talabi (barcha resurslar uchun majburiy):** Tijoriy o‘yinlarda foydalanish va qayta ishlashga ruxsat beruvchi tasdiqlangan litsenziya — **CC0 (Public Domain)**, **CC BY 4.0** (muallif ko‘rsatilgan holda), yoki tekshirilgan **Royalty-Free Commercial Game Asset** litsenziyasi. Har bir integratsiya `ASSET_CREDITS.md` va `Credits Menu` ga kiritilishi shart.
- **Texnik tavsiya (Windows + Android):**
  - **Musiqa va Ambience:** `.ogg` (Ogg Vorbis, 44.1 kHz stereo, ~128–160 kbps — mobil xotira va APK hajmi uchun optimallashtirilgan, `loop = true`).
  - **Qisqa zarba/otish/UI SFX:** `.wav` (16-bit PCM 44.1 kHz mono/stereo, < 1.5s, minimal dekodlash kechikishi) yoki o‘rtacha davomiylikdagi portlash/boss effektlari uchun `.ogg`.

---

## 1. Musiqa Treklari (`assets/audio/music/`)

| № | Nomi / Registry ID | Holat (8.2.2) | Vazifasi | Tavsiya etilgan format | Loop | Taxminiy davomiyligi | Litsenziya / Manba | Papka / Fayl |
|---|---|---|---|---|---|---|---|---|
| 1 | Main Menu Theme (`main_menu`) | **Integratsiya qilindi** (`electric_pulse_short.ogg`) | Asosiy menyu, Level Select, Settings va Credits sahnalari uchun kiberpank synthwave mavzusi | OGG (Stereo, 44.1kHz) | Ha | 82.91 s (real fayl) | **CC BY 4.0** (DavidKBD) | `assets/audio/music/menu/electric_pulse_short.ogg` |
| 2 | Level 01 — Neon City (`neon_city`) | **Integratsiya qilindi** (`electric_pulse_full.ogg`) | Tez templi kiberpank synthwave harakat treki | OGG (Stereo, 44.1kHz) | Ha | 222.55 s (real fayl) | **CC BY 4.0** (DavidKBD) | `assets/audio/music/levels/electric_pulse_full.ogg` |
| 3 | Level 02 — Secret Laboratory (`secret_laboratory`) | **Umumiy trek ulandi** (`eternity_desolation_loop.ogg`; alohida lab treki yetishmaydi) | Qorong‘i, keskin industrial-sci-fi laboratoriya treki | OGG (Stereo, 44.1kHz) | Ha | 238.59 s (real fayl) | **CC BY 4.0** (DavidKBD) | `assets/audio/music/boss/eternity_desolation_loop.ogg` |
| 4 | Level 03 — Final Battle Approach (`final_battle`) | **Umumiy trek ulandi** (`eternity_desolation_loop.ogg`) | Minora kirish va yakuniy bosqich uchun tarang trek | OGG (Stereo, 44.1kHz) | Ha | 238.59 s | **CC BY 4.0** (DavidKBD) | `assets/audio/music/boss/eternity_desolation_loop.ogg` |
| 5 | Boss Phase 01 — Defense Mode (`boss_phase_01`) | **Integratsiya qilindi** (`eternity_desolation_loop.ogg`) | OMEGA-X 1-faza og‘ir boss jang mavzusi | OGG (Stereo, 44.1kHz) | Ha | 238.59 s | **CC BY 4.0** (DavidKBD) | `assets/audio/music/boss/eternity_desolation_loop.ogg` |
| 6 | Boss Phase 02 — Attack Mode (`boss_phase_02`) | **Uzluksiz Phase 01 treki davom etadi** (alohida Phase 2 treki yetishmaydi) | OMEGA-X 2-faza kuchaytirilgan variatsiya (qayta boshlanmasdan davom etadi) | OGG (Stereo, 44.1kHz) | Ha | 90–120 s (reja) | CC0 / CC BY 4.0 / RF | `assets/audio/music/boss/` |
| 7 | Boss Phase 03 — Overload Mode (`boss_phase_03`) | **Uzluksiz Phase 01 treki davom etadi** (alohida Phase 3 treki yetishmaydi) | OMEGA-X 3-faza kulminatsion overload treki | OGG (Stereo, 44.1kHz) | Ha | 75–110 s (reja) | CC0 / CC BY 4.0 / RF | `assets/audio/music/boss/` |
| 8 | Game Over Stinger (`game_over`) | **Yetishmaydi** (xavfsiz fade-out) | O‘yinchi mag‘lubiyatga uchraganda qisqa kiberpank stinger | OGG / WAV | Yo‘q (One-shot) | 3–6 s | CC0 / CC BY 4.0 / RF | `assets/audio/music/events/` |
| 9 | Level Completed Fanfare (`level_completed`) | **Yetishmaydi** (xavfsiz fade-out) | Sektor yakunlangandagi qisqa g‘alaba jingli | OGG / WAV | Yo‘q (One-shot) | 4–8 s | CC0 / CC BY 4.0 / RF | `assets/audio/music/events/` |
| 10 | Game Completed Theme (`game_completed`) | **Yetishmaydi** (xavfsiz fade-out) | Yakuniy OMEGA-X g‘alabasi va epilog musiqasi | OGG (Stereo, 44.1kHz) | Yo‘q (One-shot/outro) | 30–60 s | CC0 / CC BY 4.0 / RF | `assets/audio/music/events/` |

---

## 2. Muhit Tovushlari — Ambience (`assets/audio/ambience/`)

| № | Nomi / Registry ID | Vazifasi | Format | Loop | Davomiyligi | Litsenziya | Papka |
|---|---|---|---|---|---|---|---|
| 1 | Cyber Wind & Distant City (`menu_cyber_wind`) | Asosiy menyudagi tungi megapolis shamoli va uzoq neon g‘uvillashi | OGG | Ha | 20–45 s | CC0 / CC BY 4.0 / Tasdiqlangan RF | `assets/audio/ambience/` |
| 2 | Neon City Rain (`neon_city_rain`) | Shahar darajasidagi doimiy kiberpank yomg‘ir va uzoq trafik foni | OGG | Ha | 20–45 s | CC0 / CC BY 4.0 / Tasdiqlangan RF | `assets/audio/ambience/` |
| 3 | Secret Lab Reactor Hum (`secret_lab_hum`) | Yerosti laboratoriyasi reaktor g‘uvillashi va ventilyatsiya shovqini | OGG | Ha | 20–45 s | CC0 / CC BY 4.0 / Tasdiqlangan RF | `assets/audio/ambience/` |
| 4 | Tower Core Resonance (`tower_core_resonance`) | Markaziy AI minorasi ichidagi past chastotali elektr rezonansi | OGG | Ha | 20–40 s | CC0 / CC BY 4.0 / Tasdiqlangan RF | `assets/audio/ambience/` |

---

## 3. Player Ovoz Effektlari (`assets/audio/sfx/player/`)

| № | Nomi / Registry ID | Holat (8.2.3.1) | Vazifasi | Format | Loop | Davomiyligi | Litsenziya / Manba | Fayl / Papka |
|---|---|---|---|---|---|---|---|---|
| 1 | Cyber Footstep (`player_footstep`, 4 variatsiya) | **Integratsiya qilindi** | Metall/qattiq yuzada yugurish qadami (faqat yerda real harakatda, 0.28s ritm) | WAV (Mono, 44.1kHz) | Yo‘q | 0.108–0.115 s | CC0 (Kenney Impact Sounds) | `footsteps/player_footstep_01..04.wav` |
| 2 | Jump (`player_jump`) | **Integratsiya qilindi** | Qisqa mexanik-harakat sakrash impulsi | WAV (Mono, 44.1kHz) | Yo‘q | 0.210 s | CC0 (Kenney RPG Audio) | `movement/player_jump.wav` |
| 3 | Double Jump (`player_double_jump`) | **Integratsiya qilindi** | Havodagi futuristik energetik qo‘shimcha sakrash | WAV (Mono, 44.1kHz) | Yo‘q | 0.270 s | CC0 (Kenney Digital Audio) | `movement/player_double_jump.wav` |
| 4 | Land Impact (`player_land`, 3 variatsiya) | **Integratsiya qilindi** | Metall platformaga tushish zarbasi (tushish tezligiga qarab `-5.0..+1.5 dB`) | WAV (Mono, 44.1kHz) | Yo‘q | 0.223–0.300 s | CC0 (Kenney Sci-Fi Sounds) | `movement/player_land_01..03.wav` |
| 5 | Cyber Dash (`player_dash`) | **Integratsiya qilindi** | Tez energiya siljish impulsi | WAV (Mono, 44.1kHz) | Yo‘q | 0.360 s | CC0 (Kenney Sci-Fi Sounds) | `movement/player_dash.wav` |
| 6 | Player Hurt (`player_hurt`, 2 variatsiya) | **Integratsiya qilindi** | Kiborg zirhiga og‘ir metall zarba (i-frames himoyali) | WAV (Mono, 44.1kHz) | Yo‘q | 0.170 / 0.240 s | CC0 (Kenney Impact Sounds) | `combat/player_hurt_01..02.wav` |
| 7 | Player Death (`player_death`) | **Integratsiya qilindi** | Kiborg tizimi parchalanib o‘chishi (bir martalik) | WAV (Mono, 44.1kHz) | Yo‘q | 0.880 s | CC0 (Kenney Digital Audio) | `combat/player_death.wav` |

---

## 4. Qurol Ovoz Effektlari (`assets/audio/sfx/weapons/`)

| № | Nomi / Registry ID | Holat (8.2.3–8.2.3.1) | Vazifasi | Format | Loop | Davomiyligi | Litsenziya / Manba | Fayl / Papka |
|---|---|---|---|---|---|---|---|---|
| 1 | Plasma Pistol Fire (`plasma_fire`, 2 variatsiya) | **Integratsiya qilindi (8.2.3 tasdiqlandi)** | Kiberpank plazma pistolet otish ovozi (pitch & variatsiya almashinuvi bilan) | WAV (Mono, 44.1kHz) | Yo‘q | 0.280 s / 0.274 s | RF Commercial (Snake / F8 Studios)* | `plasma_pistol/plasma_fire_01.wav`, `plasma_fire_02.wav` |
| 2 | Empty Clip Click (`plasma_empty`) | **Integratsiya qilindi (8.2.3 tasdiqlandi)** | O‘q va zaxira tugaganda quruq mexanik trigger ovozi | WAV (Mono, 44.1kHz) | Yo‘q | 0.101 s | RF Commercial (Snake / F8 Studios)* | `plasma_pistol/plasma_empty.wav` |
| 3 | Plasma Reload Start (`plasma_reload`) | **Integratsiya qilindi (8.2.3 tasdiqlandi)** | Magazin ajratilishi va qayta o‘qlash boshlanishi | WAV (Mono, 44.1kHz) | Yo‘q | 0.154 s | RF Commercial (Snake / F8 Studios)* | `plasma_pistol/plasma_reload.wav` |
| 4 | Plasma Reload Complete (`plasma_reload_complete`) | **Integratsiya qilindi (8.2.3 tasdiqlandi)** | Zatvor / energiya yadrosi qulflanib o‘qlash tugashi | WAV (Mono, 44.1kHz) | Yo‘q | 0.159 s | RF Commercial (Snake / F8 Studios)* | `plasma_pistol/plasma_reload_complete.wav` |
| 5 | Weapon Equip (`weapon_equip`) | **Integratsiya qilindi (8.2.3 tasdiqlandi)** | Plasma Pistol qayta tiklanishi / olinishi | WAV (Mono, 44.1kHz) | Yo‘q | 0.367 s | RF Commercial (Snake / F8 Studios)* | `plasma_pistol/plasma_equip.wav` |
| 6 | Projectile Impact (`plasma_impact`, 2D) | **Integratsiya qilindi (8.2.3 tasdiqlandi)** | Snaryad devor yoki dushman zirhiga urilganda 2D uchqun zarbasi | WAV (Mono, 44.1kHz) | Yo‘q | 0.180 s | RF Commercial (Snake / F8 Studios)* | `shared/plasma_impact.wav` |
| 7 | Cyber Blade Slash (`blade_swing`, 3 variatsiya) | **Integratsiya qilindi** | Elektr energiya qilichi havoda kesish tovushi | WAV (Mono, 44.1kHz) | Yo‘q | 0.249–0.370 s | CC0 (Kenney RPG & Sci-Fi) | `cyber_blade/blade_swing_01..03.wav` |
| 8 | Cyber Blade Hit (`blade_hit`, 2 variatsiya) | **Integratsiya qilindi** | Energiya qilichi dushmanga tekkanda metall/elektr zarba (1 swing = max 1) | WAV (Mono, 44.1kHz) | Yo‘q | 0.212 / 0.123 s | CC0 (Kenney Impact Sounds) | `cyber_blade/blade_hit_01..02.wav` |
| 9 | Cyber Blade Equip (`blade_equip`) | **WAV & Registry tayyor; gameplayda almashtirish triggeri yo‘q** | Energiya qilichi mexanik/elektron faollashishi | WAV (Mono, 44.1kHz) | Yo‘q | 0.180 s | CC0 (Kenney RPG Audio) | `cyber_blade/blade_equip.wav` |
| 10 | Cyber Blade Energy (`blade_energy`) | **WAV & Registry tayyor; gameplayda alohida charge triggeri yo‘q** | Energiya qilichi zaryad / impuls effekti | WAV (Mono, 44.1kHz) | Yo‘q | 0.244 s | CC0 (Kenney Digital Audio) | `cyber_blade/blade_energy.wav` |

> \* **Huquqiy eslatma:** Snake (`F8 Studios`) audio hosilalarining tijoriy o‘yinda ishlatilishi `Please ReadMe.txt` da tasdiqlangan, biroq ochiq GitHub repository orqali qayta tarqatish huquqi release va `git push` dan oldin alohida tekshirilishi shart.

---

## 5. Dushman Ovoz Effektlari (`assets/audio/sfx/enemies/`)

| № | Nomi / Registry ID | Holat (8.2.4) | Vazifasi | Format | Loop | Davomiyligi | Litsenziya / Manba | Fayl / Papka |
|---|---|---|---|---|---|---|---|---|
| 1 | Patrol Robot SFX (`patrol_footstep` x3, `patrol_alert`, `patrol_attack`, `patrol_hurt` x2, `patrol_death`) | **Integratsiya qilindi** | Patrol Robot qadamlari (2D), aniqlash, zarba va portlash | WAV (Mono, 44.1kHz) | Yo‘q | 0.136–0.680 s | CC0 (Kenney) | `enemies/patrol/*.wav` (8 fayl) |
| 2 | Elite Robot SFX (`elite_footstep` x3, `elite_alert`, `elite_attack`, `elite_hurt` x2, `elite_death`) | **Integratsiya qilindi** | Elite Robot og‘ir qadamlari (2D), aniqlash, kuchli zarba va portlash | WAV (Mono, 44.1kHz) | Yo‘q | 0.215–0.740 s | CC0 (Kenney) | `enemies/elite/*.wav` (8 fayl) |
| 3 | Attack Drone SFX (`drone_engine` loop, `drone_alert`, `drone_attack`, `drone_hurt`, `drone_death`) | **Integratsiya qilindi** | Uchish dvigateli (2D loop, masofa himoyali), skaner, otish va portlash | WAV (Mono, 44.1kHz) | `drone_engine` Ha | 0.230–1.600 s | CC0 (Kenney) | `enemies/drone/*.wav` (5 fayl) |
| 4 | Security Turret (`turret_alert`, `turret_fire`, `turret_hurt`, `turret_death`) | **Integratsiya qilindi** | Nishonni aniqlash, lazer otish, zirh zarbasi va portlash | WAV (Mono, 44.1kHz) | Yo‘q | 0.148–0.720 s | CC0 (Kenney) | `enemies/turret/*.wav` (4 faol fayl) |
| 5 | Turret Rotate (`turret_rotate`) | **WAV & Registry tayyor; gameplayda silliq aylanish yo‘q** | Mexanik burilish effekti (`turret_rotate.wav`) | WAV (Mono, 44.1kHz) | Yo‘q | 0.220 s | CC0 (Kenney RPG) | `enemies/turret/turret_rotate.wav` |
| 6 | Enemy Projectile Impact (`enemy_projectile_impact`, 2D) | **Integratsiya qilindi** | Dron va Turret snaryadi to‘qnashuv zarbasi | WAV (Mono, 44.1kHz) | Yo‘q | 0.200 s | CC0 (Kenney Impact) | `enemies/shared/enemy_projectile_impact.wav` |

---

## 6. OMEGA-X Boss Ovoz Effektlari (`assets/audio/sfx/boss/omega_x/`)

| № | Nomi / Registry ID | Holat (8.2.4) | Vazifasi | Format | Loop | Davomiyligi | Litsenziya / Manba | Fayl / Papka |
|---|---|---|---|---|---|---|---|---|
| 1 | Boss Footsteps (`boss_footstep` x3) | **Integratsiya qilindi** | OMEGA-X og‘ir yurish qadamlari (0.48s ritm, 2D) | WAV (Mono, 44.1kHz) | Yo‘q | 0.260 s | CC0 (Kenney Impact) | `movement/boss_footstep_01..03.wav` |
| 2 | Activation & Phases (`boss_activate`, `boss_phase_01`, `boss_phase_02`, `boss_phase_03`) | **Integratsiya qilindi** | Arena qulflanishi + Phase 1 (`+0.42s` kechiktirilgan), Phase 2 va Phase 3 signal | WAV (Mono, 44.1kHz) | Yo‘q | 0.480–0.680 s | CC0 (Kenney) | `phases/*.wav` (4 fayl) |
| 3 | Boss Plasma (`boss_plasma_charge`, `boss_plasma_fire`, `boss_plasma_impact`) | **Integratsiya qilindi** | Telegraph charge, og‘ir plazma zambarak va snaryad zarbasi | WAV (Mono, 44.1kHz) | Yo‘q | 0.280–0.430 s | CC0 (Kenney) | `attacks/boss_plasma_*.wav` |
| 4 | Boss Melee (`boss_melee_swing`, `boss_melee_hit`) | **Integratsiya qilindi** | Yaqin zarba silkitishi va faqat zarar yetganda og‘ir urilish | WAV (Mono, 44.1kHz) | Yo‘q | 0.360 / 0.320 s | CC0 (Kenney) | `attacks/boss_melee_*.wav` |
| 5 | Boss Slam (`boss_slam_windup`, `boss_slam_impact`) | **Integratsiya qilindi** | Sakrash tayyorgarligi va polga shockwave zarbasi | WAV (Mono, 44.1kHz) | Yo‘q | 0.350 / 0.530 s | CC0 (Kenney) | `attacks/boss_slam_*.wav` |
| 6 | Boss Laser (`boss_laser_charge`, `boss_laser_fire`, `boss_laser_loop`, `boss_laser_end`) | **Integratsiya qilindi** | Telegraph, ochilish, bekor qilinadigan 2D loop va tugash sadosi | WAV (Mono, 44.1kHz) | `boss_laser_loop` Ha | 0.250–1.200 s | CC0 (Kenney) | `attacks/boss_laser_*.wav` |
| 7 | Drone Summon (`boss_drone_summon`) | **Integratsiya qilindi** | Boss tomonidan dron chaqirilishi (bir chaqiruvda 1 marta) | WAV (Mono, 44.1kHz) | Yo‘q | 0.263 s | CC0 (Kenney Digital) | `attacks/boss_drone_summon.wav` |
| 8 | Boss Overload (`boss_overload_attack`, `boss_overload_charge`) | **`attack` Phase 3 slamga ulandi; `charge` WAV tayyor (alohida charge holati yo‘q)** | Phase 3 overload hujum qatlami | WAV (Mono, 44.1kHz) | Yo‘q | 0.500 / 0.560 s | CC0 (Kenney) | `attacks/boss_overload_*.wav` |
| 9 | Boss Combat (`boss_hurt`, `boss_death`, `boss_explosion`) | **Integratsiya qilindi** | Cooldownli zarba, yakuniy o‘chish va portlash (`on_game_completed` da saqlanadi) | WAV (Mono, 44.1kHz) | Yo‘q | 0.260–1.350 s | CC0 (Kenney) | `combat/*.wav` (3 fayl) |

---

## 7. Atrof-muhit va Tuzoqlar (`assets/audio/sfx/environment/`)

| № | Nomi / Registry ID | Vazifasi | Format | Loop | Davomiyligi | Litsenziya | Papka |
|---|---|---|---|---|---|---|---|
| 1 | Checkpoint Activated (`env_checkpoint`) | Checkpoint faollashganda futuristik skaner tasdiqlash tovushi | WAV | Yo‘q | 0.4–0.8 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/environment/` |
| 2 | Security Door Open (`env_door_unlock`) | Keycard orqali pnevmatik xavfsizlik eshigi ochilishi | WAV | Yo‘q | 0.6–1.0 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/environment/` |
| 3 | Door Locked Buzz (`env_door_locked`) | Keycard bo‘lmaganda rad etish signali | WAV | Yo‘q | 0.25–0.4 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/environment/` |
| 4 | Laser Hazard Zap (`env_laser_hazard`) | Lazer tuzog‘i zarbasi (2D) | WAV | Yo‘q | 0.25–0.5 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/environment/` |
| 5 | Electric Trap Arc (`env_electric_shock`) | Elektr razryad tovushi (2D) | WAV | Yo‘q | 0.3–0.6 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/environment/` |

---

## 8. Pickuplar (`assets/audio/sfx/pickups/`)

| № | Nomi / Registry ID | Vazifasi | Format | Loop | Davomiyligi | Litsenziya | Papka |
|---|---|---|---|---|---|---|---|
| 1 | Health Pack (`pickup_health`) | Nano-shifo medkit olingandagi yumshoq synth chime | WAV | Yo‘q | 0.3–0.5 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/pickups/` |
| 2 | Ammo Pack (`pickup_ammo`) | O‘q-dori to‘plami olingandagi mexanik click-chime | WAV | Yo‘q | 0.25–0.45 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/pickups/` |
| 3 | Energy Cell (`pickup_energy`) | Energiya batareyasi zaryadlash tovushi | WAV | Yo‘q | 0.3–0.55 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/pickups/` |
| 4 | Keycard (`pickup_keycard`) | Maxfiy kirish kartasi olingandagi yuqori ustuvor chime | WAV | Yo‘q | 0.4–0.7 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/pickups/` |

---

## 9. UI Ovoz Effektlari (`assets/audio/sfx/ui/`)

| № | Nomi / Registry ID | Vazifasi | Format | Loop | Davomiyligi | Litsenziya | Papka |
|---|---|---|---|---|---|---|---|
| 1 | UI Hover / Focus (`ui_focus`) | Tugmalar ustidan o‘tganda nozik raqamli tick | WAV | Yo‘q | 0.05–0.12 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/ui/` |
| 2 | UI Button Click (`ui_click`) | Tugma bosilganda aniq kiberpank click | WAV | Yo‘q | 0.08–0.18 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/ui/` |
| 3 | UI Confirm / Save (`ui_confirm`) | Sozlamalar saqlanganda ijobiy tasdiq tovushi | WAV | Yo‘q | 0.2–0.4 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/ui/` |
| 4 | UI Back / Cancel (`ui_back`) | Orqaga qaytish yoki bekor qilish yumshoq tovushi | WAV | Yo‘q | 0.1–0.25 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/ui/` |
| 5 | UI Pause Open (`ui_pause`) | Pauza menyusi ochilganda tizim to‘xtash signali | WAV | Yo‘q | 0.2–0.35 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/ui/` |
| 6 | UI Pause Resume (`ui_resume`) | O‘yinga qaytish signali | WAV | Yo‘q | 0.2–0.35 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/ui/` |
| 7 | UI Error / Locked (`ui_error`) | Qulflangan daraja yoki xato signali | WAV | Yo‘q | 0.15–0.35 s | CC0 / CC BY 4.0 / RF | `assets/audio/sfx/ui/` |

---

## 10. Keyingi Bosqichlar Uchun Kenney CC0 Asset Katalogi (Hali Integratsiya Qilinmagan)

Quyidagi nomzodlar `CYBER_RUNNER_Audio_Reference/` dagi to‘rtta **Kenney CC0** paketidan aniqlangan (integratsiya tegishli bosqichlarda bajariladi):

### 8.2.4 — Enemy and Boss SFX Nomzodlari
- **Robot footsteps:** `kenney_impact-sounds/footstep_concrete_004.ogg`, `impactPlate_heavy_000..004.ogg`, `kenney_rpg-audio/footstep00..09.ogg`
- **Robot movement / servo:** `kenney_rpg-audio/metalClick.ogg`, `doorClose_1..4.ogg`, `kenney_sci-fi-sounds/doorOpen_000..002.ogg`, `doorClose_000..002.ogg`
- **Drone movement:** `kenney_sci-fi-sounds/spaceEngineSmall_000..004.ogg`, `spaceEngineLow_000..004.ogg`
- **Enemy damage / armor hit:** `kenney_impact-sounds/impactPlate_light_000..004.ogg`, `impactPlate_medium_000..004.ogg`, `impactTin_medium_000..004.ogg`, `impactMetal_medium_000..004.ogg`
- **Robot explosion:** `kenney_sci-fi-sounds/explosionCrunch_000..004.ogg`, `lowFrequency_explosion_000..001.ogg`, `kenney_digital-audio/spaceTrash2..5.ogg`
- **Turret fire / plasma shot:** `kenney_sci-fi-sounds/laserSmall_000, 002..004.ogg`, `laserRetro_000..004.ogg`
- **Boss laser (charge & beam):** `kenney_digital-audio/zapThreeToneUp.ogg`, `phaserUp1..7.ogg` (charge); `kenney_sci-fi-sounds/laserLarge_000..004.ogg`, `kenney_digital-audio/laser1..9.ogg` (beam)
- **Boss slam:** `kenney_impact-sounds/impactMining_000..004.ogg`, `impactBell_heavy_000..003.ogg`, `kenney_sci-fi-sounds/impactMetal_001, 003.ogg`
- **Boss phase transition:** `kenney_sci-fi-sounds/forceField_002..004.ogg`, `kenney_digital-audio/powerUp1/8/10.ogg`, `zap1..2.ogg`
- **Boss death:** `kenney_sci-fi-sounds/lowFrequency_explosion_000..001.ogg`, `explosionCrunch_004.ogg`, `kenney_digital-audio/lowThreeTone.ogg`

### 8.2.5 — Environmental Ambience & Hazards Nomzodlari
- **Industrial machinery:** `kenney_sci-fi-sounds/spaceEngineLarge_000..004.ogg`, `spaceEngine_000..003.ogg`
- **Electrical sparks / traps:** `kenney_digital-audio/zap2.ogg`, `zapTwoTone.ogg`, `zapTwoTone2.ogg`, `kenney_impact-sounds/impactGlass_medium_000..004.ogg`
- **Reactor / core resonance:** `kenney_sci-fi-sounds/engineCircular_000..004.ogg`, `spaceEngineLow_000..004.ogg`
- **Laboratory equipment / terminals:** `kenney_sci-fi-sounds/computerNoise_000..003.ogg`
- **Environmental hazards (slime/acid, thruster, doors):** `kenney_sci-fi-sounds/slime_000..001.ogg`, `thrusterFire_000..004.ogg`, `doorOpen_000..002.ogg`, `doorClose_000..002.ogg`, `kenney_rpg-audio/doorOpen_1..2.ogg`

### 8.2.6 — UI and Menu Audio Nomzodlari
- **Button hover:** `kenney_rpg-audio/bookFlip1..3.ogg`, `kenney_digital-audio/pepSound1..5.ogg`
- **Button click:** `kenney_rpg-audio/metalClick.ogg`, `kenney_digital-audio/tone1.ogg`
- **Confirm / Checkpoint:** `kenney_digital-audio/powerUp2..12.ogg`, `twoTone1..2.ogg`, `highUp.ogg`
- **Cancel / Back / Error:** `kenney_digital-audio/highDown.ogg`, `lowDown.ogg`, `phaserDown1..3.ogg`
- **Menu navigation:** `kenney_rpg-audio/bookOpen.ogg`, `bookClose.ogg`, `handleCoins.ogg`, `handleCoins2.ogg`
- **Checkpoint / Victory / Game Over:** `kenney_digital-audio/powerUp1.ogg`, `threeTone1..2.ogg` (Checkpoint/Victory); `lowThreeTone.ogg`, `zapThreeToneDown.ogg`, `lowDown.ogg` (Game Over)
