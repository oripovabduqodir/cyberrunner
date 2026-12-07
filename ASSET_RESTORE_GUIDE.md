# ASSET_RESTORE_GUIDE.md — Stage 8.5.1 Arxivlangan Resurslarni Tiklash Yo‘riqnomasi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Removed Assets Archive:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657`  
**To‘liq Pre-Cleanup Backup:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_851_20261203_201656`

---

## 1. Bitta Yoki Bir Nechta Arxivlangan PNG ni Tiklash
Arxivda barcha `30` ta `.png` va `30` ta `.png.import` fayllari asl nisbiy katalog tuzilmasi bilan saqlangan. Masalan `res://assets/backgrounds/lab_bg.png` ni tiklash uchun:

```powershell
$archive = "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657"
$proj    = "D:\Tizim\Cyber Runner\cyberrunner"
$rel     = "assets\backgrounds\lab_bg.png"

Copy-Item "$archive\$rel" "$proj\$rel" -Force
Copy-Item "$archive\$rel.import" "$proj\$rel.import" -Force
```

`.png.import` sidecar faylini birga tiklash Godot Resource UID (`uid://...`) bog‘lanishini aynan oldingi holatida saqlab qoladi.

---

## 2. Barcha `30` ta (`60` fayl) Arxivlangan Resursni To‘liq Qaytarish
```powershell
robocopy "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657\assets" "D:\Tizim\Cyber Runner\cyberrunner\assets" /E /COPY:DAT
```
*(Eslatma: arxiv papkasidagi `ARCHIVE_MANIFEST.txt` faylini `assets\` ichiga nusxalamaslik uchun aynan `\assets` quyi papkasi ko‘rsatilgan).*

---

## 3. Loyihani To‘liq Pre-Cleanup Holatiga Qaytarish
Agar barcha o‘zgarishlarni Stage 8.5.1 dan oldingi holatga qaytarish kerak bo‘lsa:
1. Ochiq Godot Editor ni yoping.
2. Quyidagi buyruq orqali `cyberrunner\` nusxasini tiklang (`.godot\` regeneratsiya qilinadi):
```powershell
robocopy "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_CLEANUP_851_20261203_201656\cyberrunner" "D:\Tizim\Cyber Runner\cyberrunner" /E /COPY:DAT
```
3. Godot `4.7.2` da loyihani oching — barcha UID, `.import` va sahnalar avvalgidek tiklanadi.

---

## 4. `neon_city_atlas.png` ni Original Plitkalardan Qayta Yaratish Kerak Bo‘lsa
`neon_city_atlas.png` (`144×144` px, lossless RGBA8, `2 px` padding) tarkibidagi `9` ta arxivlangan va `6` ta saqlangan `32×32` plitkalar ro‘yxati hamda `SHA-256` hash qiymatlari [ASSET_CLEANUP_MANIFEST.md](ASSET_CLEANUP_MANIFEST.md) va [GRAPHICS_OPTIMIZATION_REPORT.md](GRAPHICS_OPTIMIZATION_REPORT.md) da saqlangan; shuningdek asl nusxalar `CYBER_RUNNER_Graphics_Reference/` va `CYBER_RUNNER_REMOVED_ASSETS_851_20261203_202657\assets\tilesets\neon_city\` papkasida mavjud.
