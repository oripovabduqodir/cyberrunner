# RELEASE_CHANGELOG.md — CYBER RUNNER Release Tarixi (`v1.0.0 -> v1.0.1`)

## `v1.0.1` (Release `versionCode=3` / Debug `versionCode=2`) — `2026-12-07`

### Mobil Boshqaruv va Ergonomika (`9.6` / `9.6.1`)
- **`VirtualJoystick` kattalashtirildi:** konteyner `150×150 -> 188×188 px`, `max_radius` `56 -> 74 px`, `deadzone` `0.20 -> 0.15`, qo‘shimcha `hit_margin = 20 px`.
- **Action tugmalari qayta joylashtirildi va kattalashtirildi:**
  - `OTISH` (`FireButton`): `84×84 (r=38)` -> `104×104 (r=44, hit_margin=10)`
  - `SAKRA` (`JumpButton`): `80×80 (r=36)` -> `100×100 (r=42, hit_margin=10)`
  - `TEZLAN` (`DashButton`): `74×74 (r=32)` -> `88×88 (r=37, hit_margin=8)`
  - `KESISH` (`SlashButton`): `74×74 (r=32)` -> `88×88 (r=37, hit_margin=8)`
  - `QAYTA` (`ReloadButton`): `68×68 (r=28)` -> `80×80 (r=34, hit_margin=8)`
  - `PAUZA` (`PauseButton`): `60×60 (r=24)` -> `76×72 (r=30, hit_margin=10)`
- **Standart Touch Scale:** `100% -> 115%` (`1.15`); `75%–135%`, Safe Area, `20:9` ekran, punch-hole va multi-touch + `drag-to-aim` (`max_radius 52 -> 60`) saqlandi.

### O‘zbek Lokalizatsiyasi (`9.6`)
- Asosiy menyu, Daraja tanlash (`1-DARAJA — NEON SHAHAR`, `2-DARAJA — MAXFIY LABORATORIYA`, `3-DARAJA — SO‘NGGI JANG`), Sozlamalar, Mualliflar va Litsenziyalar, Pauza, Combat HUD, `PLAZMA TO‘PPONCHA`, `OMEGA-X` `1–3` faza xabarlari, Chekpoint/Kalit Karta bannerlari, `O‘YIN TUGADI` va `G‘ALABA` ekranlari to‘liq o‘zbek tiliga o‘tkazildi (`O‘`/`G‘` belgilari saqlandi).
- `CYBER RUNNER`, `OMEGA-X` va uchinchi tomon litsenziya atributsiyalari saqlandi.

### Production Release Paketlash (`9.7`)
- Yangi alohida `Android Release ARM64` export preseti (`--export-release`) yaratildi (`CYBER_RUNNER_v1.0.1_arm64_release.apk`, `37,058,425 B` / `35.34 MiB`).
- Shaxsiy `RSA 4096-bit` / `SHA256withRSA` Release Keystore (`cyber_runner_release.jks`) bilan `APK Signature v2 + v3` imzolandi.
- `android:debuggable` o‘chirilgan, `arm64-v8a` (`16 KB` ELF & ZIP alignment), `0` Android ruxsat (`uses-permission`), `minSdk 24 / targetSdk 36`.

---

## `v1.0.0` (Debug `versionCode=1`) — `2026-12-06`
- Birinchi ARM64 Debug APK (`CYBER_RUNNER_v1.0.0_arm64_debug.apk`, `38,869,336 B`), `Godot 4.7.2` Standard + OpenJDK 17 + Android SDK toolchain, Cyborg Helmet brending/splash va birinchi Redmi Note 11 qurilma sinovi (`9.1–9.5`).
