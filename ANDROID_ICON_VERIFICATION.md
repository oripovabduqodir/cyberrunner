# ANDROID_ICON_VERIFICATION.md — Android Launcher, Adaptive & Splash Tekshiruv Hujjati (9.3)

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Dvigatel:** `Godot Engine v4.7.2.stable` Standard  
**Eslatma:** Quyidagi vizual tekshiruvlar **desktop/scripted preview renders (`scratch/branding_previews_931/`)** va avtomatik pikselli/PCK auditlarga asoslangan; **haqiqiy Android qurilmada launcher va boot-splash ko‘rinishi `9.5` bosqichda (`PENDING DEVICE TEST`) tasdiqlanadi**.

---

## 1. Tekshirilgan Konfiguratsiya & Fayllar

| Android / Godot Kaliti | Qiymat | O‘lcham & Format | Tekshiruv Holati |
|---|---|---|---|
| `application/config/name` | `"CYBER RUNNER"` | String | **PASS** |
| `application/config/version` | `"1.0.0"` (`code=1`) | SemVer | **PASS** |
| `application/config/icon` | `res://assets/branding/app_icon.png` | `512×512` PNG (`alpha=false`) | **PASS** |
| `launcher_icons/main_192x192` | `res://assets/branding/app_icon.png` | `512×512` (`>=192×192`) | **PASS** |
| `launcher_icons/adaptive_foreground_432x432` | `res://assets/branding/adaptive_foreground.png` | `432×432` PNG (`alpha=true`) | **PASS** |
| `launcher_icons/adaptive_background_432x432` | `res://assets/branding/adaptive_background.png` | `432×432` PNG (`alpha=false`) | **PASS** |
| `launcher_icons/adaptive_monochrome_432x432` | `res://assets/branding/adaptive_monochrome.png` | `432×432` PNG (`alpha=true`) | **PASS (`4.7.2` Native)** |
| `application/boot_splash/image` | `res://assets/branding/boot_splash.png` | `1280×720` PNG (`alpha=false`) | **PASS** |
| `application/boot_splash/stretch_mode` | `1` (`Keep`) | `use_filter=true`, `#080B19` | **PASS** |

---

## 2. Vizual Preview Natijalari (`scratch/branding_previews_931/`)

`generate_branding_931.gd` + `run_opengl_931.ps1` orqali yaratilgan va bevosita ko‘zdan kechirilgan desktop preview tasvirlar:
1. **`00_branding_showcase_sheet.png`:** Barcha ikonka, maskalar, splash va palitra umumiy ko‘rinishi — **PASS (ko‘zdan kechirildi)**.
2. **`02_launcher_sizes_strip.png` (`32, 48, 72, 96, 144, 192` px, dark & light fon):** Barcha o‘lchamlarda kiborg dubulg‘asi va cyan-magenta vizor aniq ajralib turadi — **PASS**.
3. **`03_adaptive_circle.png`, `04_adaptive_rounded_square.png`, `05_adaptive_squircle.png`:** Barcha adaptive maska shakllarida dubulg‘a, shoxlar va vizor xavfsiz zonada (`>= 72 px` chetki masofa) kesilmasdan joylashgan — **PASS**.
4. **`06_monochrome_themed.png`:** Android 13+ themed icon ko‘rinishida (monoxrom cyan/violet/slate misollari) siluet aniq o‘qiladi — **PASS**.
5. **`07_boot_splash_1280x720.png`, `08_boot_splash_20_9.png`, `09_boot_splash_4_3.png`:** `16:9`, `20:9` ultrawide va `4:3` planshet nisbatlarida `#080B19` cheti bilan chok-siz birlashadi, matn markazda qoladi — **PASS**.
6. **`10_rendered_main_menu_opengl3.png` (`1280×720` OpenGL 3.3):** O‘yin desktop OpenGL muhitida hech qanday xatosiz Main Menu (`v0.1.0`) ga o‘tadi — **PASS**.

---

## 3. Haqiqiy Android Qurilma Sinovi Rejasi (`9.5` Uchun `PENDING DEVICE TEST`)

- APK ichida `@mipmap/icon`, `@mipmap/icon_foreground`, `@mipmap/icon_background`, `@mipmap/icon_monochrome` va `boot_splash` mavjudligini `aapt2` / `unzip` + real Android launcher da tekshirish.
- Xiaomi/MIUI, Samsung OneUI, Pixel Stock launcherlarida dumaloq, squircle, rounded-square hamda **Material You / Monochrome Themed Icon** rejimlarini tasdiqlash.
- Telefon ishga tushirishda (`Cold Start`) boot-splashdan Main Menu gacha miltillash (*flicker*) yo‘qligini tekshirish.
