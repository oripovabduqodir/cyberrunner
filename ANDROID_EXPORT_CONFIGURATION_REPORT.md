# ANDROID_EXPORT_CONFIGURATION_REPORT.md — 9.2 Android Export Configuration Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Dvigatel:** `Godot Engine v4.7.2.stable.official.ed1daf0bf` (Standard)  
**Bosqich:** `9.2-BOSQICH: Professional Android Export Configuration`  
**Holat:** **TEXNIK JIHATDAN YAKUNLANDI (`PASS` — production `export_presets.cfg` yaratildi; haqiqiy APK/AAB, release keystore va 9.3–9.4 boshlanmadi)**

---

## 1. Incremental Backup & Disk Space Protection
- **Yangi To‘liq Backup Yaratilmadi:** `855` va `911` backuplari saqlandi; hech qanday oldingi arxiv o‘chirilmadi.
- **Incremental `9.2` Snapshot:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_INCREMENTAL_921_20261206_214632` (`12` fayl / `907,481 B` < `0.9 MiB` — o‘zgartiriladigan hujjatlar, `EXPORT_*`, `.gitignore` va `editor_settings-4.7.tres`).
- **Build Output Manzili (Repo Tashqarisida):** `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.0_arm64_debug.apk` (vaqtinchalik `_temp_check_921.pck` sinovdan so‘ng tozalandi — `TEMP_PCK_CLEANED=True`).
- **Disk Bo‘sh Joyi (`Before -> During/After`):** `C:` `23.97 GB`, `D:` `203.97 GB` (katta qo‘shimcha nusxalarsiz saqlandi).

---

## 2. Production `export_presets.cfg` Spetsifikatsiyasi
- **Fayl & Kodlash:** [export_presets.cfg](export_presets.cfg), **UTF-8 without BOM** (`5B 70 72` = `[pr`, `has_bom=False`), `ConfigFile.load()` `EXIT=OK`.
- **Preset Identifikatsiyasi:**
  - `name="Android Debug ARM64"`, `platform="Android"`, `runnable=true`, `gradle_build/export_format=0` (**Export APK**).
  - `package/unique_name="com.oripov.cyberrunner"`, `package/name="CYBER RUNNER"` *(ichki to‘liq nom `CYBER RUNNER — THE LAST RESISTANCE` saqlanadi; `9.3` da final icon/identity bilan qayta tasdiqlanadi)*.
  - `version/name="1.0.0"`, `version/code=1`, `package/app_category=2` (`Game`), `package/signed=true`, `package/show_in_android_tv=false`, `package/show_in_app_library=true`, `package/retain_data_on_uninstall=false`.
- **Arxitektura (`Section 7`):**
  - `architectures/arm64-v8a=true`, `armeabi-v7a=false`, `x86=false`, `x86_64=false`.
  - *Cheklov:* Ushbu Debug APK faqat ARM64 Android qurilmalarida ishlaydi; ulangan telefon hozir yo‘q (`adb devices -l`: **`NO_DEVICE_CONNECTED`** — `ro.product.cpu.abilist` `9.3/9.5` da tekshiriladi).
- **SDK & Prebuilt Template Mosligi (`Section 8`):**
  - `gradle_build/use_gradle_build=false` (prebuilt `android_debug.apk` / `android_release.apk`).
  - `Godot 4.7.2` binariy auditi va `aapt2 dump xmltree android_debug.apk` tasdiqladiki: `gradle_build/min_sdk` va `gradle_build/target_sdk` override qiymatlari **faqat `use_gradle_build=true` bo‘lganda qo‘llanadi**. Prebuilt shablonning o‘z manifestida `minSdkVersion=24`, `targetSdkVersion=36` (`compileSdkVersion=36`) o‘rnatilgan. Yakuniy effektiv manifest qiymatlari `9.4` da qurilgan haqiqiy APK ustida `aapt2` bilan tasdiqlanadi.
- **Permissions (`Section 10`):**
  - Barcha `19` ta Android ruxsat kaliti (`internet`, `access_network_state`, `access_wifi_state`, `camera`, `record_audio`, `read_contacts`, `access_fine/coarse_location`, `read_sms`, `read_call_log`, `read/write_external_storage`, `read_media_*`, `bluetooth`, `post_notifications`, `get_accounts`, `vibrate`) **`false`**, `permissions/custom_permissions=PackedStringArray()`.
  - `user://settings.cfg` va `user://progress.cfg` ilovaning xususiy ichki xotirasida (`getFilesDir()`) ishlaydi — tashqi storage ruxsati talab qilinmaydi. Prebuilt `android_debug.apk` manifestida `uses-permission` yozuvlari **`0` ta** (`ProfileInstallReceiver` o‘zini himoyalash uchun `android:permission="android.permission.DUMP"` atributiga ega).
- **Display, Grafika & Resource Filtering (`Section 11–13`):**
  - `gl_compatibility`, `1280×720` (`canvas_items`/`expand`), `Nearest`, `Sensor Landscape (4)`, `60 Hz` Physics, `screen/immersive_mode=true`, `screen/edge_to_edge=true`.
  - `export_filter=0`, `include_filter="licenses/*.txt"`, `exclude_filter="*.md, *.csv, *.ps1, *.py, EXPORT_*, *.translation, **/.gitkeep, scripts/debug/*, screenshots/*, *.log, *.tmp, *.bak, *.old, *.orig, *.rej, *.keystore, *.jks, *.p12, *.pem, export_credentials.cfg"`.
  - `launcher_icons/*=""` (`res://icon.svg` o‘zgarishsiz qoldirildi; professional iconlar `9.3` ga rejalashtirilgan).

---

## 3. PCK Eksporti, Litsenziya SHA-256 va Regressiya Natijalari
- **Regressiya (`LOW-921-1`):** `--export-pack` vaqtida Godot CSV importeri `EXPORT_RESOURCE_MANIFEST.csv` uchun diskda `9` ta `.translation` (`932,247 B`) va `EXPORT_RESOURCE_MANIFEST.csv.import` (`231`-`.import`) yaratgan; `exclude_filter="*.translation, EXPORT_*"` ularni `.pck` ga kiritmadi va sinovdan keyin source katalogdan tozalanib aniq `230` `.import` holati tiklandi.
- **`--export-pack "Android Debug ARM64"` (`_temp_check_921.pck`, sinovdan so‘ng o‘chirilgan):**
  - `EXPORT_PACK_EXIT=0`, `EXPORT_PACK_WARN_ERR_COUNT=0`.
  - **`TEMP_PCK_BYTES = 10,167,036 B` (`9.70 MiB`), `file_count = 644`** (`8.5.5`/`9.1` dagi `10,165,276 B` ga nisbatan `+1,760 B` o‘sish `9.1` da [THIRD_PARTY_NOTICES.txt](licenses/THIRD_PARTY_NOTICES.txt) ga qo‘shilgan AndroidX/Kotlin shablon eslatmalari hisobiga).
  - Tarkib: `149` `.ctex` (`148` PNG + `icon.svg`), `78` `.sample`, `3` `.oggvorbisstr`, `46` `.gd`, `35` `.tscn`, `7` `.tres`, `1` `.gdshader`, `3` `licenses/*.txt`; `bad_md=0`, `bad_trans=0`, `bad_exp=0`, `bad_git_ks=0`, `bad_ps_py=0`.
  - Litsenziya SHA-256 (PCK vs Disk 100% mos):
    - `GODOT_LICENSE.txt` (`1,149 B`): `B0435E3B...`
    - `CC_BY_4_0.txt` (`14,262 B`): `C26DB556...`
    - `THIRD_PARTY_NOTICES.txt` (`93,664 B`): `DE2B7D34...`
  - Standalone runtime (`--main-pack`): `STANDALONE_RUNTIME_EXIT=0`, `pass=33`, `sfx_resolved=60`, `fail=0`, `orphans=0`.
- **Regressiya & Benchmarklar (`Godot 4.7.2 Standard`):**
  - **`verify_android_export_configuration_921.gd`:** `14/14` guruh, **`105/105` assert PASS**, `0` orphan.
  - **`30/30` regressiya skripti `PASS` (`0` fail)** (`848`, `854`, `855`, `911` dagi pre-9.2 `export_presets.cfg` manfiy tekshiruvlari maxfiy kalit sizdirmaslikni tekshiruvchi shartga asosli yangilandi).
  - **`35/35` sahna `PASS` (`orphans=0`)**, **`24/24` mobil benchmark `PASS`**, **`50/50` + `300/300` Safe Area `PASS`**.
