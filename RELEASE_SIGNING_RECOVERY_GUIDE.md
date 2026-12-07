# RELEASE_SIGNING_RECOVERY_GUIDE.md — CYBER RUNNER Release Keystore Xavfsizlik va Tiklash Qo‘llanmasi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE`  
**Package ID:** `com.oripov.cyberrunner`  
**Keystore joyi (Git repodan tashqarida):** `D:\DevelopmentTools\SigningKeys\CYBER_RUNNER\cyber_runner_release.jks`

---

## 1. Kalit Xususiyatlari (Faqat Ochiq Metama’lumot)

| Parametr | Qiymat |
|---|---|
| **Keystore Format** | PKCS#12 (`cyber_runner_release.jks`, `4,436 B`) |
| **Alias** | `cyber_runner_release` |
| **Kalit Algoritmi** | `RSA 4096-bit` (`>= 2048-bit` Google Play talabi bajarilgan) |
| **Imzo Algoritmi** | `SHA256withRSA` |
| **Amal Qilish Muddati** | `50 yil` (`18,250 kun`) |
| **Sertifikat DN** | `CN=Abduqodir, OU=CYBER RUNNER, O=Abduqodir, L=Tashkent, C=UZ` |
| **Public Certificate SHA-256** | `6e0b563a89ebada0dd8645ca19b97ed9446718156a8225c5eaf2b40057e7694b` |
| **Debug Sertifikatdan Farqi** | Ha (`debug.keystore`: `cf316e0ca59479569846e39b3c33ca3bec9d5bd92ed9d705d15c7e80d18e9e84`) |

> [!CAUTION]
> Bu hujjatda, `export_presets.cfg` da, `Android` APK tarkibida, Git tarixida va terminal loglarida keystore paroli yoki private key **HECH QACHON** saqlanmaydi. Parol faqat foydalanuvchi nazoratida bo‘ladi.

---

## 2. Xavfsizlik Qoidalari

1. **`cyber_runner_release.jks` va parolni yo‘qotmang:** Android’da bir xil `com.oripov.cyberrunner` paketini kelajakda yangilash (`versionCode 3 -> 4+`) uchun aynan shu sertifikat talab qilinadi. Agar kalit yo‘qolsa, foydalanuvchilar eski ilova ustidan yangilay olmaydi va Google Play yangi APK/AAB ni qabul qilmaydi (Play App Signing upload key tiklash jarayonisiz).
2. **Git / Public joylarga yuklamang:** `.gitignore` va `export_presets.cfg` da `*.jks`, `*.keystore`, `*.p12`, `*.pem`, `*.dpapi`, `export_credentials.cfg` bloklangan. Keystore ni hech qachon `D:\Tizim\Cyber Runner\cyberrunner\` ichiga ko‘chirmang.
3. **DPAPI Lokal Token (`release_signing.dpapi`):**
   - `D:\DevelopmentTools\SigningKeys\CYBER_RUNNER\release_signing.dpapi` faqat **joriy Windows foydalanuvchisi** akkountiga Windows DPAPI orqali shifrlangan va faqat shu kompyuterda CLI `--export-release` vaqtida xotiraga (`GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`) uzatiladi.
   - Boshqa Windows kompyuterida yoki boshqa foydalanuvchi ostida bu `.dpapi` ochilmaydi. Build tugagach, xohlasangiz uni o‘chirib tashlab, keyingi buildda `create_release_keystore_971.ps1` orqali qayta yaratishingiz mumkin.

---

## 3. Himoyalangan Tiklash Nusxasini Yaratish Tartibi

Keystore fayli va parol bir-biridan alohida zaxiralanishi tavsiya etiladi:

1. **Keystore fayl zaxirasi (2 ta mustaqil offline joy):**
   - Shifrlangan tashqi USB fleshka / SSD (`BitLocker` yoki `VeraCrypt` bilan himoyalangan) ichiga `cyber_runner_release.jks` nusxasini oling.
   - Ikkinchi nusxani xavfsiz shaxsiy password-manager attachment yoki shaxsiy shifrlangan bulut arxiviga (`AES-256` arxiv) joylashtiring — **hech qachon ochiq GitHub/Google Drive havolasiga yuklamang**.
2. **Parol zaxirasi:**
   - Release keystore parolini ishonchli password manager (masalan, Bitwarden / KeePassXC) ga hamda qog‘ozdagi offline zaxiraga yozib qo‘ying.
   - Keystore `.jks` fayli va parolni bitta papkada ochiq matn (`.txt`) sifatida saqlamang.

---

## 4. Kalitni Tekshirish va Kelajakdagi Yangilash (`v1.0.2+`)

Keystore butunligini tekshirish (parolni terminal historyga yozmasdan):

```powershell
$env:CR_CHECK_PASS = Read-Host "Release Keystore paroli" -AsSecureString | ForEach-Object {
    $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($_)
    try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
}
try {
    & "D:\DevelopmentTools\Java\jdk-17.0.21.1+2\bin\keytool.exe" -list -v `
      -keystore "D:\DevelopmentTools\SigningKeys\CYBER_RUNNER\cyber_runner_release.jks" `
      -alias cyber_runner_release -storepass:env CR_CHECK_PASS
} finally {
    Remove-Item Env:\CR_CHECK_PASS -ErrorAction SilentlyContinue
}
```

Kelajakda Google Play (`AAB`) bosqichida ham xuddi shu `cyber_runner_release.jks` upload key sifatida ishlatiladi.
