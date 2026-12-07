# FINAL_RELEASE_CHECKLIST.md — Yakuniy Release, GitHub, Litsenziya & Google Play Checklist (`10.6`–`10.9`)

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`v1.0.1`, `com.oripov.cyberrunner`)  
**Sana:** `2026-12-07`

---

## 1. GitHub va Litsenziya Auditi (`10.6`)

| Tekshiruv Bandi | O‘lchangan Holat | Xulosa / Tavsiya |
|---|---|---|
| **Canonical Git Root** | `D:\Tizim\Cyber Runner\cyberrunner` (`HEAD: 37aa5e3`) | `201` ta uncommitted o‘zgarish (`8.2–10.x`); `git commit`/`push` bajarilmagan |
| **Remote Visibility (`https://github.com/oripovabduqodir/cyberrunner`)** | **`PUBLIC` (`HTTP 200` unauthenticated API)** | **DIQQAT:** Hozir GitHub repozitoriyasi ochiq (`Public`) |
| **Tracked Sensitive Files** | **`0`** (`*.jks`, `*.keystore`, `*.dpapi`, `export_credentials.cfg`, `*.apk`, `*.aab`, `settings.cfg`, `progress.cfg`) | `.gitignore` himoyasi ishlaydi (`SECRET_HITS=0`) |
| **Git History (`37aa5e3`) Cheklangan Assetlar** | **`61` CraftPix PNG fayl tarixda (`Cyborg`, `Drone`, `Antagonists`)** | Oldingi `Snake/F8` (`plasma_*.wav`) audio fayllar `8.5.3` da CC0 Kenney ga almashtirilgan bo‘lsa-da, CraftPix xom PNG lar `37aa5e3` commit tarixida mavjud. **`.gitignore` tarixdagi fayllarni yashirmaydi!** |
| **Public Source Redistribution Holati** | **`NOT READY`** | **CraftPix Free License** xom grafik manbalarni public repoda tarqatishga ruxsat bermaydi |

### Tavsiya Etiladigan Xavfsiz GitHub Strategiyasi:
1. **`oripovabduqodir/cyberrunner` source repozitoriyasini GitHub Settings dan `Private` qilib qo‘ying** (kod va history tarixi bilan birga xavfsiz saqlash uchun).
2. **Public Distribution (Ochiq tarqatish) uchun:** Alohida toza **Binary Release** sahifasi (yoki ichida xom CraftPix PNG lari bo‘lmagan public landing repo / Releases) ochib, faqat `CYBER_RUNNER_v1.0.1_arm64_release.apk`, `SHA256SUMS.txt`, `THIRD_PARTY_NOTICES.txt` va `README` ni joylashtiring.

---

## 2. Google Play Tayyorlik Ro‘yxati (`10.8` — `OPTIONAL / PENDING`)

*(Eslatma: 10-bosqichda `AAB` yaratilmadi va Google Play Console ga yuklanmadi — bular ixtiyoriy keyingi qadamlar.)*

- [ ] **AAB Export:** `export_presets.cfg` dan `Android Release ARM64` asosida `export_format=1` (`Export AAB`) bilan imzolangan `.aab` yaratish.
- [ ] **Play App Signing:** Play Console da upload key sifatida `cyber_runner_release.jks` ni ro‘yxatdan o‘tkazish.
- [ ] **Store Listing:** O‘zbekcha va inglizcha qisqa/to‘liq tavsiflar, kategoriya (`Action / Arcade`).
- [ ] **Grafik Materiallar:** `512×512` high-res icon (`screenshots/desktop/01_launcher_icon_512.png`), `1024×500` Feature Graphic, `2+` phone skrinshot (`16:9` / `20:9`).
- [ ] **Privacy Policy:** O‘yin `0` ruxsat va `0` internet/reklama/telemetriya ishlatsa ham, Play Console uchun oddiy statik Privacy Policy URL taqdim etish ("No personal data collected").
- [ ] **Data Safety & Content Rating:** `IARC` Content Rating so‘rovnomasi va Data Safety shakli (`No data collected or shared`).
- [ ] **Target API Mosligi:** Joriy Release build `targetSdkVersion = 36` (`minSdk = 24`, `16 KB` ELF/ZIP align) — Google Play API talablariga mos (`PASS`).
- [ ] **Developer Verification & Testing:** Yangi shaxsiy Play Developer akkountlari uchun Google Play 12-tester / 14-kunlik closed testing talabi (agar akkount shaxsiy yangi bo‘lsa).

---

## 3. Yakuniy Xavfsizlik va Tozalash Tekshiruvi (`10.9`)

- [x] `cyber_runner_release.jks` repo tashqarisida (`D:\DevelopmentTools\SigningKeys\CYBER_RUNNER\cyber_runner_release.jks`)
- [x] Parol va private key kod/hujjat/log/hisobotlarda yo‘q
- [x] [RELEASE_SIGNING_RECOVERY_GUIDE.md](RELEASE_SIGNING_RECOVERY_GUIDE.md) va offline backup tartibi yozilgan
- [x] Yakuniy `v1.0.0`, `v1.0.1` Debug & `v1.0.1` Release APK lar `D:\Tizim\Cyber Runner_Builds\Android\` da saqlangan
- [x] Telefondagi real `progress.cfg` o‘chirilmagan (`2ff68947` -> read-only zaxiralangan)
- [ ] **Real Release APK (`v1.0.1`, `code=3`) Redmi Note 11 yakuniy qo‘l sinovi (`PENDING`)**
