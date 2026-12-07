# GIT_MIGRATION_RECOVERY_GUIDE.md — Stage 8.5.3 Git va Audio Tiklash Yo‘riqnomasi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)

---

## 1. Saqlangan Tashqi Zaxira va Arxivlar
1. **Stage `8.5.3` Pre-Cleanup To‘liq Snapshot + Git Bundlelar:**
   - `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_853_20261204_215308` (`1,628` fayl, `40,534,595` B, `0` SHA-256 nomuvofiqlik)
   - `git_bundles\outer_repo.bundle` (`git bundle verify` = PASS)
   - `git_bundles\cyberrunner_inner.bundle` (`git bundle verify` = PASS)
2. **Tashqi Ota `.git` Arxivi (Nested Repo Konsolidatsiyasi):**
   - `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_OUTER_GIT_ARCHIVE_853_20261204_215908\.git` (`28` fayl, `29,557` B, `0` SHA-256 nomuvofiqlik)
3. **Almashtirilgan `7` ta Snake Audio Arxivi:**
   - `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REPLACED_AUDIO_853_20261204_215543` (`7` ta original WAV, `134,036` B, SHA-256 nazorati bilan)

---

## 2. Zarur Bo‘lganda Tiklash Buyruqlari (Read-Only Yo‘riqnoma)

### Tashqi Ota `.git` ni Qayta Tiklash
```powershell
Copy-Item "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_OUTER_GIT_ARCHIVE_853_20261204_215908\.git" "D:\Tizim\Cyber Runner\.git" -Recurse -Force
```
Yoki `outer_repo.bundle` dan mustaqil katalogga klonlash:
```powershell
git clone "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_853_20261204_215308\git_bundles\outer_repo.bundle" "D:\Restored_Outer_Repo"
```

### Ichki Kanonik Reponi `cyberrunner_inner.bundle` dan Tiklash
```powershell
git clone "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_853_20261204_215308\git_bundles\cyberrunner_inner.bundle" "D:\Restored_CyberRunner"
```

### Original `7` ta Plasma WAV ni Tiklash (Faqat Agar Kerak Bo‘lsa)
```powershell
robocopy "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REPLACED_AUDIO_853_20261204_215543\assets" "D:\Tizim\Cyber Runner\cyberrunner\assets" /E
```

---

## 3. Masofaviy GitHub Push Oldidan Tavsiya Etiladigan Qadamlar (Foydalanuvchi Qarori)
1. GitHub repozitoriy (`https://github.com/oripovabduqodir/cyberrunner.git`) **Private** holatda bo‘lsa (`CraftPix Free License` sababli shart), `cyberrunner/` ichida o‘zgarishlarni review qilib oddiy commit va `git push origin main` bajarilishi mumkin.
2. Agar repo kelajakda **Public (Open Source)** qilinishi rejalashtirilsa, avval `CraftPix` PNG resurslarini tashqi yopiq manbaga ajratish va `37aa5e3` tarixidagi eski xom PNG / `Snake` WAV / `8192 B` fayllar ustida foydalanuvchi roziligi bilan tarixiy tozalash (`filter-repo` / orphan branch) bajarilishi zarur.
