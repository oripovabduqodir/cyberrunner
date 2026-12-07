# ANDROID_TOOLCHAIN_PREPARATION.md — 9.1 Android Toolchain Holati (Yakunlandi)

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Holat:** **`9.1 TOOLCHAIN SETUP PASS / READY FOR 9.2`** *(Production `export_presets.cfg` va APK/AAB yaratilmadi — batafsil hisobot: [ANDROID_TOOLCHAIN_SETUP_REPORT.md](ANDROID_TOOLCHAIN_SETUP_REPORT.md) va [ANDROID_TOOLCHAIN_VERIFICATION.md](ANDROID_TOOLCHAIN_VERIFICATION.md)).*

---

## 1. Joriy Muhit Tekshiruvi (`9.1` yakuni)

| Komponent | O‘lchangan Holat | Izoh |
|---|---|---|
| **Godot Executable (Standard + Mono)** | `D:\DevelopmentTools\Godot\4.7.2-standard\Godot_v4.7.2-stable_win64_console.exe` (`4.7.2.stable.official.ed1daf0bf`) | Standard o‘rnatildi; Mono (`D:\Tizim\Gadot\...`) saqlandi |
| **Loyiha Tili / `.NET`** | `.cs = 0`, `.csproj = 0`, `.sln = 0` (`46` GDScript-only) | `[dotnet]` bo‘limi `project.godot` dan olib tashlandi; `29/29` skript Standardda `PASS` |
| **`ANDROID_HOME` / `ANDROID_SDK_ROOT`** | **`D:\DevelopmentTools\Android\Sdk`** (`2,625.36 MiB`) | `platform-tools 37.0.3`, `build-tools;35.0.1`, `platforms;android-35`, `cmdline-tools 22.0`, `cmake 3.10.2.4988404`, `ndk 28.1.13356709` |
| **`JAVA_HOME` / `java` / `javac` / `keytool`** | **`D:\DevelopmentTools\Java\jdk-17.0.21.1+2`** (`Temurin-17.0.21.1+2`) | `java`, `javac 17.0.21.1`, `keytool` ishlaydi (`User PATH` va `editor_settings-4.7.tres` sozlangan) |
| **`adb`** | **`D:\DevelopmentTools\Android\Sdk\platform-tools\adb.exe`** (`37.0.3`) | `adb devices -l` ishlaydi (`NO_DEVICE_CONNECTED`) |
| **Godot Export Templates (`4.7.2.stable`)** | **`%APPDATA%\Godot\export_templates\4.7.2.stable\`** (`35` fayl / `1,976.25 MiB`) | `android_debug.apk`, `android_release.apk`, `android_source.zip` mavjud & tasdiqlangan |
| **Production `export_presets.cfg`** | **`False`** (yaratilmagan — `9.2` ga qoldirildi) | `9.2` da BOM-siz UTF-8 da yaratiladi |

---

## 2. `9.1`–`9.3` Bosqichlar Uchun Tavsiya Etiladigan Ketma-Ketlik
1. **`9.1` Toolchain O‘rnatish:** Rasmiy Godot `4.7.2` talabiga mos OpenJDK 17, Android SDK (`Command-line Tools`, `Build-Tools`, `Platform-Tools` / `adb`) va Godot `4.7.2` (tavsiya: **Standard** `.cs=0` bo‘lgani uchun) Export Templates ni o‘rnatish; Editor Settings da SDK va JDK yo‘llarini ko‘rsatish. **Muhim:** Yangi tanlangan Godot `Standard` vs `Mono` build va export template ga mos ravishda `res://licenses/THIRD_PARTY_NOTICES.txt` engine komponentlari matnini `9.1`/`9.2` da qayta tekshirish zarur.
2. **`9.2` Eksport Konfiguratsiyasi:** `export_presets.cfg` da `arm64-v8a`, package ID, keystore (gitignored!), `export_filter=0`, `include_filter="licenses/*.txt"` va `*.translation, EXPORT_*` chiqarish filtrlarini qo‘llab Debug/Release APK & AAB yaratish.
3. **`9.3` Real Qurilma Sinovi:** [ANDROID_DEVICE_TEST_PLAN.md](ANDROID_DEVICE_TEST_PLAN.md) bo‘yicha haqiqiy Android telefonlarda FPS, termal, RAM, audio latency, Safe Area, lifecycle (`Home`/`Pause`/qo‘ng‘iroq) va saqlash sinovlarini bajarish.
