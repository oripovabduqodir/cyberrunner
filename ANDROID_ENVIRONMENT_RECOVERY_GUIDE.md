# ANDROID_ENVIRONMENT_RECOVERY_GUIDE.md — 9.1 Toolchain & Loyihani Tiklash Qo‘llanmasi

**Zaxira Manbai:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209`

---

## 1. Loyiha Fayllarini (`project.godot`, `licenses/`) Tiklash
Agar `project.godot` dagi `[dotnet]` bo‘limini yoki `licenses/THIRD_PARTY_NOTICES.txt` ni 9.1 dan oldingi holatga qaytarish kerak bo‘lsa:
```powershell
Copy-Item "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209\cyberrunner\project.godot" "D:\Tizim\Cyber Runner\cyberrunner\project.godot" -Force
Copy-Item "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209\cyberrunner\licenses\THIRD_PARTY_NOTICES.txt" "D:\Tizim\Cyber Runner\cyberrunner\licenses\THIRD_PARTY_NOTICES.txt" -Force
```

## 2. Godot Editor Settings & Real `progress.cfg` ni Tiklash
1. Barcha ochiq Godot Editor oynalarini yoping.
2. Oldingi Editor Settings ni tiklash:
```powershell
Copy-Item "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209\godot_editor_settings\editor_settings-4.7.tres" "$env:APPDATA\Godot\editor_settings-4.7.tres" -Force
```
3. Real `progress.cfg` (`SHA-256: 4F99E602...`) `userdata_snapshot\` ichida saqlangan:
```powershell
Copy-Item "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209\userdata_snapshot\progress.cfg" "$env:APPDATA\Godot\app_userdata\CYBER RUNNER\progress.cfg" -Force
```

## 3. Environment Variables (`JAVA_HOME`, `ANDROID_HOME`, `User PATH`) ni Oldingi Holatga Qaytarish
Oldingi aniq qiymatlar `CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209\env_snapshot\env_vars_before_911.json` ichida saqlangan:
```powershell
$prev = Get-Content "D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_PRE_TOOLCHAIN_911_20261205_004209\env_snapshot\env_vars_before_911.json" -Raw | ConvertFrom-Json
[Environment]::SetEnvironmentVariable("JAVA_HOME", $prev.User_JAVA_HOME, "User")
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $prev.User_ANDROID_HOME, "User")
[Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", $prev.User_ANDROID_SDK_ROOT, "User")
[Environment]::SetEnvironmentVariable("PATH", $prev.User_PATH, "User")
```

## 4. O‘rnatilgan Toolchain Kataloglarini Tozalash (Ixtiyoriy)
- Godot Mono (`D:\Tizim\Gadot\Godot_v4.7.2-stable_mono_win64\`) ga tegmasdan faqat 9.1 vositalarini o‘chirish uchun:
  - `D:\DevelopmentTools\` (Godot Standard, JDK 17, Android SDK, `_downloads`)
  - `C:\Users\Abduqodir\AppData\Roaming\Godot\export_templates\4.7.2.stable\`
- Staging test nusxalari: `CYBER_RUNNER_STD_STAGE_911_20261206_151926` va `CYBER_RUNNER_PCK_STANDALONE_911_test` (`D:\Tizim\Cyber Runner_Backups\`).
