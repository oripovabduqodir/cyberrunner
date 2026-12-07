# PRE_CLEANUP_BACKUP_REPORT.md — 8.5.1 Pre-Cleanup Zaxira Nusxa va Tekshiruv Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Git Repository Root:** `D:\Tizim\Cyber Runner` (sub-repo: `D:\Tizim\Cyber Runner\cyberrunner`)  
**Backup Manzili:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_851_20261203_201656`  
**Holat:** **`VERIFICATION=PASS` (`0` SHA-256 nomuvofiqlik, `0` yo‘qolgan fayl, `0` muhim fayl kamchiligi)**

---

## 1. Disk Joyi va Backup Qamrovi
- **Disk D: bo‘sh joy:** `222,452,961,280` bayt (~`207.18 GiB` bo‘sh).
- **Backup tarkibi (`1,768` ta jami fayl, `36,412,263` bayt / ~`34.73 MiB`):**
  1. `cyberrunner\` — `1,305` ta loyiha fayli (`13,245,145` bayt): `project.godot`, `assets/`, `scenes/`, `scripts/`, `shaders/`, `resources/`, barcha `.tscn` (`35`) va `.tres` (`7`), `.import` (`260`), `.uid` (`47`), loyiha hujjatlari, `.gitignore`, `.editorconfig`, `.gitattributes` va `cyberrunner/.git` (`601` fayl, `744,363` bayt). *Regeneratsiya qilinadigan `.godot/` (`678` fayl, `15,146,386` bayt) backupga kiritilmadi.*
  2. `git_root\` va `git_state\` — tashqi `D:\Tizim\Cyber Runner\.git`, `.gitignore`, `README.md`, `root_git_status.txt`, `cyberrunner_git_status.txt`, `cyberrunner_git_log.txt`, `cyberrunner_working_diff.patch`.
  3. `scratch_tests\` — loyiha tashqarisidagi test/benchmark skriptlari va skrinshotlar nusxasi (manzil: `C:\Users\Abduqodir\.gemini\antigravity\brain\59291483-dc82-4c4f-b0c1-06f55ff6f6f4\scratch\`).
  4. `user_data\` — real host `%APPDATA%\Godot\app_userdata\CYBER RUNNER\progress.cfg` (`65` B, `SHA-256: 4F99E602D47BC4F38D107980311CF2E86C41FDD8A4B0BFD0F768DFCF28D4B862`) hamda izolyatsiya qilingan test `user_data` nusxasi (`settings.cfg` real hostda mavjud bo‘lmagani qayd etildi).
  5. `backup_sha256_manifest.csv` va `RECOVERY_INSTRUCTIONS.txt`.

---

## 2. Original Reference Papkalari (Tegilmagan)
- `D:\Tizim\Cyber Runner\CYBER_RUNNER_Graphics_Reference\` — `1,396` fayl, `28,669,027` bayt (o‘zgartirilmadi; `.gitignore` bilan himoyalangan).
- `D:\Tizim\Cyber Runner\CYBER_RUNNER_Audio_Reference\` — `646` fayl, `73,594,561` bayt (o‘zgartirilmadi; `.gitignore` bilan himoyalangan).

---

## 3. Verifikatsiya Natijalari (`backup_sha256_manifest.csv`)
| Tekshiruv Bandi | Natija |
|---|---:|
| Source Fayllar (`cyberrunner/`, `.godot` dan tashqari) | `1,305` |
| Source Jami Hajm (`bytes`) | `13,245,145` |
| Backup Jami Hajm (`cyberrunner/` ichida, `bytes`) | `13,245,145` |
| SHA-256 Nomuvofiqliklar (`HASH_MISMATCH`) | **`0`** |
| Backupda Yo‘qolgan Fayllar (`MISSING_IN_BKP`) | **`0`** |
| Muhim Loyiha Fayllari Kamchiligi (`CRITICAL_MISSING`) | **`0`** |
| Yakuniy Holat | **`PASS`** |
