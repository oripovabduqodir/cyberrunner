# MOBILE_OPTIMIZATION_READINESS.md — 8.4 Mobile Optimization Tayyorgarlik Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Target:** `Godot Engine v4.7.2.stable.mono` (`gl_compatibility` desktop + mobile), `1280×720` (`canvas_items`, `expand`)  
**Holat:** **`8.5.5 POST-CLEANUP REGRESSION TESTING YAKUNLANDI (`export_filter=0` + `*.translation, EXPORT_*` + `licenses/*.txt` + `final_855.pck` `10,165,276 B`, `644` yozuv, `md=0`, `trans=0`, standalone `.pck` runtime `33/33` `EXIT=0`, `28/28` skript PASS, `6` OpenGL render `969.7–1484.9 FPS`) — ANDROID EXPORT: `CONDITIONALLY READY` — PRIVATE REPO: `READY` — PUBLIC GITHUB SOURCE: `NOT READY` (`CraftPix Free`)`** *(8.4.2–8.4.8 mobil optimizatsiya + 8.5.1–8.5.5 tozalash, litsenziya, filtr va yakuniy regressiya bosqichlaridan so‘ng [POST_CLEANUP_REGRESSION_REPORT.md](POST_CLEANUP_REGRESSION_REPORT.md), [FINAL_PROJECT_CLEANUP_REPORT.md](FINAL_PROJECT_CLEANUP_REPORT.md), [FINAL_EXPORT_RESOURCE_VALIDATION.md](FINAL_EXPORT_RESOURCE_VALIDATION.md), [ANDROID_TOOLCHAIN_PREPARATION.md](ANDROID_TOOLCHAIN_PREPARATION.md) yaratildi; real Android qurilma sinovi `PENDING DEVICE TEST`).*

---

## 1. Mobil Tayyorgarlikning 17 Yo‘nalishi Bo‘yicha Baholash

1. **Renderer va Shaderlar:**
   - `project.godot`: `renderer/rendering_method="gl_compatibility"` va `renderer/rendering_method.mobile="gl_compatibility"` yoqilgan — bu OpenGL ES 3.0 darajasidagi mobil GPU lar uchun mos tanlov.
   - Sahnada jami **`1` ta custom shader** ([`omega_x_cyber.gdshader`](shaders/omega_x_cyber.gdshader)) mavjud (faqat Boss sprite materialida qo‘llanadi). Overdraw va fragment xarajatlari minimal.
2. **Tekstura, Sprite va Xotira Hajmi (`8.5.1` dan keyin):**
   - `assets/` ichida jami **`148` ta faol PNG** (`392,299` bayt diskda, `15.26 MiB` decoded `RGBA8`, `140` ta alpha kanalli; `30` ta unused PNG `8.5.1` da arxivlandi); barchasi [`default_texture_filter=0`](project.godot) (`Nearest`) piksel-art uslubida.
   - Barcha `148` ta `.png.import` faylida `compress/mode=0` (lossless VRAM/uncompressed) va `mipmaps/generate=false` turibdi (`230` ta `.import` sidecar jami).
   - Eng katta rasm: `res://assets/backgrounds/skyline_far.png` (`1440×720`); `>= 1024 px` kenglikdagi fon rasmlar saqlangan, `>= 2048 px` rasm **0 ta**. Disk va VRAM yuklamasi past, lekin parallax fullscreen fonlar fill-rate ga ta’siri real Android GPU da profillanishi kerak.
3. **Audio Resurslar va Polifoniya (`8.5.3` dan keyin):**
   - **`78` ta SFX WAV** (`2,434,292` bayt diskda; `692,024` bayt = `0.66 MB` QOA/PCM byudjet, `44.1 kHz` mono, **100% Kenney CC0**) va **`3` ta Soundtrack OGG** (`8,304,332` bayt, `544.0 s`, `DavidKBD CC BY 4.0`, barcha `.ogg.import` `loop=true`, streaming).
   - [`audio_manager.gd`](scripts/autoload/audio_manager.gd) va [`audio_registry.gd`](scripts/audio/audio_registry.gd) `8.4.4` da spatial Player/Camera2D cache (`1000 → 0/1` group lookup), `O(1)` loop tracking (`_loop_owner_slot`), candidate-path caching (`99.38%` hit) hamda sahnalararo Common Player/Weapon retention siyosati bilan optimallashtirildi. Haqiqiy Android mixer latency va ovoz byudjeti qurilmada profillanishi kerak.
4. **Zarracha Tizimlari va VFX Yuklamasi (`8.4.5` optimallashtirildi):**
   - Loyiha GPU particles o‘rniga **`CPUParticles2D`** ishlatadi — past/o‘rta Android OpenGL ES drayverlarida barqaror.
   - [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) da pool qat’iy cheklangan (`MAX_BURST_POOL = 12`, `MAX_DASH_GHOSTS = 12`), bo‘sh holatda `set_process(false)`/`set_physics_process(false)` va kamera tashqarisidagi optional burstlarni frustum culling qiladi; [`settings_manager.gd`](scripts/autoload/settings_manager.gd) dagi `VisualQuality` (`LOW / MEDIUM / HIGH`) `RainParticles`, `FogBand`, `SecurityGate` (`ScreenNotifier`) va `OMEGA-X` `DORMANT` zarrachalarini boshqaradi ([VFX_OPTIMIZATION_REPORT.md](VFX_OPTIMIZATION_REPORT.md)).
5. **Fizika va Collision Yuklamasi:**
   - `project.godot` da **`6` ta 2D physics layer** (`world`, `player`, `enemies`, `player_projectiles`, `enemy_projectiles`, `pickups`) ajratilgan.
   - `60 Hz` `physics_ticks_per_second` saqlangan; `8.4.3` dan boshlab `Projectile`/`CyberBlade` swept/melee raycastlari `_ray_query` obyektlarini qayta ishlatadi, `EnemyBase` esa gisterezisli `AITier` (`ACTIVE`/`WARM`/`DISTANT`) va on-demand `force_raycast_update()` bilan ishlaydi (`Boss` va chaqirilgan dronlar istisnosiz `ACTIVE`). `LaserTrap`/`ElectricTrap` ham faqat o‘yinchi kirsagina `_physics_process` yuritadi.
6. **Sahna Yuklash Vaqti va Node Soni:**
   - `probe_baseline_838.gd` o‘lchovi: `MainMenu` (`102` node, `63.99 ms` cold / `16.73 ms` warm), `NeonCity` (`410` node, `412.56 ms` cold / `54.62 ms` warm), `SecretLaboratory` (`432` node, `186.31 ms` cold / `56.44 ms` warm), `FinalBattle` (`299` node, `138.53 ms` cold / `71.49 ms` warm).
   - `NeonCity` cold load (`412.56 ms`) mobil CPU da 0.5–1.5s pauza berishi mumkin — 8.4 da preload/warmup ko‘rib chiqilishi mumkin.
7. **Statik Xotira Sarfi:**
   - Headless `Performance.MEMORY_STATIC`: `64.16 MB` (`MainMenu`) -> `81.50 MB` (`NeonCity`) -> `88.22 MB` (`SecretLaboratory`) -> `92.25 MB` (`FinalBattle`). Android da jami RSS + VRAM real profil bilan o‘lchanadi.
8. **Viewport Stretch va Aspect Ratio (`8.4.6` tasdiqlandi):**
   - `1280×720`, `stretch/mode="canvas_items"`, `stretch/aspect="expand"`, `window/handheld/orientation=4` (`Sensor Landscape`) keng (`20:9`–`21:9`) va `4:3` ekranlarda qora chetlarsiz kengayadi. `verify_mobile_ui_846.gd` da `10` ta viewport (`960×540`..`2560×1080`, `1920×1440`) × `5` Touch Scale (`50/50`) hamda `6` ta Safe Area ssenariyi bilan **`300/300` (`overlaps=0, safe_oob=0`)** tasdiqlandi ([MOBILE_UI_ADAPTATION_REPORT.md](MOBILE_UI_ADAPTATION_REPORT.md)).
9. **Sensorli Boshqaruv, Safe Area va Deadzone:**
   - [`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd) fizik ekrandan virtual UI koordinatalariga `Safe Area` konvertatsiyasini keshlaydi (`get_safe_margins`), [`mobile_controls.gd`](scripts/ui/mobile/mobile_controls.gd) da esa tor notchlar uchun requested scale ni buzmaydigan `effective_touch_scale` fallback ishlaydi; [`mobile_action_button.gd`](scripts/ui/mobile/mobile_action_button.gd) va [`virtual_joystick.gd`](scripts/ui/mobile/virtual_joystick.gd) multi-touch ownership, `touch.canceled`, `DEVICE_ID_EMULATION` filtri va resize tozalashiga ega. *Cheklov: haqiqiy Android notch/punch-hole qurilmalarda sinov `PENDING DEVICE TEST`.*
10. **Issiqlik (Thermal) va Batareya Xavflari (`8.4.7` profillari qo‘shildi):**
    - [`settings_manager.gd`](scripts/autoload/settings_manager.gd) va [`settings_menu.gd`](scripts/ui/settings_menu.gd) da **`LOW` (`30 FPS` + `LOW` VFX: Rain `0`, Ghost `0`), `MEDIUM` (`60 FPS` + `MEDIUM`), `HIGH` (`60 FPS` + `HIGH`) va `CUSTOM`** profillari joriy etildi (`60 Hz` Physics saqlangan). `get_recommended_performance_profile()` faqat ixtiyoriy maslahat beradi (`auto_applied=false`). Real Android issiqlik, batareya sarfi va P95/P99 sustained FPS: **`PENDING DEVICE TEST`**.
11. **Pause, Backgrounding va App Lifecycle (`8.4.7` hal qilindi):**
    - [`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd) dagi `AppLifecycleState` (`FOREGROUND_ACTIVE`, `FOREGROUND_PAUSED`, `BACKGROUND_SUSPENDED`, `TRANSITIONING`, `SHUTTING_DOWN`) `APPLICATION_PAUSED`/`FOCUS_OUT` da touch/harakatlarni bekor qiladi, [`combat_hud.gd`](scripts/ui/combat_hud.gd)/[`pause_menu.gd`](scripts/ui/pause_menu.gd) orqali avto-pauza + Manual Resume ni boshqaradi, [`audio_manager.gd`](scripts/autoload/audio_manager.gd) background suspend (`Master` mute + `stream_paused`, `-6 dB` oddiy Pause dan alohida) va [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd) hitstop/camera-shake tiklanishini ta’minlaydi. `set_quit_on_go_back(false)` Android Back ni xavfsiz boshqaradi (`real Android sinovi PENDING DEVICE TEST`).
12. **Saqlash (`user://`) Barqarorligi (`8.4.7` atomik saqlash):**
    - [`settings_manager.gd`](scripts/autoload/settings_manager.gd) va [`level_progress_manager.gd`](scripts/autoload/level_progress_manager.gd) `8.3.8` da tur-xavfsiz (`_safe_*`) qilingan; `8.4.7` da atomik `.tmp` + `rename_absolute` yozuvi, `[performance] profile` saqlanishi/migratsiyasi va `best_score` saqlanishi qo‘shildi (*mid-level checkpoint/pozitsiya saqlash tizimi mavjud emas*).
13. **.NET Mono vs Pure GDScript Eslatmasi:**
    - Hozirgi loyiha Godot `4.7.2-mono` bilan ochilgan (`project/assembly_name="cyberrunner"`), lekin 46 ta skriptning barchasi GDScript. Android eksportdan (`9-bosqich`) oldin oddiy Godot Standard yoki Mono APK talabi aniq belgilanishi kerak.
14. **Eksport Holati:**
    - Loyiha ichida `export_presets.cfg` hali **yo‘q** (`EXPORT_PRESETS=False`). APK/AAB sozlash qat’iyan **9-bosqich** doirasiga kiradi.
15. **Litsenziya / Huquqiy Tayyorgarlik (`8.5.3`):**
    - Stage `8.5.3` da `7` ta `Snake / F8 Studios` WAV **100% CC0 Kenney** bilan almashtirildi (`78/78` WAV CC0 — audio qayta tarqatish muammosi hal qilindi). Android binary (`APK/AAB`) va Private GitHub repo litsenziyaviy toza (**`CONDITIONALLY READY`** / **`READY`**); biroq **CraftPix Free License** xom PNG larni public source repoda tarqatishga ruxsat bermagani uchun Public GitHub source repo **`NOT READY`** ([THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md), [ASSET_LICENSE_MANIFEST.md](ASSET_LICENSE_MANIFEST.md)).
16. **Asosiy Bottlenecklar va 8.4 Rejasi:**
    - *(1) Parallax Fullscreen Overdraw:* `5` ta parallax qatlam + `FogBand1/2` bir vaqtda to‘liq ekran fill-rate yeydi -> 8.4 da mobil LOW/MED rejimda ortiqcha parallax/fog qatlamlarini soddalashtirish imkoniyati.
    - *(2) `NeonCity` Cold Load (`412.56 ms`):* `PropsContainer` sprite’lari va OGG yuklashni tahlil qilish, keraksiz cold stall larni kamaytirish.
    - *(3) Audio & CPU Particles Polifoniyasi:* Past darajali Android da ko‘p portlash/lazer bir vaqtda chiqganda `AudioManager` va `CPUParticles2D` byudjetini profiling qilish.
    - *(4) Android Background/Focus Lifecycle:* Kiruvchi qo‘ng‘iroq yoki `Home` tugmasida avtomatik Pause + touch release + audio focus tekshiruvi.
    - *(5) Tekstura Kompressiyasi:* Barcha 177 PNG `compress/mode=0` — Android OpenGL ES 3.0 da VRAM va yuklash tezligi bilan lossless sifat balansini solishtirish (piksel-art buzilmasligi shart!).
17. **Real Android Qurilmada Majburiy Sinov Ro‘yxati (8.4 & 9):**
    - Past darajali (2–3 GB RAM, eski Adreno/Mali GPU) va zamonaviy (20:9 notch/punch-hole, 90/120Hz) Android telefonlarda sinash.
    - Notch/safe-area ichida `TopLeftPanel`, `TopRightPanel`, `PauseButton`, `VirtualJoystick` va `RightArea` barmoq qulayligini tekshirish.
    - `Low` vs `High` VFX va `30` vs `60` FPS rejimlarda `15` daqiqalik uzluksiz o‘yin (Level 1 -> Final Battle `OMEGA-X` gacha) FPS barqarorligi, issiqlik, batareya sarfi va ovoz/fokusing (`Home` / qo‘ng‘iroq) tiklanishini tasdiqlash.
