# ANDROID_EXPORT_FILTER_BLUEPRINT.md — Stage 8.5.4, 9.2 & 9.3 Android Eksport Resurs Filtrlash Rejasi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Maqsadli Dvigatel:** `Godot Engine v4.7.2.stable` Standard (`GL Compatibility`, `1280×720`, `Sensor Landscape = 4`, `60 Hz` Physics)  
**Holat:** **`Stage 9.3` Da Brending Filtrlari (`assets/branding/app_icon_master.svg` excluded, `5` PNG included) [export_presets.cfg](export_presets.cfg) Ichiga Tatbiq Etildi — APK/AAB build `9.4` da bajariladi.**

---

## 1. Tanlangan Eksport Resurs Rejimi (`export_filter`)
Godot `4.7.2` `EditorExportPreset` da `4` ta asosiy rejim baholandi:
1. **`0` — `all_resources` (*Export all resources in the project*):** Loyiha ichidagi barcha tan olingan Godot resurslari va remapped importlar avtomatik paketlanadi. **`AudioRegistry` (`78` WAV + `3` OGG)** va **`SceneTransition`** string yo‘llari (`res://...`), shuningdek `26` ta `.gd` preload qilingan PNG lar **100% saqlanishi kafolatlanadi**.
2. **`1` — `scenes` (*Export selected scenes and dependencies*):** `AudioRegistry` string lug‘atlaridagi `78` ta WAV va `SceneTransition` dinamik sahnalari statik sahna bog‘liqligidan tushib qolish xavfi bor.
3. **`2` — `resources` (*Export selected resources and dependencies*):** Qo‘lda ro‘yxat yuritish talab qiladi, yangi daraja/SFX qo‘shilganda sinish xavfi yuqori.
4. **`3` — `exclude` (*Export all resources except checked below*):** Faqat aniq bitta faylni editor UI da belgilab chiqarish uchun qulay, lekin pattern filtrlashda `all_resources` + `exclude_filter` soddaroq va deterministik.

**Tanlangan Optimal Strategiya:**
- **`export_filter = 0` (`"all_resources"`)** + aniq **`include_filter`** + to‘qnashuvsiz **`exclude_filter`**.
- Chunki Stage `8.5.1` (`30` unused PNG arxivlandi) va Stage `8.5.2` (`8,192 B` va debug qoldiqlar arxivlandi) dan keyin loyiha ichida **ortiqcha gameplay/grafika/audio resursi qolmagan (`148/148` PNG va `78/78` WAV faol)**.

---

## 2. Aniq Include & Exclude Filtrlar (`export_presets.cfg` Uchun)
> **Muhim Godot Qoidasi (Filter Precedence):** `include_filter` standart resurs bo‘lmagan fayllarni (`.txt`, `.csv`, `.json`) qo‘shadi; `exclude_filter` esa ham standart resurslarga, ham `include_filter` dan o‘tgan fayllarga qo‘llanadi. Shu sababli `exclude_filter` ichiga umumiy `*.txt` yozilmaydi — aks holda `licenses/*.txt` bekor bo‘lib qoladi.

```ini
export_filter=0
include_filter="licenses/*.txt"
exclude_filter="*.md, *.csv, *.ps1, *.py, EXPORT_*, *.translation, **/.gitkeep, scripts/debug/*, screenshots/*, assets/branding/app_icon_master.svg, *.log, *.tmp, *.bak, *.old, *.orig, *.rej, *.keystore, *.jks, *.p12, *.pem, export_credentials.cfg"
```

---

## 3. Himoyalangan Runtime Fayllar & Dinamik Resurslar
- **Core & Autoloads (`5` ta):** `project.godot`, `default_bus_layout.tres`, `icon.svg`, [settings_manager.gd](scripts/autoload/settings_manager.gd), [audio_manager.gd](scripts/autoload/audio_manager.gd), [scene_transition.tscn](scenes/ui/scene_transition.tscn)/[`.gd`](scripts/autoload/scene_transition.gd), [level_progress_manager.gd](scripts/autoload/level_progress_manager.gd), [mobile_input_manager.gd](scripts/autoload/mobile_input_manager.gd).
- **Gameplay, Sahnalar, Shader & Resurslar:** Barcha `46` ta `.gd`, `35` ta `.tscn` (shuningdek `scenes/levels/test_level.tscn` ham regression/sandbox test sahnasi sifatida saqlanadi), `7` ta `.tres`, `1` ta `shaders/omega_x_cyber.gdshader`, `230` ta `.import`, `47` ta `.uid`.
- **Grafika (`148` Gameplay PNG + `5` Branding PNG = `153` PNG):** Barcha `148` ta gameplay PNG + `5` ta original brending PNG (`app_icon.png`, `adaptive_foreground.png`, `adaptive_background.png`, `adaptive_monochrome.png`, `boot_splash.png` — `.godot/imported/*.ctex` ga remapped) ([EXPORT_REQUIRED_FILES.txt](EXPORT_REQUIRED_FILES.txt)). Vektor manba `assets/branding/app_icon_master.svg` esa `exclude_filter` orqali PCK dan chiqarilgan.
- **Dinamik Audio (`81` fayl — `78` WAV + `3` OGG):** Barcha `76` ta `AudioRegistry` sound ID va variantlari (shu jumladan `8.5.3` da CC0 Kenney ga almashtirilgan `7` ta Plasma WAV hamda `Drone`/`Laser` looplar) [EXPORT_DYNAMIC_RESOURCES.txt](EXPORT_DYNAMIC_RESOURCES.txt) da ro‘yxatga olindi. (`8.2.5–8.2.7 DEFERRED` audio kechikishisiz saqlangan).
- **Majburiy Litsenziya Fayllari (`3` ta, `107,280 B`):**
  - `res://licenses/GODOT_LICENSE.txt` (`1,149 B`)
  - `res://licenses/CC_BY_4_0.txt` (`14,262 B` — DavidKBD & chierit attribution + CC BY 4.0 to‘liq matni)
  - `res://licenses/THIRD_PARTY_NOTICES.txt` (`91,869 B` — o‘yin binary eslatmalari + Godot Engine `102` ta komponenti)
  - Hamda in-app `CreditsMenu` ([credits_menu.tscn](scenes/ui/credits_menu.tscn)).

---

## 4. Debug vs Release Siyosati & Xavfsizlik
- **Debug (`*.apk` dev sinovi):** O‘yin resurs filtrlari **Release bilan bir xil** saqlanadi (`debug` da ham hech qanday test/secret/`*.md` qo‘shilmaydi). `export_credentials.cfg`, `*.keystore`, `*.jks`, real `user://settings.cfg` va `user://progress.cfg` eksport papkasida mutlaqo bo‘lmaydi (`.gitignore` bilan himoyalangan).
- **Hidden/VCS Kataloglar:** `.git/`, `.gitignore`, `.gitattributes`, `.godot/` xom shakli Godot eksportchi tomonidan avtomatik o‘tkazib yuboriladi; faqat `.godot/imported/*` va remap ma’lumotlari paketlanadi.

---

## 5. `9.2` Bosqichda Tekshirish Tartibi
1. Godot `4.7.2` (Standard yoki Mono — `0` `.cs` fayl sabab Standard tavsiya etiladi) uchun Android export template o‘rnatish.
2. `export_presets.cfg` ga yuqoridagi `export_filter`, `include_filter` va `exclude_filter` ni kiritish.
3. `--export-pack` yoki `--export-debug` orqali `.pck`/`.apk` ichida `res://licenses/*.txt`, `assets/audio/**/*.wav`, `assets/enemies/boss/omega_x/*.png` va `.remap` lar borligini, `*.md`/`*.csv`/`.git`/`.gitkeep` esa yo‘qligini tekshirish ([EXPORT_VALIDATION_GUIDE.md](EXPORT_VALIDATION_GUIDE.md)).
