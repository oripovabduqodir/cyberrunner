# MOBILE_LIFECYCLE_REPORT.md — 8.4.7-BOSQICH Mobil Lifecycle va Performance Profillar Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Target:** `Godot Engine v4.7.2.stable.mono`, `gl_compatibility` (`1280×720`, `canvas_items` / `expand`, `Nearest`, `60 Hz` Physics, `Sensor Landscape = 4`)  
**Bosqich:** `8.4.7 — Professional Mobile Lifecycle & Performance Profiles`  
**Holat:** **`132/132` lifecycle & profil assert (`verify_mobile_lifecycle_847.gd`), `22/22` regressiya skripti, `35/35` sahna, `24/24` mobil benchmark va `50/50` + `300/300` Safe Area UI matritsasi `PASS` (`0` orphan node, `0` ObjectDB leak) bilan YAKUNLANDI — `8.4.8` boshlanmagan; foydalanuvchi `F5` tasdig‘i kutilmoqda; real Android qurilma sinovlari `PENDING DEVICE TEST`.**

---

## 1. Executive Summary
- `8.4.1` auditida qayd etilgan **`[MEDIUM-841-3]`** (background / focus loss holatida avtomatik Pause, Audio suspend va lifecycle xavfsizligi) kod hamda desktop/headless simulyatsiya darajasida to‘liq hal qilindi (`Android real OS sinovi 9-bosqichgacha PENDING DEVICE TEST`).
- Yangi autoload qo‘shmasdan (`5` autoload saqlangan holda) [`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd) markaziy `AppLifecycleState` muvofiqlashtiruvchisi sifatida kengaytirildi; [`audio_manager.gd`](scripts/autoload/audio_manager.gd), [`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd), [`scene_transition.gd`](scripts/autoload/scene_transition.gd), [`combat_hud.gd`](scripts/ui/combat_hud.gd), [`pause_menu.gd`](scripts/ui/pause_menu.gd) va barcha menyular (`MainMenu`, `SettingsMenu`, `LevelSelect`, `CreditsMenu`) bilan bog‘landi.
- [`settings_manager.gd`](scripts/autoload/settings_manager.gd) va [`settings_menu.tscn`](scenes/ui/settings_menu.tscn)/[`.gd`](scripts/ui/settings_menu.gd) ga **`LOW` (`30 FPS`), `MEDIUM` (`60 FPS`), `HIGH` (`60 FPS`) va `CUSTOM`** profillari, eski `settings.cfg` migratsiyasi va atomik saqlash himoyasi qo‘shildi.

## 2. Lifecycle Baseline (O‘zgarishdan Oldingi Holat)
`probe_lifecycle_baseline_847.gd` orqali `8.4.6` bazasida o‘lchangan dastlabki faktlar (`Godot v4.7.2.stable.mono`):
- Godot `NOTIFICATION_*` konstantalari tasdiqlandi: `APPLICATION_PAUSED = 2015`, `APPLICATION_RESUMED = 2014`, `APPLICATION_FOCUS_OUT = 2017`, `APPLICATION_FOCUS_IN = 2016`, `WM_GO_BACK_REQUEST = 1007`, `WM_CLOSE_REQUEST = 1006`, `WM_WINDOW_FOCUS_OUT = 1005`, `WM_WINDOW_FOCUS_IN = 1004`, `PAUSED = 14`, `UNPAUSED = 15`.
- `quit_on_go_back = true` (default) -> Android Back tugmasi ilovani ogohlantirishsiz yopib yuborishi mumkin edi.
- `NOTIFICATION_APPLICATION_PAUSED`: `tree_paused = false`, `pause_menu_visible = false`, `music_playing_on_APP_PAUSED = true` (`stream_paused = false`) — daraja ham, audio ham to‘xtamas edi.
- `NOTIFICATION_APPLICATION_FOCUS_OUT`: `tree_paused = false`, active hitstop `Engine.time_scale = 0.08` da qotib qolar va `Camera2D` shake offset (`(-1.78, 0.71)`) nolga tushmas edi.
- `MainMenu` da `NOTIFICATION_WM_GO_BACK_REQUEST` `ExitOverlay` ni ochmas edi (`exit_overlay_visible = false`).
- `performance_profile` va yagona `AppLifecycleState` mavjud emas edi.

## 3. Application State Architecture ([`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd))
- Yagona `enum AppLifecycleState`: `FOREGROUND_ACTIVE (0)`, `FOREGROUND_PAUSED (1)`, `BACKGROUND_SUSPENDED (2)`, `TRANSITIONING (3)`, `SHUTTING_DOWN (4)`.
- Mustaqil bayroqlar: `_app_suspended`, `_app_has_focus`, `_user_paused`, `_lifecycle_paused`, `_is_transitioning`, `_is_shutting_down`.
- Out-of-order & duplicate himoyasi:
  - `FOCUS_IN` kelganda `_app_suspended == true` bo‘lsa, `AppLifecycleState` **`BACKGROUND_SUSPENDED`** da qoladi (`can_resume_gameplay() == false`) va audio/gameplay ochilmaydi.
  - Ketma-ket dublikat `APPLICATION_PAUSED` / `FOCUS_OUT` / `WM_GO_BACK_REQUEST` hodisalari idempotent tarzda filtrlanadi.

## 4. Automatic Pause ([`combat_hud.gd`](scripts/ui/combat_hud.gd), [`pause_menu.gd`](scripts/ui/pause_menu.gd))
- Faol gameplay sahnalarida `APPLICATION_PAUSED`, `APPLICATION_FOCUS_OUT` yoki `WM_WINDOW_FOCUS_OUT` da `CombatHUD.request_lifecycle_pause()` mavjud `PauseMenu` ni ochib `get_tree().paused = true` qo‘yadi (`Player`, `EnemyBase`, `OmegaXBoss`, `Projectile`, `MovingPlatform`, `LaserTrap`/`ElectricTrap`, timer/regen/cooldown va tweenlar to‘xtaydi).
- Foydalanuvchi oldindan `PauseMenu` ochgan bo‘lsa, lifecycle hodisalari uni yopib yubormaydi; `GameOver` / `LevelComplete` / `GameCompleted` yoki menyu sahnalarida dublikat `PauseMenu` yaratilmaydi.

## 5. Foreground & Manual Resume
- `APPLICATION_RESUMED` yoki `FOCUS_IN` dan keyin gameplay **avtomatik boshlanmaydi**: `PauseMenu` ochiq qoladi va foydalanuvchi **`Resume`** bosgandan keyingina davom etadi (`PauseMenu.close_pause()` esa `can_resume_gameplay() == false` paytida bloklanadi).

## 6. Touch Cancellation ([`virtual_joystick.gd`](scripts/ui/mobile/virtual_joystick.gd), [`mobile_action_button.gd`](scripts/ui/mobile/mobile_action_button.gd), [`mobile_controls.gd`](scripts/ui/mobile/mobile_controls.gd), [`player.gd`](scripts/player/player.gd))
- Pause, background, focus loss, resize va sahna almashishida `release_all_actions()` va `release_all_touch_controls()` barcha joystick/button indekslari, `Drag-to-Aim` vektori, fizik/sintetik actionlar (`move_left`, `move_right`, `jump`, `dash`, `fire`, `melee_attack`, `reload`, `pause`) hamda `Player` `jump_buffer_timer`, `coyote_timer`, `_dash_buffered_jump` buferlarini tozalaydi.
- Eski barmoq `release` hodisasi (`_touch_index == -1`) yangi bosishga ta’sir qilmaydi; davom etish uchun yangi haqiqiy press talab etiladi.

## 7. Audio Suspend / Resume ([`audio_manager.gd`](scripts/autoload/audio_manager.gd))
- **Oddiy Pause (`on_pause_opened`)**: `-6 dB` (`PAUSE_MUSIC_DUCK_DB`) music ducking saqlanadi, gameplay `SFX`/`2D`/`Loop2D`/`Ambience` oqimlari `stream_paused = true` bilan pauzalanadi.
- **Background Suspend (`suspend_for_background`)**: `shutdown_for_exit()` ishlatilmaydi; musiqa pozitsiyasi (`_saved_music_pos`) saqlanib barcha oqimlar pauzalanadi, transient SFX tozalanadi va `Master` bus vaqtincha mute qilinadi (`SettingsManager.mute_all` buzilmaydi).
- **Foreground Resume (`resume_from_background`)**: `Master` mute tiklanadi, bitta faol musiqa oqimi davom etadi (Pause holatida `-6 dB` duck bilan), tugagan `boss_laser_loop` kabi looplar qayta yoqilmaydi.

## 8. Hitstop Recovery ([`game_feel_manager.gd`](scripts/vfx/game_feel_manager.gd))
- `NOTIFICATION_PAUSED`, `APPLICATION_PAUSED`, `APPLICATION_FOCUS_OUT`, `WM_WINDOW_FOCUS_OUT`, `WM_CLOSE_REQUEST` va `PauseMenu.open_pause()` da `on_lifecycle_interrupted()` darhol `Engine.time_scale = 1.0` va `Camera2D.offset = Vector2.ZERO` ni tiklaydi hamda `tree.paused` vaqtida `GameFeelManager` `_process`/`_physics_process` ini o‘chiradi (`is_inside_tree()` tekshiruvi bilan exit da 0 engine xato).

## 9. Boss Encounter Lifecycle ([`omega_x.gd`](scripts/enemies/boss/omega_x.gd), [`final_battle.gd`](scripts/levels/final_battle.gd))
- Phase 01/02/03, `Laser` warning/active, `Ground Slam`, `Phase Transition`, `Drone Summon`, `Death` va `Game Completed` davomida background/pause/resume da Boss zarar bermaydi, timerlar sakrab ketmaydi, `5000` ball faqat bir marta beriladi va `GameCompletedOverlay` ustiga `PauseMenu` chiqmaydi.

## 10. Scene Transition Safety ([`scene_transition.gd`](scripts/autoload/scene_transition.gd))
- `change_scene_to_file()` `TWEEN_PAUSE_PROCESS` fade tweenlari bilan ishlaydi; `fade_in()` aktiv o‘tishni (`_is_transitioning`) bekor qilmaydi; background vaqtida yuklangan gameplay sahna `sync_scene_lifecycle()` orqali avtomatik pauzalanadi; `fade_rect` hech qachon ekranda qolib ketmaydi. `8.4.4` sinxron yuklash (`0` leak) saqlangan.

## 11. Android Back Policy
- `MobileInputManager._ready()` `get_tree().set_quit_on_go_back(false)` ni yoqadi; bir kadrda dublikat Back hodisalari `consume_android_back_event()` bilan bloklanadi:
  - Faol gameplay -> `PauseMenu` ochiladi; `PauseMenu` -> yopiladi (agar ichki `Settings` ochiq bo‘lsa avval `Settings` yopiladi);
  - `Settings` / `Credits` / `LevelSelect` -> oldingi/`MainMenu`;
  - `MainMenu` -> `ExitOverlay` ochiladi (ikkinchi Back bekor qiladi);
  - `GameOver` / `LevelComplete` / `GameCompleted` -> ustidan `PauseMenu` ochilmaydi va ilova yopilmaydi.
  - *Real Android Back tugmasi/gesture sinovi: `PENDING DEVICE TEST`.*

## 12. Save & Progress Protection ([`settings_manager.gd`](scripts/autoload/settings_manager.gd), [`level_progress_manager.gd`](scripts/autoload/level_progress_manager.gd))
- `user://settings.cfg` va `user://progress.cfg` atomik `.tmp` -> `rename_absolute()` (xato tekshiruvi va fallback bilan) orqali yoziladi (`unlocked_level`, `game_completed`, **`best_score`** saqlanadi). *Eslatma:* Joriy daraja ichidagi pozitsiya/Boss HP ni process death dan keyin tiklaydigan mid-level save tizimi mavjud emas va yaratilmadi.

## 13. Performance Profiles (`60 Hz` Physics Saqlangan)

| Profil | ID | FPS Limit | VFX Sifat | Neon City Rain | Main Menu Rain | Dash Ghost | Physics Tick |
|---|---|---|---|---|---|---|---|
| **`LOW — Battery Saver`** | `0` | `30` | `LOW (0)` | `0` | `0` | `0` | `60 Hz` |
| **`MEDIUM — Balanced`** | `1` | `60` | `MEDIUM (1)` | `75` | `65` | `3` | `60 Hz` |
| **`HIGH — High Quality`** | `2` | `60` | `HIGH (2)` | `160` | `140` | `5` | `60 Hz` |
| **`CUSTOM`** | `3` | `30`/`60`/`0` | `LOW`/`MED`/`HIGH` | VFX darajasiga mos | VFX darajasiga mos | VFX darajasiga mos | `60 Hz` |

- Profil almashtirish `Audio` (`Master/Music/SFX/UI/Ambience/Mute All`), `Auto Aim`, `Touch Scale`, `Touch Opacity`, `Camera Shake`, `Reduced Flash` va `Fullscreen` ga tegmaydi. `get_recommended_performance_profile()` faqat ixtiyoriy maslahat beradi (`auto_applied = false`).

## 14. Settings Migration & UI Integration
- [`settings_menu.tscn`](scenes/ui/settings_menu.tscn)/[`.gd`](scripts/ui/settings_menu.gd) da `Performance Profile` `OptionButton` qo‘shildi (`_is_syncing_ui` signal recursion himoyasi bilan). Qo‘lda FPS yoki VFX o‘zgarsa profil `CUSTOM` ga o‘tadi; `Back` saqlanmagan previewni bekor qiladi; eski `settings.cfg` va `progress.cfg` fayllari to‘liq migratsiya qilinadi (`verify_mobile_lifecycle_847.gd` `G13–G14 PASS`).

## 15. Background Performance (`BG_LOOP_AUDIT`)
- `NeonCity` da background (`NOTIFICATION_APPLICATION_PAUSED`) simulyatsiyasida:
  - **Before:** `proc=3..4`, `phys=15`, `timers=3`, `max_fps=60`, `music=true`.
  - **During `BACKGROUND_SUSPENDED`:** `proc=0`, `phys=0`, `timers=0`, `max_fps=10` (vaqtinchalik, `settings.cfg` ga yozilmaydi), `music_paused=true`, `master_muted=true`.
  - **On Foreground (`NOTIFICATION_APPLICATION_RESUMED`):** `proc=0, phys=0` (`tree.paused=true` saqlanadi), `max_fps=60`, `music=true (-6 dB)`.
  - **Manual Resume dan so‘ng:** `proc=3..4`, `phys=15`.

## 16. Thermal & Battery Readiness (9-Bosqich Uchun Sinov Protokoli — `PENDING DEVICE TEST`)
Desktop FPS limiti Android issiqlik/batareya ko‘rsatkichi sifatida talqin qilinmaydi; haqiqiy qurilmada quyidagi protokol `PENDING DEVICE TEST`:
- `5 daqiqa` warm-up + `15–30 daqiqa` gameplay (`LOW 30 FPS`, `MEDIUM 60 FPS`, `HIGH 60 FPS`) bir xil ekran yorqinligida.
- Kuzatiladi: Average FPS, P95/P99 Frame Time, thermal throttling, batareya sarfi (`%/soat`), touch latency va Android process RSS/PSS.

## 17. Safe Area On Resume (`G15`)
- Background davomida telefon orientatsiyasi o‘zgarganda (`Left Notch -> Right Notch`), `APPLICATION_RESUMED` `refresh_safe_area(true)` ni chaqiradi va `MobileControls.set_controls_visible(true)` `SafeMargin` ni qayta sortlaydi (`oob=0, ov=0`).

## 18. Benchmark Results (`probe_lifecycle_profiles_847.gd`)
*(Windows `i7-11600H`, `RTX 3050`, `gl_compatibility`, `1280×720`, `60 Hz` Physics; haqiqiy Android sustained FPS `PENDING DEVICE TEST`)*:
- **Rendered OpenGL Draw Calls & Emitted Particles:**
  - `MainMenu`: `LOW (30 FPS)` `dc=31, p_emit=0` | `MEDIUM (60)` `dc=33–35, p_emit=65` | `HIGH (60)` `dc=33–34, p_emit=140`
  - `NeonCity`: `LOW` `dc=32, p_emit=0` | `MEDIUM` `dc=34, p_emit=75` | `HIGH` `dc=34, p_emit=160`
  - `SecretLab`: `LOW/MEDIUM/HIGH` `dc=29, p_emit=0` (off-screen `SecurityGate` culling saqlangan)
  - `FinalBattle` (spawn): `LOW/MEDIUM/HIGH` `dc=27, p_emit=0` (`DORMANT` Boss gating saqlangan)
  - `OmegaX_Phase03`: `LOW` `dc=34, p_emit=0` | `MEDIUM` `dc=35, p_emit=27` | `HIGH` `dc=35, p_emit=48`
- **Process Xotira:** `WIN_HEADLESS_PROC_847`: `peak_ws_mb = 187.21 MB`, `peak_pm_mb = 133.93 MB`; `WIN_ENGINE_PROC_847` (Rendered OpenGL): `peak_ws_mb = 303.93 MB`, `peak_pm_mb = 352.09 MB`; `FINAL_ORPHANS = 0`.
- **`24`-kombinatsiyali benchmark (`probe_mobile_performance_841.gd`):** `MOBILE24_847_EXIT = 0`, `MOBILE_25_AUDIT combos=25 overlaps=0 oob=0`, `LIFECYCLE_AUDIT base_nodes=102 -> peak=443 -> end=102, 80.84 -> 93.34 -> 80.97 MB, orphans=0`.
- **`50/300` Safe Area UI matritsasi (`SettingsMenu` yangi `ProfileOption` bilan):** `MATRIX_50: 50/50 ov=0 oob=0`; `MATRIX_300: 300/300 ov=0 vp_oob=0 safe_oob=0`; barcha `4` menyu `vp_oob=0 safe_oob=0`.

## 19. Stress Testing (`G17`)
- `20×` `Application Pause/Resume`, `20×` `Focus Lost/Gained`, dublikat notificationlar, `Pause` while holding `FIRE`/`Joystick`/`Reload`/`Boss Laser`, `10×` Boss Retry, `5×` Restart Level, `20×` Scene Transition va paused holatda takroriy shutdown: **`0` stuck input, `0` dublikat PauseMenu/music, `0` freed instance error, `0` orphan node, `0` leak.** *(Simulyatsiya qilingan notificationlar haqiqiy Android OS o‘rnini bosmaydi).*

## 20. Regression Results (`22/22` Skript & `35/35` Sahna)
Oxirgi kod o‘zgarishidan keyin ketma-ket ishga tushirildi:
- **`SCRIPTS_22_SUMMARY total=22 pass=22 fail=0`** (`verify_mobile_lifecycle_847.gd` **`132/132`**, `verify_mobile_ui_846.gd` **`44/44`**, `verify_vfx_optimization_845.gd` **`53/53`**, `verify_audio_memory_optimization_844.gd` **`155/155`**, `verify_cpu_optimization_843.gd` **`74/74`**, `verify_graphics_optimization_842.gd` **`75/75`**, `verify_mobile_audit_841.gd` **`53/53`**, `verify_final_gameplay_838.gd` **`241/241`**, `837`, `836`, `835`, `834`, `833`, `832`, `831`, `audio_arch`, `822`, `823`, `824`, `omega_combat`, `omega_x`, `probe_wm_close.gd` — barchasi `EXIT=0`).
- **`SCENES_35_SUMMARY total=35 pass=35 fail=0`**.
- **Export Tavsiyasi:** Hozir barcha test/diagnostika skriptlari (`verify_*.gd`, `probe_*.gd`) loyiha katalogidan tashqarida (`scratch/` da) saqlangan; agar keyingi bosqichlarda `scripts/debug/` ichiga joylansa, Release eksport filtridan chiqarib tashlanishi (`exclude_filter`) shart.

## 21. Real Android Testing Requirements (`PENDING DEVICE TEST`)
- Real Android `NOTIFICATION_APPLICATION_PAUSED` / `RESUMED` / `FOCUS_OUT` / kiruvchi qo‘ng‘iroq / ekran qulfi;
- Haqiqiy Android Back tugmasi va gesture navigation;
- Real `LOW 30 FPS`, `MEDIUM 60 FPS`, `HIGH 60 FPS` issiqlik, batareya, sustained FPS va audio focus sinovi.
