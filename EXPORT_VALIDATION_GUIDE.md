# EXPORT_VALIDATION_GUIDE.md — Stage 8.5.4 & 9.2 Eksport Paketini Tekshirish Qo‘llanmasi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)

---

## 1. Stage 8.5.4 Ichidagi Tekshiruvlar (Hozir Bajarildi)
1. **Dependency & Registry Audit:** `analyze_export_854.gd` (`ResourceLoader.get_dependencies()` + string `res://` + `AudioRegistry` + `Engine.get_copyright_info()`).
2. **Manifest & Hash Tasdig‘i:** [EXPORT_RESOURCE_MANIFEST.csv](EXPORT_RESOURCE_MANIFEST.csv), [EXPORT_REQUIRED_FILES.txt](EXPORT_REQUIRED_FILES.txt), [EXPORT_EXCLUDED_FILES.txt](EXPORT_EXCLUDED_FILES.txt), [EXPORT_LICENSE_FILES.txt](EXPORT_LICENSE_FILES.txt), [EXPORT_DYNAMIC_RESOURCES.txt](EXPORT_DYNAMIC_RESOURCES.txt).
3. **Izolyatsiya Qilingan Staging Simulyatsiyasi (`CYBER_RUNNER_EXPORT_SIMULATION_854_*`):** Production ga tegmasdan `EXCLUDE` fayllari olib tashlangan nusxada toza `--headless --import` (`EXIT=0`) va runtime resurs/sahna/audio yuklash sinovi.
4. **`verify_export_resource_filtering_854.gd` (`16` guruh) + `27` ta regressiya skripti.**

---

## 2. `9.2` Bosqichda Haqiqiy PCK/APK Yaratilgandan Keyingi Tekshiruv Ro‘yxati (`PENDING 9-BOSQICH`)
Haqiqiy Android Export Templates + SDK/JDK o‘rnatilib `export_presets.cfg` yaratilgach:
1. `--export-pack "Android" "build/cyberrunner_check.pck"` (yoki APK unzip -> `assets/`):
   - **Majburiy Bor:** `project.godot`, `default_bus_layout.tres`, `licenses/GODOT_LICENSE.txt`, `licenses/CC_BY_4_0.txt`, `licenses/THIRD_PARTY_NOTICES.txt`, `35` sahna, `46` `.gd`, `148` `.png.import`/`.ctex`, `78` `.wav.import`/`.sample`, `3` `.ogg.import`/`.oggvorbisstr`.
   - **Qat’iyan Yo‘q:** `*.md`, `*.translation`, `EXPORT_*`, `.git/`, `.gitkeep`, `verify_*.gd`, `probe_*.gd`, `*.keystore`, `*.jks`, `export_credentials.cfg`, `progress.cfg`, `settings.cfg`, eski `Snake` WAV hashlar.
2. **Mustaqil `--main-pack` Runtime Sinovi (`8.5.5` da tasdiqlangan):** Bo‘sh katalogda faqat `.pck` fayl bilan `--headless --main-pack <file.pck>` ishga tushirilib source fallback yo‘qligini tasdiqlash.
3. **Real Android Qurilma (`adb`):** `NeonCity` -> `SecretLaboratory` -> `FinalBattle` (`OMEGA-X`), `CreditsMenu`, Audio SFX/Music va Safe Area ([ANDROID_DEVICE_TEST_PLAN.md](ANDROID_DEVICE_TEST_PLAN.md)).
