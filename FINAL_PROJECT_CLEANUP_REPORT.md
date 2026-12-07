# FINAL_PROJECT_CLEANUP_REPORT.md — 8.5.1–8.5.5 Yakuniy Project Cleanup Jamlanma Hisoboti

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE` (`D:\Tizim\Cyber Runner\cyberrunner`)  
**Kanonik Git Root:** `D:\Tizim\Cyber Runner\cyberrunner` (`HEAD: 37aa5e3`, `origin: https://github.com/oripovabduqodir/cyberrunner.git`)

---

## 1. `8.5.1–8.5.5` Umumiy Before / After Natijalar Jadvali

| Ko‘rsatkich | `8.5` Oldin (`8.4.8`) | `8.5.5` Yakuniy Holat | Izoh |
|---|---:|---:|---|
| **Faol PNG Soni / Disk Hajmi** | `178` / `604,401 B` | **`148` / `392,299 B`** | `-30` unused PNG (`8.5.1`, `-35.1%` disk) |
| **Decoded `RGBA8` Katalog Hajmi** | `34.26 MiB` | **`15.26 MiB`** | `140` with alpha, `0` sifat yo‘qotish (`Nearest`) |
| **Arxivlangan `.png` + `.import` (`8.5.1`)** | `0` | **`30` + `30` (`60` fayl / `240,976 B`)** | Production `cyberrunner/` dan tashqi arxivga |
| **Arxivlangan Vaqtinchalik Fayllar (`8.5.2`)** | `0` | **`170` (`55,009 B`)** | **`1` ta `8,192 B` production terminal fayl + `169` ta tashqi `scratch/` konsol logi (`46,817 B`)** — `8.5.1–8.5.2` jami `230` arxivlangan fayl |
| **Olib Tashlangan Dead Code (`8.5.2`)** | `0` | **`1` private var (`_last_back_msec`)** | `-33 B`, `46` `.gd` saqlandi, `0` debug `print()` |
| **Audio SFX / Almashtirish (`8.5.3`)** | `78` WAV (`71` Kenney + `7` Snake) | **`78` WAV (`100%` Kenney CC0, `2,434,292 B`)** | `7` Snake WAV (`134,036 B`) arxivlandi, `7` CC0 (`127,426 B`, `0` clip) + `3` OGG (`8,304,332 B`) |
| **Git Repository Soni (`8.5.3`)** | `2` (nested outer + inner) | **`1` kanonik (`cyberrunner/`)** | Tashqi `.git` (`28` fayl / `29,557 B`) arxivlandi (`HEAD 37aa5e3` saqlandi) |
| **Runtime License Notices (`8.5.4`)** | `0` | **`3` (`107,280 B`)** | `GODOT_LICENSE.txt`, `CC_BY_4_0.txt`, `THIRD_PARTY_NOTICES.txt` (`102` engine komp.) |
| **Staging Filtered PCK (`8.5.4` & `8.5.5`)** | Yo‘q | **`644` yozuv / `10,165,276 B` (`9.69 MiB`)** | `*.translation, EXPORT_*` bilan tasdiqlangan; **APK hajmi emas (`PENDING 9-BOSQICH`)** |
| **Regressiya Skriptlari & Sahnalar** | `23` skript / `35` sahna | **`28/28` skript / `35/35` sahna** | `0` leak, `0` orphan, `0` ochiq gameplay bug (`8.2.5–8.2.7 DEFERRED`) |
| **Original Reference Papkalari** | `1,396` + `646` | **`1,396` + `646` (100% tegilmagan)** | `CYBER_RUNNER_Graphics_Reference` & `Audio_Reference` tashqarida |
