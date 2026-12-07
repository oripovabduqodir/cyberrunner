# AUDIO_REPLACEMENT_REPORT.md — Stage 8.5.3 Plasma Pistol Audio CC0 Almashtirish Hisoboti

**Maqsad:** Litsenziya qayta tarqatish shartlari mahalliy papkada hujjatlashtirilmagan `Snake (F8 Studios)` (`7` ta Plasma Pistol/Shared WAV) fayllarini **100% CC0** tasdiqlangan **Kenney** manbalaridan tayyorlangan yangi `44.1 kHz` 16-bit mono PCM WAV hosilalari bilan **nol gameplay regressiyasiz** almashtirish.

---

## 1. Arxivlash & Xavfsizlik
- Almashtirishdan oldin original `7` ta WAV fayl (`134,036` bayt) SHA-256 nazorati bilan tashqi arxivga ko‘chirildi:
  - **Arxiv manzili:** `D:\Tizim\Cyber Runner_Backups\CYBER_RUNNER_REPLACED_AUDIO_853_20261204_215543`
- Barcha Sound ID (`&"plasma_fire"`, `&"plasma_empty"`, `&"plasma_reload"`, `&"plasma_reload_complete"`, `&"plasma_equip"`, `&"plasma_impact"`), resurs yo‘llari (`res://assets/audio/sfx/weapons/...`) va `.wav.import` UID bog‘lanishlari 100% o‘zgarishsiz saqlandi.

---

## 2. Fayl-ba-fayl Taqqoslash (Before vs After)

| Fayl Yo‘li (`assets/audio/sfx/weapons/`) | Eski Manba (Snake) / Hajm / Davomiylik / SHA-256 | Yangi CC0 Manba (`Kenney`) | Yangi Hajm / Davomiylik / Peak / RMS / Clips / SHA-256 |
|---|---|---|---|
| `plasma_pistol/plasma_fire_01.wav` | *9mm Single Isolated* — `24,710 B`, `0.280 s`, `F74FCF6C8AD365D...` | `kenney_sci-fi-sounds/Audio/laserSmall_002.ogg` (`HP 220 Hz, LP 9500 Hz, +2 dB @ 2200 Hz`) | **`22,976 B`**, **`0.260 s`**, peak `0.7500`, RMS `0.1460`, `clips=0`, **`CC1706C4F600D18E...`** |
| `plasma_pistol/plasma_fire_02.wav` | *22LR Single Isolated* — `24,226 B`, `0.274 s`, `CEDA43164A14B77F...` | `kenney_sci-fi-sounds/Audio/laserSmall_003.ogg` (`HP 200 Hz, LP 9000 Hz, +2 dB @ 1800 Hz`) | **`22,976 B`**, **`0.260 s`**, peak `0.7500`, RMS `0.1565`, `clips=0`, **`D00E04A0857D7E7A...`** |
| `plasma_pistol/plasma_empty.wav` | *9mm Pistol Dry Fire* — `8,984 B`, `0.101 s`, `D39C6052E971C112...` | `kenney_impact-sounds/Audio/impactGeneric_light_001.ogg` (`HP 350 Hz, LP 7500 Hz`) | **`9,746 B`**, **`0.110 s`**, peak `0.7000`, RMS `0.0888`, `clips=0`, **`98058A5267A17F1B...`** |
| `plasma_pistol/plasma_reload.wav` | *AK PolyMag Unpack* — `13,664 B`, `0.154 s`, `8E6A474035844171...` | `kenney_rpg-audio/Audio/beltHandle1.ogg` (`HP 240 Hz, LP 8500 Hz`) | **`15,920 B`**, **`0.180 s`**, peak `0.6800`, RMS `0.0522`, `clips=0`, **`53F0F9C9F9532FE5...`** |
| `plasma_pistol/plasma_reload_complete.wav` | *9mm Pistol Slide Release* — `14,078 B`, `0.159 s`, `1771D5B136CFF53F...` | `kenney_digital-audio/Audio/powerUp4.ogg` (`HP 180 Hz, LP 8000 Hz`) | **`16,802 B`**, **`0.190 s`**, peak `0.7000`, RMS `0.1738`, `clips=0`, **`F7F14FBF0C45B7C7...`** |
| `plasma_pistol/plasma_equip.wav` | *9mm Pistol Rack Full* — `32,454 B`, `0.367 s`, `081E04D411D789A0...` | `kenney_sci-fi-sounds/Audio/doorOpen_001.ogg` (`HP 180 Hz, LP 7500 Hz`) | **`24,740 B`**, **`0.280 s`**, peak `0.6500`, RMS `0.1515`, `clips=0`, **`2BA839804224C53A...`** |
| `shared/plasma_impact.wav` | *Bipod Impact One Leg* — `15,920 B`, `0.180 s`, `C5BC5C6ECBE22BBD...` | `kenney_impact-sounds/Audio/impactMetal_light_001.ogg` (`HP 220 Hz, LP 8500 Hz`) | **`14,266 B`**, **`0.161 s`**, peak `0.6200`, RMS `0.0945`, `clips=0`, **`F8270B074F2ADA1C...`** |

- **Umumiy Natija:** `134,036 B -> 127,426 B` (`-6,610 B` diskda); barchasi `44,100 Hz`, `1 ch` (mono), `16-bit PCM`, `clips = 0`.
- **`CreditsMenu` & `ASSET_CREDITS.md`:** `Snake (F8 Studios)` faol audio kreditlaridan chiqarilib, Kenney **CC0 1.0** `78 mono 44.1 kHz WAV derivatives` tarzida yangilandi.
