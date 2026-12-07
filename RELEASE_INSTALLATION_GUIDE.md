# RELEASE_INSTALLATION_GUIDE.md — Release APK O‘rnatish, Yangilash va Progress/Settings Himoyasi

**Maqsadli Fayl:** `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.1_arm64_release.apk`  
**Package ID:** `com.oripov.cyberrunner` | **Version:** `1.0.1` (`versionCode=3`)

---

## 1. Debug APK dan Release APK ga O‘tishda Muhim Xavfsizlik Qoidasi

- Oldingi Debug APK lar (`v1.0.0`, `v1.0.1`) **Android Debug** sertifikati (`SHA-256: cf316e0c...`) bilan imzolangan.
- Yangi Release APK (`v1.0.1`, `code=3`) esa shaxsiy **Release Keystore** (`SHA-256: 6e0b563a...`) bilan imzolangan.
- **Android OS xavfsizlik qoidasi:** Bir xil `com.oripov.cyberrunner` paketini boshqa sertifikat bilan to‘g‘ridan-to‘g‘ri ustidan yangilab (`adb install -r`) **BO‘LMAYDI** — tizim `INSTALL_FAILED_UPDATE_INCOMPATIBLE` xatosini qaytaradi.
- Shuningdek, Release ilovada `android:debuggable` o‘chirilgan (`false`) va `android:allowBackup=false` bo‘lgani uchun **Release o‘rnatilgandan keyin `adb shell run-as com.oripov.cyberrunner` ishlamaydi**.

---

## 2. Mavjud Progress va Sozlamalarni Saqlab Qolish Rejasi (Debug hali o‘rnatilgan bo‘lsa)

Agar telefonda hozir Debug APK (`v1.0.0` yoki `v1.0.1`) o‘rnatilgan bo‘lsa va unda saqlangan `progress.cfg` / `settings.cfg` ni yo‘qotmaslik kerak bo‘lsa:

### A. Debug hali o‘chirilmasdan oldin zaxira olish (`adb shell run-as` faqat Debug da ishlaydi!)
```powershell
mkdir D:\Tizim\Cyber Runner_Backups\DeviceData -Force
adb exec-out run-as com.oripov.cyberrunner cat files/progress.cfg > D:\Tizim\Cyber Runner_Backups\DeviceData\progress.cfg
adb exec-out run-as com.oripov.cyberrunner cat files/settings.cfg > D:\Tizim\Cyber Runner_Backups\DeviceData\settings.cfg
```
*(Eslatma: agar foydalanuvchi hali daraja tugallamagan yoki sozlama saqlamagan bo‘lsa, `files/` ichida faqat `shader_cache/` bo‘lishi normal holat.)*

### B. Android OS cheklovi (Release ga qayta tiklash haqida)
- `CYBER_RUNNER` hozir `WRITE_EXTERNAL_STORAGE` ruxsatisiz `0` ruxsat rejimida ishlaydi va `user://progress.cfg` hamda `user://settings.cfg` ni ilovaning xususiy ichki papkasida (`getFilesDir()`) saqlaydi (`allowBackup=false`, `debuggable=false`).
- Shu bois oddiy Debug -> Release o‘tishida eski Debug ilova foydalanuvchi roziligi bilan qo‘lda o‘chiriladi (`Uninstall`), so‘ng Release APK toza o‘rnatiladi. Agar ilova ichidan import/eksport tugmasi bo‘lmasa, non-debuggable Release `files/` ichiga `adb run-as` bilan tashqaridan fayl yozib bo‘lmaydi (root bo‘lmagan qurilmada bu Android sandbox kafolatidir).
- Agar oldingi saqlangan daraja progresini yo‘qotishni istamasangiz, Release versiyada darajalarni o‘ynab qayta ochishingiz yoki kelajakda kerak bo‘lsa in-game JSON export/import funksiyasini alohida feature sifatida qo‘shish mumkin.

---

## 3. Telefonga Release APK O‘rnatish Tartibi

### Variant A — USB / ADB orqali (agar telefonda eski Debug ilovasi qo‘lda o‘chirilgan bo‘lsa):
1. Telefonda eski `CYBER RUNNER` (Debug) ilovasini qo‘lda `Uninstall` qiling *(avtomatik script bilan o‘chirilmaydi; agar kerak bo‘lsa 2A bo‘limi bo‘yicha zaxira oling)*.
2. Release APK ni o‘rnating:
   ```powershell
   adb install "D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.1_arm64_release.apk"
   ```

### Variant B — Qo‘lda (MIUI USB o‘rnatishni bloklasa):
1. `D:\Tizim\Cyber Runner_Builds\Android\CYBER_RUNNER_v1.0.1_arm64_release.apk` faylini telefonning `Download` papkasiga ko‘chiring.
2. Eski Debug `CYBER RUNNER` ilovasini (xohish va zaxiradan so‘ng) `Uninstall` qiling.
3. Fayl menejerdan `CYBER_RUNNER_v1.0.1_arm64_release.apk` ustiga bosib o‘rnating.

---

## 4. Kelajakdagi Release -> Release Yangilanishlari (`v1.0.2+`)

Endi Release versiya o‘rnatilgandan so‘ng barcha kelgusi `versionCode=4, 5, ...` Release buildlar **xuddi shu `cyber_runner_release.jks`** bilan imzolanadi va `adb install -r` yoki Play Store yangilanishi orqali **`progress.cfg` va `settings.cfg` ni 100% saqlagan holda** ustidan yangilanadi.
