# ANDROID_APK_VERIFICATION_REPORT.md — Haqiqiy Debug APK Texnik & Xavfsizlik Verifikatsiyasi (9.4)

**APK:** `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.0_arm64_debug.apk`  
**SHA-256:** `A05DC3256B3F29A23ED49D0C09BF2042C7BA4D1D057EAD23F36E4B346EE4AEC9`  
**Avtomatik Verifikatsiya (`verify_first_debug_apk_941.ps1`):** **`14/14` guruh / `49/49` assertion `PASS`**

---

## 1. Signature Verification (`apksigner verify`)
- **Exit Code:** `0` (`Verifies`)
- **Signing Schemes:** **v2 = `true`**, **v3 = `true`** (`v1/v3.1/v4 = false`)
- **Signer #1 Certificate DN:** `CN=Android Debug, O=Android, C=US` (`RSA 2048`)
- **Cert SHA-256 Digest:** `cf316e0ca59479569846e39b3c33ca3bec9d5bd92ed9d705d15c7e80d18e9e84` — `C:\Users\Abduqodir\AppData\Roaming\Godot\keystores\debug.keystore` bilan 100% mos.

---

## 2. Android Manifest & Badging (`aapt2 dump`)
- **Package ID:** `com.oripov.cyberrunner` (`versionCode='1'`, `versionName='1.0.0'`)
- **Application Label:** `CYBER RUNNER`
- **Effective SDKs:** `minSdkVersion='24'` (Android 7.0), `targetSdkVersion='36'`, `compileSdkVersion='36'`
- **Main Activity / Launcher:** `com.godot.game.GodotApp` (`android:exported=false`) + `com.godot.game.GodotAppLauncher` (`MAIN` / `LAUNCHER` / `DEFAULT`, `exported=true`)
- **Screen Orientation:** `android:screenOrientation=11` (`SCREEN_ORIENTATION_USER_LANDSCAPE` = Sensor Landscape)
- **Flags:** `application-isGame` (`android:isGame=true`), `application-debuggable` (`android:debuggable=true`), `profileable enabled=true shell=true`, `allowBackup=false`, `uses-gl-es='0x30000'` (`OpenGL ES 3.0`)
- **Permissions (`aapt2 dump permissions`):** **`0` ta `<uses-permission>`** (hech qanday xavfli/ortiqcha ruxsat yo‘q; `ProfileInstallReceiver` ichidagi `android.permission.DUMP` esa receiver kirish himoyasidir).
- **Native Code ABI:** Faqat `'arm64-v8a'`.

---

## 3. Native ARM64 Libraries, ZIP & 16 KB ELF Alignment
- **`lib/` Tarkibi:** Faqat `2` ta ARM64 kutubxonasi:
  - `lib/arm64-v8a/libc++_shared.so` (`454,850 B` comp / `1,374,336 B` uncomp)
  - `lib/arm64-v8a/libgodot_android.so` (`25,465,279 B` comp / `76,181,608 B` uncomp)
  - `armeabi-v7a = 0`, `x86 = 0`, `x86_64 = 0`.
- **ZIP Alignment (`zipalign -c -P 16 -v 4` & `-c -v 4`):** **`EXIT=0` (`Verification succesful`)**.
- **NDK `llvm-readelf` ELF `PT_LOAD` Alignment:**
  - `libc++_shared.so` (`3` ta `LOAD` segment): `0x4000, 0x4000, 0x4000` (**`16 KB` mos**)
  - `libgodot_android.so` (`3` ta `LOAD` segment): `0x4000, 0x4000, 0x4000` (**`16 KB` mos**)

---

## 4. APK Ichidagi Resurslar, Brending, Litsenziya & Excluded Nazorati
- **Gameplay & Engine Resurslari:**
  - `149` gameplay/icon `.ctex` (`148` gameplay PNG + `icon.svg`) + `5` brending `.ctex` (jami `154` `.ctex`), `148` gameplay `.png.import` + `5` brending `.png.import`.
  - `78` `.sample` (`78` Kenney WAV), `3` `.oggvorbisstr` (`3` DavidKBD OGG).
  - `46` compiled `.gdc` + `46` `.gd.remap`, `35` compiled sahna + `35` `.tscn.remap`, `7` `.tres` (compiled/`remap`), `1` `.gdshader`, `project.binary`, `assets.sparsepck`.
- **Android Brending Resurslari:** `res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/` va `res/mipmap/` ostida `6×` `icon.webp`, `6×` `icon_foreground.webp`, `6×` `icon_background.webp`, `6×` **`icon_monochrome.webp`**, `res/mipmap-anydpi-v26/icon.xml`, `res/drawable/splash_icon.webp`, hamda `assets/assets/branding/app_icon.png` va `boot_splash.png`. *(Haqiqiy telefon launcher & cold-boot splash ko‘rigi `PENDING 9.5`).*
- **Runtime Litsenziyalar (`assets/licenses/` — SHA-256 100% disk bilan mos):**
  - `GODOT_LICENSE.txt` (`1,149 B`, `B0435E3B...`)
  - `CC_BY_4_0.txt` (`14,262 B`, `C26DB556...`)
  - `THIRD_PARTY_NOTICES.txt` (`93,664 B`, `DE2B7D34...` — Standard Android shablon eslatmalari bilan)
- **Excluded Fayllar (`0` leak):** `*.md=0`, `EXPORT_*=0`, `*.translation=0`, `.git*=0`, `app_icon_master.svg=0`, `*.keystore`/`credentials=0`, `*.ps1`/`*.py`/`verify_*`/`probe_*=0`, `settings.cfg`/`progress.cfg=0`, `Snake=0`.
