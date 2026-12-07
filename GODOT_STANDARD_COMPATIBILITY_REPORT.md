# GODOT_STANDARD_COMPATIBILITY_REPORT.md — Godot 4.7.2 Standard Moslik Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Eski Engine:** `Godot v4.7.2.stable.mono.official.ed1daf0bf` (saqlangan: `D:\Tizim\Gadot\...`)  
**Yangi Android Toolchain Engine:** `Godot v4.7.2.stable.official.ed1daf0bf` (Standard: `D:\DevelopmentTools\Godot\4.7.2-standard\`)

---

## 1. `.NET / C#` Audit va Minimal `project.godot` O‘zgarishi
- **Kod bazasi auditi:** `.cs = 0`, `.csproj = 0`, `.sln = 0` — barcha `46` skript sof **GDScript**.
- **`project.godot` holati:**
  - `config/features=PackedStringArray("4.7", "GL Compatibility")` — `"C#"` feature markeri yo‘q edi va saqlandi.
  - Eski `[dotnet]` bo‘limi (`project/assembly_name="cyberrunner"`) avval izolyatsiyalangan staging nusxasida (`CYBER_RUNNER_STD_STAGE_911_20261206_151926`) olib tashlab sinab ko‘rildi (`STAGE_CLEAN_IMPORT_EXIT=0`, `QA_838_SUMMARY passed=241 failed=0`), so‘ngra production [project.godot](project.godot) dan faqat shu `3` qatorlik `[dotnet]` metadatasi olib tashlandi. Boshqa hech qanday sozlama o‘zgartirilmadi.
  - Eski `project.godot` nusxasi `CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209\cyberrunner\project.godot` da saqlangan.

---

## 2. Standard Engine Import, Eksport Filtr va Runtime Mosligi
- **Fresh Import (`--headless --import`):** `STD_IMPORT_EXIT=0`, **`STD_IMPORT_WARN_OR_ERR_COUNT=0`** (avvalgi Mono konsolidagi `ERROR: .NET: Assemblies not found` xatosi butunlay yo‘qoldi), `461` `.imported` fayl.
- **Staging Android Preset `.pck` (`CYBER_RUNNER_STD_STAGE_911`):**
  - Godot `4.7.2` Standard `--export-pack "Android"` bilan `stage_911.pck` (`10,165,276 B`) yaratildi (`STD_EXPORT_PACK_EXIT=0`).
  - Standalone runtime (`CYBER_RUNNER_PCK_STANDALONE_911_test`): **`STANDALONE_STD_PCK_EXIT=0`**, `pass=33`, `sfx_resolved=60`, `fail=0`, `orphans=0`.
- **Android Template Litsenziya Mosligi (`Section 13`):**
  - `Engine.get_copyright_info()` Standard buildda `102` komponent qaytardi (`MISSING_IN_NOTICES=0`).
  - `android_debug.apk` / `android_release.apk` (`META-INF/*.version`, `kotlin/`) hamda `android_source.zip/config.gradle` tahliliga ko‘ra template ichida **0 ta Mono/.NET DLL** bo‘lib, **AndroidX** (`Fragment 1.8.6`, `Core SplashScreen 1.0.1`, `DocumentFile 1.1.0`, `Activity`, `Lifecycle` va b.) hamda **Kotlin (`2.1.21`)** (`Apache-2.0`) kutubxonalari mavjud — bular [licenses/THIRD_PARTY_NOTICES.txt](licenses/THIRD_PARTY_NOTICES.txt) ga qo‘shildi.

---

## 3. Regressiya, Sahnalar va Benchmark Natijalari (Godot Standard)
- **`verify_android_toolchain_911.gd`:** `5/5` guruh, **`47/47` PASS**, `0` orphan.
- **To‘liq `29`-Skript To‘plami (`run_all_911.ps1`):** **`29/29` PASS (`0` fail)** — `855` (`186/186`), `854` (`699/699`), `853` (`433/433`), `852` (`191/191`), `851` (`1003/1003`), `848` (`804/804`), `847` (`132/132`), `846` (`44/44`), `845` (`53/53`), `844` (`155/155`), `843` (`74/74`), `842`, `841`, `838` (`241/241`), `837–822`, `verify_omega_combat`, `verify_omega_x`, `probe_wm_close`.
- **`35` ta Sahna:** **`SCENES_35_SUMMARY total=35 pass=35 fail=0 orphans=0`**.
- **Mobil Benchmark & UI (`MOBILE24_911_EXIT=0`, `PROBE_UI_911_EXIT=0`):**
  - `probe_final_mobile_readiness_848.gd`: `MICRO_848_AIM=6.26 us`, `MICRO_848_PROJ=7.79 us`, `MICRO_848_AI=2.99 us`, `MICRO_848_AUDIO=0.391 ms / 1.987 us`, `orphans=0`.
  - `MATRIX_50` (`50/50`, `overlaps=0`, `oob=0`) & `MATRIX_300` (`300/300`, `overlaps=0`, `vp_oob=0`, `safe_oob=0`).
- **O‘zgarmagan Invariantlar:** `148` PNG, `78` WAV, `3` OGG, `46` `.gd`, `35` `.tscn`, `7` `.tres`, `1` `.gdshader`, `230` `.import`, `47` `.uid`, `5` autoload, `gl_compatibility`, `1280×720`, `Nearest`, `60 Hz` Physics, `Sensor Landscape (4)`.
