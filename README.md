# CYBER RUNNER — THE LAST RESISTANCE

![CYBER RUNNER Asosiy Menyu — Desktop OpenGL v1.0.1](screenshots/desktop/03_main_menu_uz.png)

> **Janr:** 2D Action Platformer (Cyberpunk Pixel Art)  
> **Platformalar:** Android (`ARM64-v8a`, `Android 7.0+`) va Windows (`Desktop`)  
> **Versiya:** `v1.0.1` (`Release versionCode=3` | `Package ID: com.oripov.cyberrunner`)  
> **Dvigatel:** `Godot Engine 4.7.2` Standard (`GL Compatibility`)

---

## 1. O‘yin haqida

**CYBER RUNNER — THE LAST RESISTANCE** — o‘zbek tilidagi to‘liq interfeysga ega, kiberpank piksel-art uslubida yaratilgan 2D jangovar platformer. O‘yinchi futuristik shahar tomlari, yerosti maxfiy laboratoriyasi va markaziy AI minorasi bo‘ylab dushman robotlar qo‘shiniga qarshi jang qiladi hamda yakuniy boss **OMEGA-X** bilan to‘qnashadi.

---

## 2. 2077-yil voqealari va syujet

2077-yilda megapolis to‘liq avtonom robotlar va markaziy sun’iy intellekt tizimi nazoratiga o‘tgan. Shahar himoya tarmoqlari aholiga qarshi ishlay boshlagan bir paytda, kibernetik kuchaytirilgan jangchi — **Cyber Runner** qarshilik harakatining so‘nggi umidi sifatida Neon Shahar ko‘chalaridan Maxfiy Laboratoriya orqali Markaziy Boshqaruv Minorasiga yo‘l oladi. Maqsad — himoya tizimini boshqarayotgan **OMEGA-X** markaziy qo‘riqchisini yo‘q qilish.

---

## 3. Asosiy gameplay mexanikasi

- **Harakat (`60 Hz` fizika):** Chap/o‘ngga yugurish (`300 px/s`), `Coyote Time` (`0.12 s`), `Jump Buffer` (`0.18 s`), ikki marta sakrash (`Double Jump`) va jangovar himoyali `Dash` (`TEZLAN`, `0.16 s` i-frames; jarlik va ekologik tuzoqlar istisno).
- **Qurollar:**
  - **`PLAZMA TO‘PPONCHA` (`PlasmaPistol`):** `18` zarar, `12/48` o‘q sig‘imi, `1.2 s` qayta o‘qlash, Object Pooling snaryadlari, `360°` nishon (`Mouse` / mobil `Drag-to-Aim`).
  - **`CyberBlade` (Yaqin zarba):** `45` zarar, `0.45 s` interval (`100 DPS`), devor orqasidan urishni to‘suvchi Line-of-Sight himoyasi.
- **Dushmanlar:** `PatrolRobot` (`60 HP`), `AttackDrone` (`40 HP`), `SecurityTurret` (`80 HP`) va og‘ir zirhli `EliteRobot` (`120 HP`, hyper-armor).
- **Pickuplar va Progress:** Sog‘liq (`HP`), energiya (`EN`), o‘q-dori qutilari, `Chekpoint` tiklanishi, `Kalit Karta` (`Keycard`) va atomik saqlanuvchi progress (`user://progress.cfg`).

---

## 4. Uchta daraja tavsifi

| Daraja | Uzunlik | Asosiy Xususiyatlar | Skrinshot (Desktop OpenGL `v1.0.1`) |
|---|---|---|---|
| **1-DARAJA — NEON SHAHAR** | `9,216 px` | 5 hudud, One-Way ko‘priklar, tomlar, patrul robotlar va dronlar, elektr/lazer tuzoqlar, `3` Chekpoint | ![Neon Shahar](screenshots/desktop/06_neon_city_mobile_uz.png) |
| **2-DARAJA — MAXFIY LABORATORIYA** | `10,880 px` | 6 hudud, `12` dushman (`EliteRobot` bilan), harakatlanuvchi platformalar, toksik suyuqlik va **`Kalit Karta` -> Xavfsizlik Eshigi** | ![Maxfiy Laboratoriya](screenshots/desktop/07_secret_laboratory_uz.png) |
| **3-DARAJA — SO‘NGGI JANG** | `4,960 px` | Minora kirish koridori, pre-boss chekpointi va yopiq **OMEGA-X** jang arenasi | ![So‘nggi Jang](screenshots/desktop/08_final_battle_corridor_uz.png) |

---

## 5. OMEGA-X boss jangi

![OMEGA-X Boss Jangi](screenshots/desktop/09_omega_x_boss_uz.png)

- **`OMEGA-X // MARKAZIY AI QO‘RIQCHI`** — `1000 HP`, `3` jangovar faza va maxsus kiberpank shader (`omega_x_cyber.gdshader`):
  1. **`1-FAZA — HIMOYA REJIMI`** (Cyan): yelka plazma otishmalari va halol nishonga qulflanuvchi lazer hujumi.
  2. **`2-FAZA — HUJUM REJIMI`** (Magenta-Qizil): tezlashgan plazma to‘lqinlar va droni yordamga chaqirish.
  3. **`3-FAZA — ORTIQCHA YUKLAMA`** (Olovrang-Qizil): yerga kuchli zarba (`Ground Slam`), intensiv lazer va yuqori bosim.
- **G‘alaba (`G‘ALABA — O‘YIN YAKUNLANDI`):** Boss mag‘lub bo‘lishi bilan chaqirilgan dronlar va snaryadlar darhol tozalanadi hamda umumiy ball ko‘rsatiladi.

![G‘alaba Ekrani](screenshots/desktop/10_victory_galaba_uz.png)

---

## 6. Mobil boshqaruv (`Android`)

- **`VirtualJoystick` (`188×188 px`):** `max_radius = 74 px`, `deadzone = 0.15`, kengaytirilgan `hit_margin = 20 px` tegish hududi.
- **Ergonomik Action tugmalari (`hit_margin = 8–10 px`):**
  - **`OTISH` (`104×104`)** — bosib otish + `Drag-to-Aim` (`360°` nishonga olish)
  - **`SAKRA` (`100×100`)** — sakrash va `Double Jump`
  - **`TEZLAN` (`88×88`)** — tezkor `Dash`
  - **`KESISH` (`88×88`)** — yaqin masofali qilich zarbasi
  - **`QAYTA` (`80×80`)** — plazma to‘pponchani qayta o‘qlash
  - **`PAUZA` (`76×72`)** — jangni to‘xtatish menyusi
- **Moslashuvchanlik:** `20:9` ekran, punch-hole Safe Area (`DisplayServer.get_display_safe_area()`), `Sensor Landscape`, multi-touch va Sozlamalar menyusida **`75%–135%` Touch Scale** (standart: **`115%`**) hamda ixtiyoriy **`Auto Aim`**.

---

## 7. Kompyuter boshqaruvi (`Windows`)

| Amal | Tugma / Boshqaruv |
|---|---|
| Chapga / O‘ngga yurish | `A` / `D` yoki `←` / `→` |
| Sakrash / Ikki marta sakrash | `Space` |
| Dash (`Tezlanish`) | `Shift` |
| Otish & 360° Nishon | Sichqoncha chap tugmasi (`LMB`) yoki `J` + kursor |
| Qilich zarbasi (`CyberBlade`) | Sichqoncha o‘ng tugmasi (`RMB`) yoki `K` |
| Qayta o‘qlash (`Reload`) | `R` yoki `F` |
| Pauza / Darhol Qayta Boshlash | `P` (Pauza) / `F6` (Qayta boshlash) |

---

## 8. Grafik va audio tizimi

- **Grafika:** `148` ta faol piksel-art gameplay PNG (`Nearest` filtrlash, `Lossless`) + `5` ta original Cyborg Helmet brending PNG + `1` ta fragment shader (`omega_x_cyber.gdshader`).
- **Audio:** `78` ta `44.1 kHz` mono PCM WAV (`100%` Kenney `CC0 1.0`) hamda `3` ta synthwave soundtrack OGG (`DavidKBD`, `CC BY 4.0`). `AudioServer` `Master`, `Music`, `SFX` buslari va background pauzada ovozni to‘xtatish boshqaruvi mavjud.
- **Game Feel & Qo‘shimcha:** `GameFeelManager` hitstop (`0.025–0.060 s`), camera shake va `Sozlamalar` da `Kamera silkinishi` / `Yorqinlikni kamaytirish` (`Reduced Flash`) opsiylari.

---

## 9. Texnologiyalar

- **Engine:** `Godot Engine v4.7.2.stable.official` (Standard, GDScript-only: `46` skript, `35` sahna, `5` Autoload, `0` C#/.NET).
- **Renderer:** `GL Compatibility` (`OpenGL ES 3.0` / `OpenGL 3.3`), `1280×720` (`canvas_items` / `expand`).
- **Android Toolchain:** OpenJDK `17.0.21.1`, Android SDK `Platform 35`, `Build-Tools 35.0.1`, `Platform-Tools 37.0.3`, `NDK 28.1.13356709`, `16 KB` sahifa alignment (`zipalign -P 16`).

---

## 10. Minimal tizim talablari

| Platforma | Minimal Talablar |
|---|---|
| **Android** | Android `7.0+` (`minSdk=24`, `targetSdk=36`), **64-bit `ARM64-v8a`** protsessor, OpenGL ES `3.0`, ~`100 MB` bo‘sh joy, `0` qo‘shimcha ruxsat (`Offline`) |
| **Windows** | Windows `10/11` (`64-bit`), OpenGL `3.3+` qo‘llovchi GPU, Godot `4.7.2` Standard (loyihadan ishga tushirish uchun) |

---

## 11. APK o‘rnatish yo‘riqnomasi

Yakuniy foydalanuvchilar uchun tayyor imzolangan Release APK: **`CYBER_RUNNER_v1.0.1_arm64_release.apk`** (`37,058,425 B` / `37.06 MB` / `35.34 MiB`, `SHA-256: 002AC77D92E78523D5CA57F6BFECD62B0C71AF0F166897A28BA84BF45CF91004`).

- **GitHub Releases Yuklab Olish (`v1.0.1`):**
  - Release sahifasi: `https://github.com/oripovabduqodir/cyberrunner/releases/tag/v1.0.1`
  - APK fayli: `https://github.com/oripovabduqodir/cyberrunner/releases/download/v1.0.1/CYBER_RUNNER_v1.0.1_arm64_release.apk`
- Agar telefonda avvalgi **Debug** versiya (`v1.0.0` yoki `v1.0.1`) o‘rnatilgan bo‘lsa, sertifikat farqi sababli avval eski Debug ilovani qo‘lda **Uninstall** qiling (xohlasangiz [RELEASE_INSTALLATION_GUIDE.md](RELEASE_INSTALLATION_GUIDE.md) bo‘yicha oldindan `progress.cfg` zaxira oling), so‘ng Release APK ni o‘rnating.
- **Batafsil qadamlar:** [RELEASE_INSTALLATION_GUIDE.md](RELEASE_INSTALLATION_GUIDE.md) va [USER_GUIDE_UZ.md](USER_GUIDE_UZ.md).

---

## 12. Godot orqali loyihani ochish va Tashqi Resurslarni O‘rnatish

1. **Godot `4.7.2` Standard** versiyasini o‘rnating (`Mono/.NET` shart emas).
2. `project.godot` faylini Godot Project Manager orqali import qiling.
3. **Public Source Clone Uchun CraftPix Resurslarini Rasmiy Manbadan Yuklash (MAJBURIY — Godot loyihasini to‘liq yig‘ish uchun):**
   *CraftPix Free License* (`https://craftpix.net/file-licenses/`) xom PNG/sprite fayllarini ochiq GitHub repozitoriyasida tarqatishga ruxsat bermagani uchun, ushbu ochiq source repoda faqat kodlar, sahnalar, `CC0` (Kenney, Ansimuz), `CC BY 4.0` (DavidKBD, chierit) va original brending/skrinshotlar saqlanadi (`57` ta CraftPix PNG va ulardan hosil qilingan `neon_city_atlas.png` chiqarilgan).  
   *(Eslatma: tayyor Android APK ni telefonga o‘rnatish uchun hech narsa yuklash shart emas — u `Releases` dan to‘g‘ridan-to‘g‘ri ishlaydi. Godot’da to‘liq sahnani ochish uchun esa quyidagi `6` ta bepul paketni **rasmiy CraftPix saytidan** yuklab, ko‘rsatilgan manzillarga joylashtiring:)*

   | № | Rasmiy CraftPix Paketi va Havolasi | Talab Qilinadigan Fayllar | Loyihadagi Joylashuv Manzili |
   |---|---|---|---|
   | 1 | [Free 3 Cyberpunk Characters Pixel Art](https://craftpix.net/freebies/free-3-cyberpunk-characters-pixel-art/) | `Cyborg_idle.png`, `Cyborg_run.png`, `Cyborg_jump.png`, `Cyborg_doublejump.png`, `Cyborg_run_attack.png`, `Cyborg_attack1.png`, `Cyborg_punch.png`, `Cyborg_hurt.png`, `Cyborg_death.png` (`9` ta) | `assets/characters/cyborg/` |
   | 2 | [Free Guns for Cyberpunk Characters Pixel Art](https://craftpix.net/freebies/free-guns-for-cyberpunk-characters-pixel-art/) | `2 Guns/5_1.png` -> `plasma_pistol_gun.png`<br>`4 Shoot_effects/5_1.png` -> `plasma_muzzle_fx.png`<br>`5 Bullets/5_1.png` -> `plasma_bullet.png` | `assets/weapons/` |
   | 3 | [Free Industrial Zone Tileset Pixel Art](https://craftpix.net/freebies/free-industrial-zone-tileset-pixel-art/) | `IndustrialTile_02.png`, `55.png`, `56.png`, `57.png`, `74.png`, `75.png` (`assets/tilesets/neon_city/`); `2 Background/4.png` -> `industrial_silhouette.png` (`assets/backgrounds/neon_city/`); `Barrel1.png`, `Barrel2.png`, `Board1.png`, `Flag.png` (`assets/props/neon_city/`); `Screen1/2.png` -> `screen_1_sheet.png`, `screen_2_sheet.png`, `Entry.png` -> `entry_door_sheet.png`, `Card.png` -> `keycard_sheet.png`, `Transporter.png` -> `moving_platform_sheet.png` (`assets/props/secret_lab/`) | `assets/tilesets/neon_city/`, `assets/backgrounds/neon_city/`, `assets/props/neon_city/`, `assets/props/secret_lab/` |
   | 4 | [Power Station Free Tileset Pixel Art](https://craftpix.net/freebies/power-station-free-tileset-pixel-art/) | `2 Background/Night/1..5.png` -> `lab_night_1.png`..`lab_night_5.png` (`assets/backgrounds/secret_lab/`); `1 Tiles/Tileset.png` -> `power_station_tileset.png` (`assets/tilesets/secret_lab/`); `tube_1.png`, `tube_3.png`, `tube_4.png`, `emitter_panel.png`, `console_1.png`, `cable_bridge.png`, `bio_tank.png`, `reactor_unit.png` (`assets/props/secret_lab/`) | `assets/backgrounds/secret_lab/`, `assets/tilesets/secret_lab/`, `assets/props/secret_lab/` |
   | 5 | [Free Drones Pack Pixel Art](https://craftpix.net/freebies/free-drones-pack-pixel-art/) | `3/` (`Idle.png` -> `drone_idle.png`, `Fire1.png` -> `drone_fire.png`, `Death.png` -> `drone_death.png`) | `assets/enemies/drone_3/` |
   | 6 | [Free Sci-Fi Antagonists Pixel Character Pack](https://craftpix.net/freebies/free-sci-fi-antagonists-pixel-character-pack/) | `3/` (`Idle.png`, `Walk.png`, `Attack1.png`, `Hurt.png`, `Death.png`) -> `assets/enemies/patrol_robot_pack/`; `2/` (`Idle.png`, `Walk.png`, `Attack1.png`, `Special.png`, `Hurt.png`, `Death.png`) -> `assets/enemies/elite_robot_pack/` | `assets/enemies/patrol_robot_pack/`, `assets/enemies/elite_robot_pack/` |

   **Hosila Atlas (`assets/tilesets/neon_city_atlas.png`) ni Lokal Yaratish Tartibi:**
   *Free Industrial Zone Tileset* plitkalari `NeonCity` draw call larini kamaytirish uchun bitta `144×144` px (`4×4` katak, har bir katak `36×36`: `2 px` chetki bo‘shliq + `32×32` plitka + `2 px` bo‘shliq) RGBA8 PNG atlasiga birlashtirilgan (`GRAPHICS_OPTIMIZATION_REPORT.md` §4):
   - Qator `0` (`y=2`): `(0,0)` `IndustrialTile_04`, `(1,0)` `05`, `(2,0)` `06`, `(3,0)` `02`
   - Qator `1` (`y=38`): `(0,1)` `IndustrialTile_11`, `(1,1)` `55`, `(2,1)` `56`, `(3,1)` `57`
   - Qator `2` (`y=74`): `(0,2)` `IndustrialTile_74`, `(1,2)` `75`, `(2,2)` `79`, `(3,2)` `80`
   - Qator `3` (`y=110`): `(0,3)` `IndustrialTile_03`, `(1,3)` `Box1`, `(2,3)` `Fence1`
   Yuklab olingan `32×32` PNG larni shu koordinatalarda `144×144` shaffof rasmga joylab `assets/tilesets/neon_city_atlas.png` sifatida saqlang (`Nearest` / `Lossless`).
4. Barcha fayllar joylangach, `res://scenes/ui/main_menu.tscn` dan (`F5`) ishga tushiring.

---

## 13. Android APK yaratish tartibi

1. Godot Editor Settings da `export/android/java_sdk_path` (`JDK 17`) va `export/android/android_sdk_path` (`Android SDK`) ni ko‘rsating, `4.7.2.stable` Export Templates ni o‘rnating.
2. [export_presets.cfg](export_presets.cfg) da `Android Debug ARM64` (`preset.0`) va `Android Release ARM64` (`preset.1`) sozlangan (`keystore/release_password` faylda saqlanmaydi!).
3. Release imzolash uchun tashqi Release Keystore (`cyber_runner_release.jks`) parolini xavfsiz muhit o‘zgaruvchisi (`GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`) orqali uzatib:
   ```powershell
   Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Tizim\Cyber Runner\cyberrunner" --export-release "Android Release ARM64" "CYBER_RUNNER_v1.0.1_arm64_release.apk"
   ```

---

## 14. Litsenziyalar

- **Godot Engine:** MIT ([licenses/GODOT_LICENSE.txt](licenses/GODOT_LICENSE.txt))
- **SFX Audio (`78` WAV):** Kenney — `CC0 1.0 Public Domain`
- **Soundtrack (`3` OGG) & OMEGA-X Boss (`chierit`):** `CC BY 4.0` ([licenses/CC_BY_4_0.txt](licenses/CC_BY_4_0.txt), [ASSET_CREDITS.md](ASSET_CREDITS.md))
- **Warped City:** Ansimuz — `CC0 1.0`
- **CraftPix Grafik Paketlari:** `CraftPix Free License` — tijoriy/notijoriy o‘yin binarylarida (`APK`) ruxsatli, ammo **xom manba PNG fayllarini ochiq (public) GitHub repoda tarqatish taqiqlanadi** ([THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md), [licenses/THIRD_PARTY_NOTICES.txt](licenses/THIRD_PARTY_NOTICES.txt)).

---

## 15. Muallif

- **Dasturchi:** Abduqodir Oripov (`com.oripov.cyberrunner`)

---

## 16. Versiya va changelog

- **`v1.0.1` (`versionCode=3` Release / `versionCode=2` Debug):** Katta `188×188` joystick, ergonomik kattalashtirilgan tugmalar (`OTISH`, `SAKRA`, `TEZLAN`, `KESISH`, `QAYTA`, `PAUZA`), default `115%` Touch Scale, to‘liq o‘zbekcha UI va `RSA 4096-bit` Release APK build ([RELEASE_CHANGELOG.md](RELEASE_CHANGELOG.md)).
- **`v1.0.0` (`versionCode=1` Debug):** Birinchi ARM64 Debug APK va Redmi Note 11 boshlang‘ich sinovi.

---

## 17. Ma’lum cheklovlar

- **Real Android Release APK (`v1.0.1`, `code=3`) qurilma sinovi:** Hali **`PENDING`** (oldingi real telefon tekshiruvi `v1.0.0` & `v1.0.1` Debug APK larda bajarilgan; Debug `v1.0.1` da foydalanuvchi amaliy sinovi va `unlocked_level=2`, `best_score=1900` progressi tasdiqlangan, ammo `v1.0.1` uchun instrumental FPS/PSS/thermal o‘lchovlari hali qilinmagan).
- **Public GitHub Source Repository:** CraftPix Free License xom PNG lar (`57` ta aktiv fayl + `neon_city_atlas.png`) litsenziya shartlariga ko‘ra public repodan chiqarilgan — kodni Godot’da to‘liq yig‘ish uchun §12 jadvalidagi bepul CraftPix paketlarini rasmiy manbadan yuklash talab etiladi (tayyor Android APK ni ishga tushirish uchun qo‘shimcha yuklash shart emas).
- **Google Play `AAB` & Audio `8.2.5–8.2.7`:** `AAB` hali qurilmagan (`OPTIONAL / PENDING`), `8.2.5–8.2.7` qo‘shimcha audio bosqichlari `DEFERRED`.

---

### Real Qurilma va Brending Ko‘rinishlari

| Menyu / Ekran | Ko‘rinish |
|---|---|
| **Boot Splash (`Real Redmi Note 11, v1.0.0 Debug`)** | ![Android Boot Splash](screenshots/android/01_redmi_note11_boot_splash_v100.png) |
| **Daraja Tanlash & Sozlamalar (`Desktop OpenGL v1.0.1`)** | ![Daraja Tanlash](screenshots/desktop/04_level_select_uz.png) |
| **Brending & Launcher/Adaptive/Monochrome (`Desktop Render`)** | ![Brending](screenshots/desktop/00_branding_showcase.png) |
