# TECHNICAL_DOCUMENTATION.md — CYBER RUNNER Texnik Hujjat

**Kanonik Root:** `D:\Tizim\Cyber Runner\cyberrunner`  
**Godot Versiyasi:** `4.7.2.stable.official` (Standard, GDScript-only)  
**Target:** Android `ARM64-v8a` (`minSdk=24`, `targetSdk=36`, OpenGL ES `3.0`) va Windows Desktop

---

## 1. Dvigatel va Loyiha Strukturasi

- **Rendering:** `gl_compatibility`, viewport `1280×720`, `stretch/mode="canvas_items"`, `stretch/aspect="expand"`, `default_texture_filter=0` (`Nearest`), `textures/vram_compression/import_etc2_astc=true`, `window/handheld/orientation=4` (`Sensor Landscape`).
- **Fizika:** `physics_ticks_per_second = 60` (barcha FPS profillarida o‘zgarmas deterministik fizika).
- **Fayl tarkibi:** `46` `.gd`, `35` `.tscn`, `7` `.tres`, `1` `.gdshader`, `148` gameplay PNG + `5` branding PNG (+ `1` `app_icon_master.svg` excluded), `78` WAV (`CC0`), `3` OGG (`CC BY 4.0`), `3` `licenses/*.txt`, `5` Autoload.

---

## 2. Autoloadlar (`project.godot`)

1. **`SettingsManager`** ([settings_manager.gd](scripts/autoload/settings_manager.gd)): audio bus dB konversiya, `PerformanceProfile` (`LOW/MEDIUM/HIGH/CUSTOM`), `touch_opacity`, `touch_scale` (default `1.15`), `auto_aim`, `camera_shake_enabled`, `reduced_flash`, atomik `.tmp` -> rename `user://settings.cfg` saqlash va eski versiyalardan migratsiya.
2. **`AudioManager`** ([audio_manager.gd](scripts/autoload/audio_manager.gd)): `AudioRegistry` ID lar (`60` aktiv bog‘lama, `78` WAV / `3` OGG), ovoz puli, pauza `-6 dB` attenuation, background to‘liq suspend va `shutdown_for_exit()`.
3. **`SceneTransition`** (`scenes/ui/scene_transition.tscn`): ekranlararo fade o‘tish va `GameFeelManager` integratsiyasi.
4. **`LevelProgressManager`** ([level_progress_manager.gd](scripts/autoload/level_progress_manager.gd)): `unlocked_level` (`1..3`), `game_completed`, `best_score` atomik `user://progress.cfg`.
5. **`MobileInputManager`** ([mobile_input_manager.gd](scripts/autoload/mobile_input_manager.gd)): `AppLifecycleState` state machine (`FOREGROUND_ACTIVE`, `FOREGROUND_PAUSED`, `BACKGROUND_SUSPENDED`, `TRANSITIONING`, `SHUTTING_DOWN`), `set_quit_on_go_back(false)`, Android `SafeArea` hisoblash, multi-touch barmoq ID boshqaruvi (`reset_touch_state`).

---

## 3. O‘yinchi, Qurol, AI va Boss Mexanikalari

- **Player (`scripts/player/player.gd`):** State machine, `coyote_time=0.12`, `jump_buffer=0.18`, `dash_iframes=0.16`, `knockback_lock=0.12`. `HealthComponent` (`100 HP`) va `EnergyComponent` (`100 EN`) signal-driven `CombatHUD` bilan bog‘langan.
- **Combat (`scripts/weapons/`):** `PlasmaPistol` (`18` dmg, `0.25 s`, `12/48` ammo, `1.2 s` reload) `Projectile` obyekt poolini (`preload`) qayta ishlatadi va swept raycast anti-tunneling bajaradi. `CyberBlade` (`45` dmg, `0.45 s`) `PhysicsRayQueryParameters2D` bilan devor LOS tekshiradi.
- **Enemy AI (`scripts/enemies/`):** `EnemyBase` — yo‘nalishli ko‘rish (`FOV`), yaqin masofa orqa sezish, `PATROL -> CHASE -> ATTACK -> SEARCH -> RETURN` holatlari, off-screen `±280 px` pauza va Checkpoint retry tiklanishi.
- **OMEGA-X (`scripts/enemies/boss/omega_x.gd` & `shaders/omega_x_cyber.gdshader`):** `1000 HP`, `3` faza (`>66%`, `33–66%`, `<=33%`), branchsiz fragment shader palitra almashinuvi, Frame-0 o‘lim tozalash (`boss_death_started` dronlar va snaryadlarni darhol tozalaydi) va Boss Retry anti-farming (`apply_boss_retry_ammo()`).

---

## 4. Mobil UX va Safe Area Tizimi

- **`VirtualJoystick` (`scripts/ui/mobile/virtual_joystick.gd`):** `188×188 px`, `max_radius = 74.0`, `deadzone = 0.15`, `hit_margin = 20.0` (`_is_point_in_hit_area()` kengaytirilgan hit-rect).
- **`MobileActionButton` (`scripts/ui/mobile/mobile_action_button.gd`):** `hit_margin = 8.0–10.0`, `drag_aim_max_radius = 60.0` (`OTISH` da `360°` vektor uzatish), dinamik shrift o‘lchami.
- **`MobileControls` (`scripts/ui/mobile/mobile_controls.gd`):** `DisplayServer.get_display_safe_area()` dan foydalanib `LeftArea` (`228×214`), `RightArea` (`348×276`) va `PauseButton` (`76×72`) ni ekran o‘lchami va notch/punch-hole cheklovlariga dinamik sig‘diradi (`300/300` matritsada `0` overlap / `0` OOB).

---

## 5. Android Eksport, Xavfsizlik va Build Reproducibility

- **`export_presets.cfg` (UTF-8 without BOM):**
  - `[preset.0]`: `Android Debug ARM64` (`version/code=2`, `version/name="1.0.1"`, `debug.keystore`).
  - `[preset.1]`: `Android Release ARM64` (`version/code=3`, `version/name="1.0.1"`, `keystore/release=".../cyber_runner_release.jks"`, `keystore/release_user="cyber_runner_release"`, `keystore/release_password=""`).
- **Filtratsiya:** `export_filter=0`, `include_filter="licenses/*.txt"`, `exclude_filter` barcha `.md`, `.csv`, `.ps1`, `.py`, `.translation`, `scripts/debug/*`, `screenshots/*`, `app_icon_master.svg`, `*.keystore`, `*.jks`, `*.dpapi`, `export_credentials.cfg` ni chiqarib tashlaydi.
- **Credential Xavfsizligi:** Release paroli hech qachon `export_presets.cfg` ga yozilmaydi; `--export-release` vaqtida `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` xotira muhit o‘zgaruvchisi orqali uzatiladi.
- **Alignment:** `zipalign -c -P 16 -v 4` va `lib/arm64-v8a/*.so` (`0x4000` `PT_LOAD`) Android 15/16 `16 KB` sahifa talabiga mos.
