# FINAL_TEST_REPORT.md — Yakuniy Test va Verifikatsiya Hisoboti (`v1.0.1`)

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Sana:** `2026-12-07`

---

## 1. Avtomatik Testlar va APK Verifikatsiyasi (`100% PASS`)

| Tekshiruv To‘plami | Natija | Tafsilotlar |
|---|---|---|
| **Release APK Auditi (`verify_release_apk_971.ps1`)** | **`41/41 PASS`** | `CYBER_RUNNER_v1.0.1_arm64_release.apk` (`37,058,425 B` / `35.34 MiB`), `SHA-256: 002AC77D...`, `746` entry (`0` CRC fail), `apksigner v2+v3` (`6e0b563a...`), `aapt2` (`debuggable=false`, `profileable`, `0` permission, `versionCode=3`, `minSdk=24`, `targetSdk=36`, `arm64-v8a`), `zipalign -P 16` + `16 KB` ELF `PT_LOAD`, `3/3` litsenziya `SHA-256`, `missing_in_release=0`, `unwanted=0` |
| **Godot Regressiya Suite (`run_all_961.ps1`)** | **`32/32 PASS`** | Jami `33/33` asosiy verifikatsiya skripti (`32` `.gd` + `verify_release_apk_971.ps1`) muvaffaqiyatli |
| **Mobil UX & O‘zbek Lokalizatsiyasi (`961`)** | **`42/42 PASS`** | `188×188` joystick, `hit_margin`, action tugmalar, `touch_scale=1.15`, o‘zbekcha UI, `0` orphan |
| **Sahnalar Yuklanish Tekshiruvi** | **`35/35 PASS`** | Barcha sahnalar xatosiz yuklanadi, `orphans = 0` |
| **Mobil Unumdorlik Benchmark (`MOBILE24`)** | **`24/24 PASS`** | `MOBILE24_961_EXIT=0` (barcha profil & sahna kombinasiyalari) |
| **Responsive & Safe Area UI Matritsalari** | **`50/50` + `300/300 PASS`** | `overlaps = 0`, `oob = 0`, `vp_oob = 0`, `safe_oob = 0` (`16:9`, `20:9`, `4:3`, `21:9`, punch-hole simulyatsiyasi) |
| **OpenGL Vizual Render (`961` + `1051`)** | **`PASS` (`EXIT=0`)** | `6` ta `20:9` UX/UI kadr + `4` ta qo‘shimcha daraja/boss/`G‘alaba` kadr ko‘zdan kechirildi (`0` clipping/overlap) |
| **Hujjatlar Keyingi `854`/`855` Qayta Tekshiruvi** | **`709/709` + `186/186 PASS`** | `EXPORT_RESOURCE_MANIFEST.csv` yangilangandan so‘ng `EXIT_854=0` va `EXIT_855=0` |

---

## 2. Haqiqiy Android Qurilma (`Xiaomi Redmi Note 11`) Sinov Holati

| Build / Versiya | Holat | Haqiqiy Dalillar / Natija |
|---|---|---|
| **Debug `v1.0.0` (`versionCode=1`) — `9.5`** | **`COMPLETED (Measured)`** | Redmi Note 11 (`2201117TG`, Android 13, `2400×1080`, `Adreno 610`), Cold startup `3,647 ms` / `1,436 ms`, `PSS ~247 MB`; eski tugmalar kichikligi sabab `9.6` tuzatildi |
| **Debug `v1.0.1` (`versionCode=2`) — `9.6.1`** | **`PARTIAL PASS` (Foydalanuvchi Amaliy Sinovi)** | Qurilmada o‘rnatilgan (`2026-12-07 20:21`), foydalanuvchi amalda o‘ynab barcha funksiyalar joyida ekanligini tasdiqladi va haqiqiy progress saqlandi (`progress.cfg`: `unlocked_level=2`, `best_score=1900`, `66 B` xavfsiz read-only zaxiralandi). **`v1.0.1` instrumental FPS/PSS/thermal o‘lchovlari `PENDING`** |
| **Release `v1.0.1` (`versionCode=3`) — `9.7` / `10.1`** | **`PENDING`** | Debug (`1051396e`) dan Release (`6e0b563a`) ga o‘tishda sertifikat farqi sababli avtomatik `uninstall` qilinmadi; foydalanuvchi qo‘lda o‘rnatib tekshirishi kutilmoqda ([RELEASE_INSTALLATION_GUIDE.md](RELEASE_INSTALLATION_GUIDE.md)) |
