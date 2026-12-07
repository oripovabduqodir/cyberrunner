# MOBILE_UI_ADAPTATION_REPORT.md — 8.4.6-BOSQICH Mobil UI, Sensorli Boshqaruv va Ekran Moslashuvi Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Engine / Target:** `Godot Engine v4.7.2.stable.mono`, `gl_compatibility` (`1280×720`, `canvas_items` / `expand`, `Nearest`, `window/handheld/orientation=4` Sensor Landscape)  
**Bosqich:** `8.4.6 — Professional Mobile UI, Touch & Screen Adaptation`  
**Holat:** **`44/44` UI/Touch/SafeArea assert (`verify_mobile_ui_846.gd`), `50/50` Viewport×Scale + `300/300` Safe Area simulyatsiyasi (`overlaps=0, vp_oob=0, safe_oob=0`), `21/21` skript, `35/35` sahna, `24/24` mobil benchmark va `15+15` OpenGL skrinshot pariteti bilan YAKUNLANDI — foydalanuvchi `F5` tasdig‘i kutilmoqda (`8.4.7` boshlanmagan; real Android qurilma sinovi `PENDING DEVICE TEST`).**

---

## 1. Executive Summary
- `8.4.1–8.4.5` bosqichlarida `MOBILE_25_AUDIT` (`5` viewport × `5` scale = `25`) faqat `no-inset` holatida asosiy elementlar to‘qnashmasligini tekshirgan edi. `8.4.6` da **`10` viewport × `5` scale (`50`)** va **`10` viewport × `5` scale × `6` Safe Area (`300`)** matritsalarida oldingi tizim **`942` ta Safe Area tashqarisiga chiqish (`safe_oob`)** va menyularda (`MainMenu: 17`, `LevelSelect: 20`) kesilish muammosini ko‘rsatdi.
- Yagona autoload qo‘shmasdan mavjud [`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd) orqali keshi-va-signalli Safe Area koordinata konvertatsiyasi, `Effective Touch Scale` fallbacki, [`project.godot`](project.godot) da `Sensor Landscape` (`4`), event-driven responsive HUD (`CombatHUD`, `MobileControls`, `PauseMenu`, barcha overlaylar va menyular) hamda multi-touch / `DEVICE_ID_EMULATION` himoyalari joriy etilib, barcha **`50/50`** va **`300/300`** matritsalarda **`overlaps=0, vp_oob=0, safe_oob=0`** ga erishildi.

## 2. Mobile UI Baseline (O‘zgarishdan Oldingi Holat)
- **`MATRIX_50` (`Before`, insetsiz):** `50/50`, `overlaps=0`, `oob=0` (`MOBILE_25_AUDIT 25/25` qayta tasdiqlandi).
- **`MATRIX_300` (`Before`, 6 Safe Area ssenariyi):** `300` kombinatsiyada **`safe_oob=942`** (`TopLeftPanel`, `TopRightPanel`, `VirtualJoystick`, `JumpButton`, `PauseButton` notch/navigation bar ostiga kirgan; `CombatHUD` `BossPanel` esa `avail_w < 300` tor joyda overlap xavfiga ega edi).
- **Menyu Baseline (`Before`):** `MainMenu safe_oob=17`, `LevelSelect safe_oob=20` (`340×380` kartochkalar left+right notchda torayganda chiqib ketar edi).
- **Touch / Input Baseline Topilmalari:** `VirtualJoystick` va `MobileActionButton` `_input()` da `set_input_as_handled()`, `touch.canceled` hamda `DEVICE_ID_EMULATION (-1)` filtriga ega emas edi; `MobileControls.set_controls_visible(false)` aktiv tugma vizual `scale (0.9)` va `_touch_index` ni majburiy tozalamas edi.

## 3. Landscape Orientation ([`project.godot`](project.godot))
- `[display]` bo‘limiga `window/handheld/orientation=4` (`DisplayServer.SCREEN_SENSOR_LANDSCAPE`) qo‘shildi (`Godot 4.7.2` `ProjectSettings` tekshiruvi bilan tasdiqlangan).
- Portrait va Reverse Portrait bloklanadi; Landscape Left va Landscape Right o‘rtasida aylantirilganda viewport/Safe Area signallari (`size_changed`, `safe_area_changed`) HUD va Joystick markazini qayta hisoblaydi. Desktop oynasining erkin resize ishlashi saqlangan. *Haqiqiy Android rotation tasdig‘i: `PENDING DEVICE TEST`.*

## 4. Screen Resolution Matrix (`50` va `300` Kombinatsiya)
Tekshirilgan **`10` ta viewport** (`960×540`, `1280×720`, `1920×1080`, `2160×1080`, `2340×1080`, `2400×1080`, `2520×1080`, `2560×1080`, `1920×1200`, `1920×1440` `4:3`) × **`5` ta Touch Scale** (`0.75`, `1.00`, `1.15`, `1.25`, `1.35`):
- **Asosiy matritsa (`50/50`):** `overlaps=0`, `oob=0`.
- **Safe Area simulyatsiya matritsasi (`300/300`):** `overlaps=0`, `vp_oob=0`, `safe_oob=0`.

## 5. Safe Area Architecture ([`mobile_input_manager.gd`](scripts/autoload/mobile_input_manager.gd))
- Yangi autoload qo‘shmasdan `MobileInputManager` ichida `safe_area_changed(margins)`, `refresh_safe_area()`, `get_safe_margins()`, `get_safe_viewport_rect()`, `apply_safe_margin_container()`, `apply_safe_control_offsets()` hamda simulyatsiya testlari uchun runtime `set_safe_area_override()` / `clear_safe_area_override()` yaratildi.
- `raw_key` keshi bir xil viewport/safe_rect holatida ortiqcha qayta hisoblash va `DisplayServer` shovqinini oldini oladi; headless yoki `0` rect holatda xavfsiz `(0,0,0,0)` fallback ishlaydi.

## 6. Coordinate Conversion (Physical Display → Window → Viewport → UI)
- Android da fizik ekran/oyna Safe Area piksellari `vis_size / ref_size` (`canvas_items/expand` koeffitsienti) orqali aniq virtual `CanvasLayer`/`Control` koordinatalariga o‘giriladi (masalan `2400×1080` -> `1600×720` da `120 px` chap notch = `80 px` virtual + `8 px` nafas bo‘shlig‘i = `88 px`).
- Desktop oynali rejimda `DisplayServer.window_get_position()` / `window_get_size()` oynasi ekran `safe_rect` bilan kesishishi orqali soxta notch qo‘shilmaydi.

## 7. Notch & Cutout Simulation (`6` Ssenariy × `10` Viewport × `5` Scale)
Simulyatsiya qilingan ssenariylar: `no_inset`, `left_notch (5.5%)`, `right_notch (5.5%)`, `top_cutout (5.5%)`, `bottom_nav (6.0%)`, `asymmetric_combo (L 5.0%, T 4.5%, R 3.5%, B 5.0%)`. Barcha `300/300` holatda `VirtualJoystick`, `FIRE`, `JUMP`, `DASH`, `SLASH`, `RLD`, `PAUSE`, `TopLeftPanel`, `TopRightPanel`, `BossPanel` Safe Area ichida qoldi (`safe_oob=0`, `overlaps=0`). *Izoh: bu sintetik simulyatsiya bo‘lib, real Android cutout sinovi `PENDING DEVICE TEST` dir.*

## 8. Responsive Layout & 9. VirtualJoystick (`deadzone = 0.2`)
- [`virtual_joystick.gd`](scripts/ui/mobile/virtual_joystick.gd): `deadzone = 0.2` saqlandi, `resized` da `pivot_offset = Vector2(0, size.y)` yangilanadi, barmoq doiradan chiqsa ham `_touch_index` saqlanadi, `touch.canceled` / `release` / `force_release()` darhol harakatni `0` ga tushiradi, ikkinchi barmoq aktiv joystickni o‘g‘irlamaydi.

## 10. Action Buttons & 11. Touch Scale (`75–135%`)
- [`mobile_action_button.gd`](scripts/ui/mobile/mobile_action_button.gd): `FIRE (84×84)`, `JUMP (80×80)`, `DASH (74×74)`, `SLASH (74×74)`, `RLD (68×68)`, `PAUSE (60×60)`. `resized` da `pivot_offset = size * 0.5` sinxronlanadi, `DEVICE_ID_EMULATION` e’tiborsiz qoldiriladi va da’vo qilingan event `set_input_as_handled()` bilan yopiladi.
- [`mobile_controls.gd`](scripts/ui/mobile/mobile_controls.gd): `SettingsManager.touch_scale` (`0.75–1.35`, `user://settings.cfg` saqlanadi) o‘zgarmagan holda juda tor Safe Area da `effective_touch_scale` xavfsiz qisqartiriladi (`0.55..requested`). `PauseButton` endi SafeMargin o‘ng qirrasidan `TopRightPanel` kengligiga mos masofada (`-(right_hud_w + 74)..-(right_hud_w + 14)`) joylashib hech qachon `TopRightPanel` yoki `BossPanel` ga urilmaydi.

## 12. Multi-Touch & 13–14. Drag-to-Aim / Auto Aim / Desktop Separation
- `verify_mobile_ui_846.gd` haqiqiy `InputEventScreenTouch` va `InputEventScreenDrag` bilan `Joystick + FIRE + JUMP + DASH + SLASH + RELOAD`, mustaqil barmoq bo‘shatish, `Pause` vaqtida `FIRE` ni tozalash, `10 px` deadzone / `52 px` radiusli 360° Drag-to-Aim (yuqoriga/diagonal), hamda Auto Aim (`aim_assist.gd` `8.4.3` keshi saqlangan, `DORMANT` Boss rad etiladi, manual aim ustuvor) ni tasdiqladi.
- Desktop klaviatura/sichqoncha (`WASD`, `Space`, `Shift`, `LMB/J`, `RMB/K`, `R/F`, `P`) to‘liq saqlangan; `DEVICE_ID_EMULATION` filtri ikkilangan touch+mouse action chiqishini to‘sadi.

## 15–20. Combat HUD, Boss HUD, Menus & Overlays
- [`combat_hud.gd`](scripts/ui/combat_hud.gd): `TopLeftPanel`, `TopRightPanel`, `ControlsHint`, `BannerLabel`, `BossPanel` (Desktop bottom-center / Mobile top-center; juda tor `avail_w < 300` bo‘lsa ustki panellar ostiga `y = mt + 132` ga silliq tushadi) hamda `LevelComplete`, `GameOver`, `GameCompleted` overlaylar Safe Area bilan boshqariladi.
- [`main_menu.gd`](scripts/ui/main_menu.gd): SafeArea chetlari, kichik balandlikda ixcham spacing, `LogoWrapper` moslashuvi hamda `20:9`/`21:9` ekranlarda `HeroShowcase`/`HeroPlatform` ning o‘ng tomonda muvozanatli joylashuvi (`MainMenu safe_oob: 17 -> 0`).
- [`settings_menu.gd`](scripts/ui/settings_menu.gd), [`level_select.gd`](scripts/ui/level_select.gd) (`level_select.tscn` kartochka min kengligi `340 -> 260`, `LevelSelect safe_oob: 20 -> 0`, `SECTOR // 03  [COMPLETED]` saqlangan), [`credits_menu.gd`](scripts/ui/credits_menu.gd), [`pause_menu.gd`](scripts/ui/pause_menu.gd): barcha `CenterContainer`/`SafeArea` lar Safe Area ichida va dinamik o‘lchamda (`menu_vp_oob=0`, `menu_safe_oob=0`).

## 21–22. Input Routing, Resize Cancellation & Accessibility
- Viewport resize yoki Safe Area almashishi (`1280×720 -> 2400×1080`) paytida `MobileControls` aktiv barmoqlarni majburiy bo‘shatadi (`0` stuck input). `Camera Shake`, `Reduced Flash`, `Touch Scale`, `Visual Effects`, yuqori kontrast va tekst+progress indikatorlari saqlandi.

## 23–25. Rendered Screenshots, Performance & Regression Results
- **OpenGL Skrinshotlar (`15` `Before` + `15` `After`):** `MainMenu 16:9/20:9`, `Settings 16:9/4:3`, `NeonCity/SecretLab MobilePreview`, `FinalBattle BossHUD`, `TouchScale 75/100/135%`, `LeftNotch/RightNotch 20:9`, `PauseMenu`, `GameOver`, `GameCompleted` — vizual tekshiruvda `0` overlap, `0` clipping, tiniq `Nearest` piksel san’ati.
- **`verify_mobile_ui_846.gd`:** **`44/44 PASS`**, `orphans=0`, `EXIT=0`.
- **To‘liq 21 ta Skript (`EXIT=0`, `0` Leak):** `verify_mobile_ui_846` (`44/44`), `verify_vfx_optimization_845` (`53/53`), `verify_audio_memory_optimization_844` (`155/155`), `verify_cpu_optimization_843` (`74/74`), `verify_graphics_optimization_842` (`75/75`), `verify_mobile_audit_841` (`53/53`), `verify_final_gameplay_838` (`241/241`), `837`, `836`, `835`, `834`, `833`, `832`, `831`, `audio_arch`, `822`, `823`, `824`, `omega_combat`, `omega_x`, `probe_wm_close.gd` (`EXIT=0`, `0` leak).
- **Sahnalar & Benchmark:** **`35/35` sahna PASS**; **`24/24` mobil benchmark** + `MOBILE_25_AUDIT` (`25/25 overlaps=0 oob=0`); `LIFECYCLE_AUDIT` (`base=102 -> peak=443 -> end=102`, `80.52 -> 93.02 -> 80.65 MB`, `orphans=0`); `WIN_ENGINE_PROC_846`: `peak_ws_mb = 180.51 MB`, `peak_pm_mb = 127.88 MB`.

## 26. Remaining Issues & 27. Real Android Testing Requirements
- `8.4.7` (Android `APPLICATION_PAUSED`/`FOCUS_OUT` avto-pauza va mobil profil presetlari) va `8.4.8` hali boshlanmagan.
- Real Android qurilmada (`2–3 GB` & zamonaviy `20:9` notch/cutout telefonlar va `4:3` planshetlar) fizik touch ergonomikasi, `Sensor Landscape` burilishi, haqiqiy Display Cutout insetlari va FPS/issiq sinovi **`PENDING DEVICE TEST`** holatida qolmoqda (`export_presets.cfg` hali yo‘q).
