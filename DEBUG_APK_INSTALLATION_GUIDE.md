# DEBUG_APK_INSTALLATION_GUIDE.md — 9.5 Real Android Qurilmaga O‘rnatish Qo‘llanmasi

**APK Fayl:** `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.0_arm64_debug.apk` (`37.07 MiB`, `com.oripov.cyberrunner`)  
**Eslatma:** **9.4 bosqichda APK telefonga avtomatik o‘rnatilmadi** (`adb devices -l`: `NO_DEVICE_CONNECTED`). O‘rnatish va sinov **`9.5-BOSQICH`** da bajariladi.

---

## 1. Qurilma Minimal Talablari
- **OS:** Android `7.0` (API `24`) yoki yangiroq (Target SDK `36`).
- **CPU Arxitekturasi:** **`arm64-v8a` (64-bit ARM)** majburiy (`armeabi-v7a`, `x86` qo‘llab-quvvatlanmaydi).
- **Grafika:** `OpenGL ES 3.0` (`gl_compatibility`).
- **Orientatsiya:** Landscape (`Sensor Landscape`).
- **Ruxsatlar:** Offline o‘yin — qo‘shimcha maxsus ruxsat so‘ramaydi.

---

## 2. USB Debug (ADB) Orqali O‘rnatish (9.5 Uchun)
1. Android telefonda **Developer Options -> USB Debugging** ni yoqing va USB kabel orqali ulang.
2. Qurilma ulanishini va ARM64 ABI ni tekshiring:
   ```powershell
   D:\DevelopmentTools\Android\Sdk\platform-tools\adb.exe devices -l
   D:\DevelopmentTools\Android\Sdk\platform-tools\adb.exe shell getprop ro.product.cpu.abilist
   ```
3. Debug APK ni o‘rnating:
   ```powershell
   D:\DevelopmentTools\Android\Sdk\platform-tools\adb.exe install -r "D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.0_arm64_debug.apk"
   ```
4. O‘yinni ishga tushirish va `logcat` kuzatish:
   ```powershell
   D:\DevelopmentTools\Android\Sdk\platform-tools\adb.exe shell am start -n com.oripov.cyberrunner/com.godot.game.GodotAppLauncher
   D:\DevelopmentTools\Android\Sdk\platform-tools\adb.exe logcat -s godot:*
   ```

---

## 3. Qo‘lda APK O‘rnatish (USB Siz)
`CYBER_RUNNER_v1.0.0_arm64_debug.apk` faylini telefonga ko‘chirib, Fayl menejeri orqali oching va *Install unknown apps* ruxsatini bering. **Bu Debug keystore bilan imzolangan test APK (`NOT FOR PLAY STORE`).**
