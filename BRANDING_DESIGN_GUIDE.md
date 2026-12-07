# BRANDING_DESIGN_GUIDE.md — CYBER RUNNER Vizual Identifikatsiya Qo‘llanmasi

**Loyiha:** `CYBER RUNNER — THE LAST RESISTANCE`  
**Konseptsiya:** *Cyborg Helmet Emblem + Dual-Tone Neon Visor* (100% Original Geometrik Vektor San’at)

---

## 1. Rang Palitrasi

| Rol | Nom | HEX | `Color()` (Godot) | Ishlatilishi |
|---|---|---|---|---|
| **Asosiy Fon** | Deep Obsidian Void | `#080B19` | `Color(0.03137, 0.04314, 0.09804, 1)` | Boot splash `bg_color`, Adaptive background & icon asosi |
| **Ikkilamchi Qorong‘i** | Deep Cyber Indigo | `#0F172A` | `Color(0.05882, 0.09020, 0.16471, 1)` | Dubulg‘a ichki soyasi va fon qatlamlar |
| **Asosiy Aktsent** | Neon Cyber Cyan | `#00E5FF` | `Color(0.0, 0.89804, 1.0, 1)` | Chap vizor nuri, energiya trassalari, ramka nuri |
| **Ikkilamchi Aktsent** | Electric Violet | `#8B5CF6` | `Color(0.54510, 0.36078, 0.96471, 1)` | Vizor gradyenti, kiber-antenna & atmosfera |
| **Energiya Aktsenti** | Hot Neon Magenta | `#D946EF` | `Color(0.85098, 0.27451, 0.93725, 1)` | O‘ng vizor aktsenti & *THE LAST RESISTANCE* chizig‘i |
| **Metall Shlem** | Brushed Slate Titanium | `#334155` | `Color(0.20000, 0.25490, 0.33333, 1)` | Kiber-dubulg‘a qirralari va mexanik plastinalar |

---

## 2. Ikonka Kompozitsiyasi va Xavfsiz Zona (Android Adaptive Icon Standarti)

- **Canvas:** `432×432` px (`108×108 dp` @ `xxxhdpi`).
- **Safe Zone:** Markaziy `66%` (`285×285` px diametrli aylana — chetidan `~73.5 px` bo‘shliq).
- **Qatlamlar:**
  1. **Background (`adaptive_background.png`):** Radial indigo-obsidian gradyent + past kontrastli mikro-sxema chiziqlari va burchak kiber-qavslar (`alpha = false`).
  2. **Foreground (`adaptive_foreground.png`):** Shaffof fon ustida markazlashtirilgan Kiborg dubulg‘asi, cyan-magenta split vizor va ko‘krak medalyon shakli; hech bir pikseli tashqi `12 px` chekkaga chiqmaydi (`alpha = true`).
  3. **Monochrome (`adaptive_monochrome.png`):** Android 13+ *Themed Icons* uchun yuqori kontrastli oq siluet kesmasi (`alpha = true`, o‘tkir vizor bo‘shlig‘i bilan).
  4. **Legacy / Desktop (`app_icon.png`):** `512×512` px to‘liq kvadrat tarkibda `adaptive_background` + `adaptive_foreground` kombinatsiyasi (`alpha = false`, `32–192 px` o‘lchamlarda o‘qilishi saqlanadi).

---

## 3. Boot Splash & Multi-Aspect Xulqi

- **Master Fayl:** `assets/branding/boot_splash.png` (`1280×720`, `16:9`, to‘liq shaffof emas).
- **Godot Sozlamasi:** `stretch_mode = 1` (`Keep`), `use_filter = true`, `bg_color = #080B19`.
- **Ko‘p Ekranli Moslashuv:** Markaziy `780×420` zona ichida kiborg gerbi va `CYBER RUNNER / THE LAST RESISTANCE` matni joylashgan; tashqi hoshiyalar `#080B19` bilan silliq tutashgani uchun `20:9` (`2400×1080`), `16:9` (`1280×720`) va `4:3` (`2048×1536`) ekranlarda hech qanday kesilish yoki cho‘zilishsiz chiroyli hoshiya beradi.
