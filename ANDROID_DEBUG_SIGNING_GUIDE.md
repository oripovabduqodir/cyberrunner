# ANDROID_DEBUG_SIGNING_GUIDE.md — 9.2 Debug Signing & Keystore Xavfsizlik Qo‘llanmasi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Scope:** Faqat **Development & Debug Test Signing** (Production Release Keystore `9.7` bosqichiga qoldirilgan).

---

## 1. Yaratilgan Debug Keystore Tafsilotlari (Maxfiy Kalitsiz Metadata)
- **Fayl Manzili (Git Repo Tashqarisida):** `C:\Users\Abduqodir\AppData\Roaming\Godot\keystores\debug.keystore`
- **O‘lcham / SHA-256:** `2,666 B`, `SHA-256: A0678974BB33A6195B645B85BDED61A365F86B8BB0D71D5825F5C853BE06B1B3`
- **Turi / Kalit:** `PKCS12`, Alias: `androiddebugkey`, `RSA 2048-bit`, `SHA256withRSA`, amal qilish muddati `2026-12-06` dan `2054-04-23` gacha (`CN=Android Debug, O=Android, C=US`).
- **Godot Editor Settings Ulanishi:** `editor_settings-4.7.tres` ichidagi `export/android/debug_keystore` bilan 100% mos.

---

## 2. Xavfsizlik Qoidalari
1. [export_presets.cfg](export_presets.cfg) ichida `keystore/debug=""`, `keystore/debug_password=""`, `keystore/release=""`, `keystore/release_password=""` bo‘sh qoldirilgan — Git repoda **hech qanday parol yoki kalit saqlanmaydi**.
2. `.gitignore` `*.keystore`, `*.jks`, `*.p12`, `*.pem`, `export_credentials.cfg`, `*.apk`, `*.aab` fayllarini bloklaydi.
3. Keystore fayllarini hech qachon GitHub ga yuklamang va parollarni log/hisobotlarga yozmang.

---

## 3. Debug vs Release Signing Yangilanish (Upgrade) Ogohlantirishi
- Agar bir xil Android qurilmada `com.oripov.cyberrunner` ID si bilan avval **`debug.keystore`** orqali imzolangan Debug APK o‘rnatilgan bo‘lsa va keyin **`release.keystore`** (`9.7`) bilan imzolangan Release APK ni ustidan o‘rnatish (`adb install -r`) qilinsa, Android OS **imzo mos kelmasligi (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`)** sababli rad etadi.
- **Yechim (`9.7` da):** Release APK ni o‘rnatishdan oldin eski Debug versiyani `adb uninstall com.oripov.cyberrunner` bilan tozalab o‘rnatish kerak.
