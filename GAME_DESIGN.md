# GAME_DESIGN.md — CYBER RUNNER

## 1. Umumiy Konsepsiya
- **O‘yin nomi:** CYBER RUNNER
- **Janr:** 2D Action Platformer
- **Grafik uslub:** Cyberpunk Pixel Art
- **Platformalar:** Android va Windows
- **Ekran o‘lchami:** 1280×720 (Landscape)
- **Renderer:** Compatibility (`gl_compatibility`)
- **Ranglar palitrasi:**
  - Asosiy fon: Qora / To‘q ko‘k-qora (`#0A0A12`)
  - Urg‘u ranglari: Neon ko‘k (`#00F0FF`), Binafsha (`#8A2BE2`), Pushti (`#FF007F`)

## 2. O‘yin Ssenariysi
2077-yilda futuristik megapolis to‘liq robotlar va avtonom mudofaa tizimlari nazoratiga o‘tgan. Shahar aholisi xavf ostida qolgan bir paytda, kibernetik jihatdan kuchaytirilgan bosh qahramon (Cyber Runner) robotlar qo‘shiniga qarshi kurashib, xavfli texnologik to‘siqlardan o‘tishi va shaharni boshqarayotgan **Markaziy Boshqaruv Tizimi**ni yo‘q qilishi kerak.

## 3. Darajalar Tuzilmasi
O‘yin uchta asosiy darajadan iborat ([LEVEL_DESIGN_REPORT.md](LEVEL_DESIGN_REPORT.md), [BOSS_FIGHT_REPORT.md](BOSS_FIGHT_REPORT.md), [GAME_FEEL_REPORT.md](GAME_FEEL_REPORT.md)):
1. **Neon City (`9,216 px`)** — Kiberpank shahar ko‘chalari, `8` ta One-Way ko‘prik, tomlar, patrul robotlar, Industrial hududda `ElectricTrap1` va `LaserTrap1`, `3` Checkpoint (`Easy–Medium`).
2. **Secret Laboratory (`10,880 px`)** — Yerosti laboratoriyasi (`12` dushman, `880 HP`), `One-Way` catwalklar, `3` ta to‘qnashuvsiz `MovingPlatform`, `Toxic`/`Laser`/`Electric` tuzoqlar hamda yopiq bulkhead koridorli `Keycard` + `SecurityDoor` tizimi (`Medium–Hard`).
3. **Final Battle (`4,960 px`)** — Minora kirish koridori (`One-Way` catwalklar, `MovingPlatform1`, `PreBossCheckpoint @ 3328`) va Markaziy AI Yadro Boss Arenasi (`OMEGA-X`, `One-Way ArenaCatwalk1/2`, adaptiv yelka Plasma, nishonga qulflanuvchi halol Laser, Frame-0 o‘lim tozalash va Retry anti-farming, `Hard`).

## 4. Asosiy O‘yin Mexanikalari (Joriy Holat)
- **Harakat:** Chap/o‘ngga yugurish (`300 px/s`), sakrash (`coyote time 0.12 s`, `jump buffering 0.18 s` Dash orqali saqlanadi, double jump), dash (`0.16 s` jangovar himoya i-frames bilan; jarlik va ekologik tuzoqlar istisnosiz zarar beradi) va yumshatilgan `0.12 s` zarba knockback nazorati.
- **Jang tizimi:** Energetik qurol (`PlasmaPistol`: `18` zarar, `0.25 s` interval, `72 Burst / 54.68 Sustained DPS`, `12/48` ammo, `1.2 s` reload sinxron animatsiyali, checkpoint retry da `12/24` va Boss `12/48`) va yaqin masofa zarbasi (`CyberBlade`: `45` zarar, `0.45 s` cooldown, `100 DPS`, ko‘p dushmanga va devor LOS himoyasiga ega; bir vaqtning o‘zida `FIRE+SLASH` da ustuvorlik arbitraji).
- **Dushmanlar:** Patrul robotlar (`120°` FOV / `60 px` orqa sezish, windup/recovery), og‘ir Elite robotlar (`140°` FOV / `80 px`, `0.38 s` hyper-armor ogohlantirish va `0.75 s` stun-lock himoyasi), uchuvchi dronlar (`180..260 px` masofa saqlash va off-screen `Camera2D` / `±280 px` himoyasi), himoya minoralari (`0.60 s` lazer ogohlantirish + real-vaqt LOS tekshiruvi), umumiy `SEARCH -> RETURN` xotira tizimi, Checkpoint Retry da tirik dushman tiklanishi va Yakuniy Boss (`OMEGA-X`).
- **To‘siqlar:** Lazer nurlari, elektr tuzoqlar, toksik suyuqlik va harakatlanuvchi platformalar.
- **Boshqaruv:**
  - **Windows:** Klaviatura (WASD / Strelkalar, Space, Shift, J/K yoki Sichqoncha) va Gamepad (`Bottom-Center BossHUD` bilan).
  - **Android / Mobile (`8.4.6`):** `Sensor Landscape` (`window/handheld/orientation=4`), `MobileInputManager` orqali barcha HUD/menyu/overlaylar uchun Safe Area koordinata konvertatsiyasi, Virtual Joystick (pastki-chapda scaled transform, `deadzone=0.2`), `75–135%` `effective_touch_scale` moslashuvi, `FIRE` Drag-to-Aim (`10 px` deadzone, `52 px` max radius) va yuqori-markaziy `BossHUD` (`4:3`–`21:9` moslashuvchan, [MOBILE_UI_ADAPTATION_REPORT.md](MOBILE_UI_ADAPTATION_REPORT.md)).

## 5. Vizual, Game Feel va Audio Yo‘nalish
- **Vizual:** Aniq piksel grafika (`Nearest` filtrlash), parallax fon qatlamlari, neon rangli zarracha effektlari (sparks, dash trail) va `Low`/`Medium`/`High` VFX sifat darajalari.
- **Game Feel va Qulaylik (`8.3.7`):** `GameFeelManager` orqali yengil hitstop (`0.025–0.060 s`, `<= 0.065 s` shipi bilan), markazlashgan camera shake (`<= 10.0 px`), sifatga mos Dash afterimage ghostlari (`0/3/5`), sakrash/qadam/yerga qo‘nish changi, dushman va Boss zarba uchqunlari, shuningdek Sozlamalar menyusida `Camera Shake` va `Reduced Flash` alohida nazoratlari.
- **Audio:** Synthwave / Cyberpunk uslubidagi fon musiqasi (`3` OGG), lazer va zarba ovozlari (`78` WAV), hamda toza `AudioManager` chiqish va background suspend boshqaruvi (`8.2.5–8.2.7 DEFERRED`).
- **Mobil Lifecycle va Performance Profillar (`8.4.7`):** `MobileInputManager` (`AppLifecycleState`) orqali Android/Focus avto-pauza (`PauseMenu` + Manual Resume), touch cancellation, `-6 dB` oddiy Pause vs to‘liq background `AudioManager` suspend, Hitstop/CameraShake tiklanishi, Android Back (`quit_on_go_back=false`) va [`settings_manager.gd`](scripts/autoload/settings_manager.gd)/[`settings_menu.gd`](scripts/ui/settings_menu.gd) da **`LOW` (`30 FPS`), `MEDIUM` (`60 FPS`), `HIGH` (`60 FPS`), `CUSTOM`** profillari (`60 Hz` Physics saqlangan, [MOBILE_LIFECYCLE_REPORT.md](MOBILE_LIFECYCLE_REPORT.md)).
- **Progress va QA (`8.3.8 / 8.4.7 / 8.4.8`):** `LevelProgressManager` `unlocked_level`, `game_completed` (`SECTOR // 03  [COMPLETED]`) va `best_score` holatlarini atomik saqlaydi, Boss Retry da chaqirilgan dron ballari farmingini cheklaydi, va `8.4.8` yakuniy tayyorlik testlarida `20` QA guruhi (`834/834`), `23/23` regressiya skripti, `35/35` sahna, `24/24` mobil benchmark hamda `50/50` + `300/300` Safe Area matritsalari `0` leak bilan tasdiqlangan ([FINAL_MOBILE_READINESS_REPORT.md](FINAL_MOBILE_READINESS_REPORT.md), [ANDROID_EXPORT_READINESS.md](ANDROID_EXPORT_READINESS.md)).
