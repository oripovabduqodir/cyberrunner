# GAME_DESIGN_DOCUMENT.md — CYBER RUNNER — THE LAST RESISTANCE To‘liq GDD (`v1.0.1`)

**O‘yin nomi:** `CYBER RUNNER — THE LAST RESISTANCE`  
**Janr:** 2D Action Platformer (Cyberpunk Pixel Art)  
**Platformalar:** Android (`ARM64-v8a`, `Sensor Landscape`) va Windows (`1280×720`)  
**UI Tili:** O‘zbekcha (`O‘YNASH`, `DARAJANI TANLASH`, `SOZLAMALAR`, `MUALLIFLAR`)

---

## 1. Dunyo va Syujet (2077)

2077-yilda futuristik megapolis avtonom robotlar va markaziy AI boshqaruv tarmog‘i tomonidan egallab olingan. Kiber-kuchaytirilgan qarshilik jangchisi (**Cyber Runner**) Neon Shahar ko‘chalaridan Maxfiy Yerosti Laboratoriyasi orqali Boshqaruv Minorasiga kirib, tizim markazi **OMEGA-X** ni yo‘q qilishi lozim.

---

## 2. Qahramon Mexanikasi va Balans

| Parametr | Qiymat |
|---|---|
| **Asosiy harakat tezligi** | `300 px/s` |
| **Fizika chastotasi** | `60 Hz` (`physics_ticks_per_second=60`) |
| **Sakrash qulayligi** | `Coyote Time = 0.12 s`, `Jump Buffer = 0.18 s`, `Double Jump` |
| **Dash (`TEZLAN`)** | `0.16 s` jangovar i-frames (`EN` sarfi; jarlik va tuzoqlar istisno) |
| **Sog‘liq & Energiya** | `100 HP`, `100 EN`, `knockback_lock = 0.12 s` |
| **`PLAZMA TO‘PPONCHA`** | `18` zarar, `0.25 s` interval (`72` Burst / `54.68` Sustained DPS), `12/48` o‘q, `1.2 s` reload (`360°` aim) |
| **`CyberBlade` (`KESISH`)** | `45` zarar, `0.45 s` cooldown (`100 DPS`), devor LOS himoyasi |

---

## 3. Dushmanlar va Boss (`OMEGA-X`)

| Dushman | HP | Zarar | Ball | Xulq-atvor |
|---|---|---|---|---|
| **PatrolRobot** | `60` | `15` | `100` | `120°` FOV, `60 px` orqa sezish, `PATROL/CHASE/ATTACK/SEARCH/RETURN` |
| **AttackDrone** | `40` | `10` | `150` | Uchuvchi patrul, `180..260 px` optimal masofa, off-screen pauza |
| **SecurityTurret** | `80` | `20` | `200` | Statsionar minora, `0.60 s` lazer ogohlantirish, real-vaqt LOS |
| **EliteRobot** | `120` | `25` | `300` | `140°` FOV, `0.38 s` hyper-armor ogohlantirish, `0.75 s` stun-lock himoyasi |
| **OMEGA-X (Boss)** | `1000` | Fasega qarab | `5000` | 3 faza: `1-FAZA — HIMOYA REJIMI` -> `2-FAZA — HUJUM REJIMI` -> `3-FAZA — ORTIQCHA YUKLAMA` |

---

## 4. Darajalar Dizayni

1. **`1-DARAJA — NEON SHAHAR` (`9,216 px`):** 5 hudud, `8` One-Way ko‘prik, elektr/lazer tuzoqlar, `3` Chekpoint.
2. **`2-DARAJA — MAXFIY LABORATORIYA` (`10,880 px`):** 6 hudud, `12` dushman (`880 HP`), `3` harakatlanuvchi platforma, toksik/lazer tuzoqlar, **`Kalit Karta` + Xavfsizlik Eshigi** bulkhead bilan.
3. **`3-DARAJA — SO‘NGGI JANG` (`4,960 px`):** Minora kirish koridori (`One-Way` catwalklar), `Pre-Boss Checkpoint` va yopiq **OMEGA-X** arenasi (`Frame-0` o‘lim tozalash + Boss Retry anti-farming).

---

## 5. Mobil UX, O‘zbekcha UI, Audio va Game Feel

- **Mobil UX:** `VirtualJoystick` (`188×188 px`, `max_radius=74`, `deadzone=0.15`, `hit_margin=20`), Action tugmalar (`OTISH 104×104`, `SAKRA 100×100`, `TEZLAN 88×88`, `KESISH 88×88`, `QAYTA 80×80`, `PAUZA 76×72`), default `Touch Scale = 115%`, `Drag-to-Aim` va `Auto Aim`.
- **UI & Lokalizatsiya:** Barcha ko‘rinadigan matnlar o‘zbek tilida (`O‘YNASH`, `DARAJANI TANLASH`, `SOZLAMALAR`, `MUALLIFLAR`, `O‘YIN TUGADI`, `G‘ALABA`).
- **Audio & Game Feel:** `78` ta `CC0` WAV + `3` ta `CC BY 4.0` OGG; `GameFeelManager` hitstop/shake + `Reduced Flash`; `8.2.5–8.2.7` qo‘shimcha audio bosqichlari `DEFERRED`.
