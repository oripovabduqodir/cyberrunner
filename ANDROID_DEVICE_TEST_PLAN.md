# ANDROID_DEVICE_TEST_PLAN.md — 9-Bosqich Real Android Qurilmalarda Sinov Rejasi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Maqsadli Preset & APK (`9.7`):** `Android Release ARM64` (`com.oripov.cyberrunner`, `versionName="1.0.1"`, `versionCode=3`, `arm64-v8a`, `use_gradle_build=false`, `edge_to_edge=true`, `immersive_mode=true`, **`CYBER_RUNNER_v1.0.1_arm64_release.apk` [`37,058,425 B` / `35.34 MiB`, `BUILT & VERIFIED`]** -> [RELEASE_INSTALLATION_GUIDE.md](RELEASE_INSTALLATION_GUIDE.md); Debug `v1.0.1` foydalanuvchi amaliy Redmi Note 11 sinovi tasdiqlangan)  
**Holat:** **`PENDING` (Release APK & Instrumental `v1.0.1` FPS/PSS/Thermal o‘lchovlari)** *(Redmi Note 11 da Debug `v1.0.1` UX/lokalizatsiya foydalanuvchi tomonidan amalda tasdiqlangan; `v1.0.1` bo‘yicha instrumental FPS/PSS/thermal hamda Release APK ning real telefonga o‘rnatish/ishga tushirish tekshiruvi `PENDING`).*

---

## 1. Maqsadli Qurilma Sinfi Matritsasi
> **Muhim metodologik qoida:** Qurilma unumdorligi **faqat RAM hajmi** (`2 GB` vs `8 GB`) bilan aniqlanmaydi; bir xil RAM li qurilmalarda SoC (CPU big.LITTLE yadrolari), GPU (Adreno/Mali/PowerVR fill-rate), ekran aniqligi (`1080p` vs `720p`) va termal dizayn FPS ni keskin farqlaydi.

| Sinf | Tipik Xususiyatlar (SoC / GPU / Ekran) | Sinov Qilinadigan Asosiy Profillar | Kutilayotgan Tekshiruv Fokuslari |
|---|---|---|---|
| **1. Low-End Android** | `2–3 GB RAM`, byudjet `A53/A55` CPU, kuchsiz Mali/Adreno GPU, `720p` | `LOW (30 FPS)` (asosiy), `MEDIUM (60 FPS)` (chegara) | `30 FPS` barqarorligi, xotira PSS bosimi, background/return da o‘yinni qayta yuklamaslik |
| **2. Mid-Range Android** | `4–6 GB RAM`, o‘rta darajali Snapdragon/Dimensity, `1080×2400` (`20:9` punch-hole) | `MEDIUM (60 FPS)`, `HIGH (60 FPS)` | `60 FPS` P95/P99 frame time, notch/Safe Area tugma qulayligi, `20` daqiqada termal tushish yo‘qligi |
| **3. High-End Android** | `8+ GB RAM`, flagman SoC, `1080p–1440p` `90/120 Hz` displey | `HIGH (60 FPS)` + `CUSTOM (Unlimited / 30)` | `120 Hz` ekranda `60 Hz` fizika va FPS limiter aniqligi, audio kechikish, uzoq sessiyada batareya |
| **4. Android Tablet** | `4:3` / `16:10` katta ekran (`1920×1200` / `2000×1200`), keng qo‘l yetishi | `MEDIUM (60 FPS)`, `HIGH (60 FPS)` | `Touch Scale (75–135%)` qulayligi, HUD elementlari nisbati va `Sensor Landscape` burilishi |

---

## 2. Har Bir Profil Uchun Unumdorlik va Termal Protokol (`PENDING DEVICE TEST`)
Har bir sinov qurilmada ekran yorqinligi bir xil darajada qulflanib quyidagi tartibda bajariladi:
1. **Warm-Up:** `5 daqiqa` uzluksiz harakat va jang (`Neon City` intro + birinchi dushmanlar).
2. **Asosiy Sessiya:** **`15–30 daqiqa`** to‘liq o‘yin (`Neon City` -> `Secret Laboratory` -> `Final Battle / OMEGA-X Phase 01–03`).
3. **Qayd Etiladigan Metrikalar:**
   - **Average FPS** (`LOW >= 29–30 FPS`, `MEDIUM/HIGH >= 57–60 FPS` maqsadli ko‘rsatkich).
   - **P95 va P99 Frame Time (`ms`)** hamda **Max Frame Spike** (Boss lazer, portlash, ko‘p snaryad paytida).
   - **Peak Android RAM / PSS (`adb shell dumpsys meminfo`)** va GL VRAM / texture yuklamasi.
   - **Thermal Throttling:** Korpus harorati va 20-daqiqadagi FPS pasayishi (%).
   - **Battery Drain (`%/soat`):** `LOW (30 FPS)` vs `HIGH (60 FPS)` solishtiruvi.
   - **Touch Responsiveness:** Barmoq bosishidan qahramon sakrashi / otishigacha bo‘lgan sezuvchanlik va `FIRE Drag-to-Aim` aniqligi.
   - **Audio Latency:** `PlasmaPistol` otish / `CyberBlade` zarbasi bilan tovush o‘rtasidagi kechikish va mixer chiqillashi (`crackling`) yo‘qligi (`78` WAV / `3` OGG).

---

## 3. Android OS Lifecycle, Safe Area va Kiritish Tekshiruvlari (`PENDING DEVICE TEST`)

| № | OS / Qurilma Ssenariysi | Kutilayotgan Natija | Holat |
|---|---|---|---|
| 1 | **`Home` tugmasi / Switcher** | O‘yin darhol `BACKGROUND_SUSPENDED` ga o‘tadi, audio to‘xtaydi, qaytganda `PauseMenu` ochiq turadi (Manual Resume) | `PENDING DEVICE TEST` |
| 2 | **`Recents` (So‘nggi ilovalar)** | Fokus yo‘qolganda avto-pauza, hitstop/shake `0` ga tushadi, stuck tugma bo‘lmaydi | `PENDING DEVICE TEST` |
| 3 | **Ekran qulfi (`Power Lock/Unlock`)** | Qulfda ovoz chiqmaydi (`10 FPS`), qulf ochilganda jang `PauseMenu` da kutadi | `PENDING DEVICE TEST` |
| 4 | **Kiruvchi qo‘ng‘iroq / Bildirishnoma** | Audio fokus va fokus yo‘qolishi bilan toza Pause va qo‘ng‘iroqdan keyin to‘g‘ri tiklanish | `PENDING DEVICE TEST` |
| 5 | **Android Back tugmasi / Gesture Navigation** | Gameplayda `PauseMenu`; menyularda orqaga qaytish; `MainMenu` da `ExitOverlay` (darhol chiqib ketmaydi) | `PENDING DEVICE TEST` |
| 6 | **Landscape Rotation (`Sensor Landscape`)** | `Landscape Left <-> Landscape Right` aylanishida `SafeMargin` yangilanadi, Portrait bloklanadi | `PENDING DEVICE TEST` |
| 7 | **Real Display Notch / Punch-Hole Cutout** | Chap va o‘ng burchak tugmalari (`Joystick`, `FIRE`, `PAUSE`, `TopLeft/RightPanel`) kesilmaydi | `PENDING DEVICE TEST` |
| 8 | **Multi-Touch (`Joystick + FIRE Drag + JUMP/DASH`)** | 3 barmoqli kombinatsiyada o‘g‘irlash, sakrash tushib qolishi yoki ghost drag bo‘lmaydi | `PENDING DEVICE TEST` |
| 9 | **OS Process Death & Cold Restart** | `user://progress.cfg` (`unlocked_level`, `best_score`, `game_completed`) va `user://settings.cfg` buzilmasdan tiklanadi | `PENDING DEVICE TEST` |
| 10 | **Launcher Icon, Adaptive Masks, Monochrome & Boot Splash (`9.3`)** | `"CYBER RUNNER"` nomi, `com.oripov.cyberrunner`, Adaptive circle/squircle/rounded maskalar, Android 13+ Monochrome themed icon va `#080B19` boot splash flickersiz ochiladi | `PENDING DEVICE TEST` |
