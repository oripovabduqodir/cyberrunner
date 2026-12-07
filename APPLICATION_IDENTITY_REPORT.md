# APPLICATION_IDENTITY_REPORT.md — 9.3 Application Icon, Splash & Final App Identity Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Bosqich:** `9.3 — Professional Application Icon & Identity`  
**Dvigatel:** `Godot Engine v4.7.2.stable.official.ed1daf0bf` Standard  
**Holat:** **`YAKUNLANDI`** *(Production APK/AAB hali yaratilmagan — `9.4` ga qoldirildi; haqiqiy Android qurilma launcher/splash sinovi `9.5` da bajariladi)*

---

## 1. Ilova Identifikatsiyasi & Versiya Konfiguratsiyasi

| Parametr | Qiymat | Fayl / Joylashuv |
|---|---|---|
| **Game Title (Brand)** | `CYBER RUNNER — THE LAST RESISTANCE` | Branding / Docs |
| **Android Launcher Name** | `CYBER RUNNER` | `project.godot` `config/name`, `export_presets.cfg` `package/name` |
| **Package Identifier** | `com.oripov.cyberrunner` | `export_presets.cfg` `package/unique_name` |
| **Semantic Version (`version/name` & `config/version`)** | `1.0.0` | `project.godot` `application/config/version`, `export_presets.cfg` `version/name` |
| **Android Version Code** | `1` | `export_presets.cfg` `version/code` |
| **In-Game `MainMenu` Yozuvi** | `v0.1.0` *(o‘zgartirilmadi)* | `scenes/ui/main_menu.tscn` |
| **Display & Physics Baseline** | `1280×720`, `Sensor Landscape (4)`, `GL Compatibility`, `60 Hz` | `project.godot` |

---

## 2. Yaratilgan Original Brend Resurslari (`res://assets/branding/`)

Barcha `6` ta resurs **100% original loyiha vektor/raster san’ati (`Project Original`)** bo‘lib, `Cyborg Helmet + Dual-Tone Neon Visor (#00E5FF / #D946EF) + Deep Obsidian (#080B19)` identifikatsiyasi asosida yaratildi:

| Fayl | Turi & O‘lcham | Hajm (Disk) | `alpha` | Rol | Export Holati |
|---|---|---:|---|---|---|
| [app_icon_master.svg](assets/branding/app_icon_master.svg) | SVG Vector (`1024×1024` viewBox) | `6,403 B` | Vector | Master vektor manba | **`EXCLUDE`** (PCK dan chiqarilgan) |
| [app_icon.png](assets/branding/app_icon.png) | PNG `512×512` | `91,229 B` | `false` | `config/icon` & `main_192x192` | **`INCLUDE`** (`0` compress / lossless) |
| [adaptive_foreground.png](assets/branding/adaptive_foreground.png) | PNG `432×432` | `34,234 B` | `true` | `adaptive_foreground_432x432` | **`INCLUDE`** (`72 px+` safe-zone margin) |
| [adaptive_background.png](assets/branding/adaptive_background.png) | PNG `432×432` | `55,509 B` | `false` | `adaptive_background_432x432` | **`INCLUDE`** (To‘liq shaffof emas) |
| [adaptive_monochrome.png](assets/branding/adaptive_monochrome.png) | PNG `432×432` | `7,177 B` | `true` | `adaptive_monochrome_432x432` | **`INCLUDE`** (Android 13+ themed icon) |
| [boot_splash.png](assets/branding/boot_splash.png) | PNG `1280×720` | `117,138 B` | `false` | `boot_splash/image` | **`INCLUDE`** (`Keep`, `#080B19` fon) |
| **Jami (`assets/branding/`)** | **`6` fayl** | **`311,690 B` (`0.30 MiB`)** | — | — | `5` PNG PCK da, `1` SVG excluded |

> Original placeholder `res://icon.svg` diskda tegilmasdan saqlandi, lekin endi loyiha ikonkasidan uzildi.

---

## 3. `project.godot` & `export_presets.cfg` O‘zgarishlari

- **`project.godot`:**
  - `config/version="1.0.0"`
  - `config/icon="res://assets/branding/app_icon.png"`
  - `boot_splash/show_image=true`
  - `boot_splash/image="res://assets/branding/boot_splash.png"`
  - `boot_splash/bg_color=Color(0.0313726, 0.0431373, 0.0980392, 1)` (`#080B19`)
  - `boot_splash/stretch_mode=1` (`Keep`)
  - `boot_splash/use_filter=true`
- **`export_presets.cfg` (`Android Debug ARM64`, BOM-siz UTF-8):**
  - `exclude_filter` ga `assets/branding/app_icon_master.svg` qo‘shildi.
  - `launcher_icons/main_192x192="res://assets/branding/app_icon.png"`
  - `launcher_icons/adaptive_foreground_432x432="res://assets/branding/adaptive_foreground.png"`
  - `launcher_icons/adaptive_background_432x432="res://assets/branding/adaptive_background.png"`
  - `launcher_icons/adaptive_monochrome_432x432="res://assets/branding/adaptive_monochrome.png"` (`Godot 4.7.2` standart qo‘llab-quvvatlaydi!)

---

## 4. Packaging & Runtime Verifikatsiyasi

- **`--export-pack "Android Debug ARM64"`:** `EXIT=0`, `0` ogohlantirish; PCK hajmi `10,167,036 B` (`9.2`) -> **`10,558,800 B` (`10.07 MiB`, `+391,764 B`)**, `655` yozuv (`7` branding `.ctex`/`.import`, `0` `app_icon_master.svg`, `0` `.translation`, `0` `.md`).
- **Standalone PCK Runtime & OpenGL Render (`9.3`):** Standalone PCK runtime `33/33` (`sfx_resolved=60`, `0` orphan, `EXIT=0`); Desktop OpenGL 3.3 `1280×720` yuklash + Main Menu skrinshoti `EXIT=0`.
- **Invariantiya Himoyasi:** Barcha `148` gameplay PNG (`392,299 B`), `78` WAV, `3` OGG, `46` `.gd`, `35` `.tscn`, `7` `.tres`, `1` `.gdshader`, `5` autoload va `3` `licenses/*.txt` mutlaqo o‘zgarmadi.
