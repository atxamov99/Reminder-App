# Funksiyalar Ro'yxati

## Mavjud Funksiyalar (v1.0)

| Funksiya | Holati | Eslatma |
|----------|--------|---------|
| Ro'yxatdan o'tish | ✅ | JWT, bcrypt |
| Kirish / Chiqish | ✅ | Token shared_preferences |
| Eslatma qo'shish | ✅ | Sarlavha, tavsif, sana/vaqt |
| Eslatma tahrirlash | ✅ | |
| Eslatma o'chirish | ✅ | Tasdiq dialog |
| Bajarildi belgilash | ✅ | Toggle |
| Filter (barchasi/kutilmoqda/bajarilgan) | ✅ | SegmentedButton |
| Statistika banner | ✅ | Jami, bugun, bajarilgan |
| Alarm bildirishnoma | ✅ | exactAllowWhileIdle |
| Xiaomi battery optimization | ✅ | Platform channel |

---

## Yangi Funksiyalar (v2.0) — Lokal

### Musiqa/Ovoz Tanlash
- Har bir eslatmaga alohida ovoz belgilash
- Asset, tizim, yoki custom musiqa
- Preview (eshitib ko'rish)
- **Saqlash:** `shared_preferences` + Reminder modelida `soundId`/`soundPath`

### Snooze (Kechiktirish)
- Bildirishnoma kelganda: 5, 10, 15 daqiqa kechiktirish
- Notification action tugmalari sifatida qo'shiladi
- **Saqlash:** yangi lokal notification schedule

### Takrorlanish (Repeat)
- Once (bir marta) — standart
- Daily (har kun) — shu vaqtda
- Weekly (har hafta) — shu kun va vaqtda
- **Saqlash:** Reminder modeliga `repeatType` field

### Kategoriya
- Emoji + nom bilan kategoriyalar
- Default: 📋 Umumiy, 💊 Sog'liq, 💼 Ish, 🏠 Uy, 📚 O'qish
- Foydalanuvchi o'z kategoriyasini qo'sha oladi
- Rangli tag ko'rinishi
- **Saqlash:** `shared_preferences` (lokal, keyinchalik backend sync)

### Qidiruv (Search)
- HomeScreen'da qidiruv tugmasi
- Sarlavha va tavsif bo'yicha filtr
- Real-time filter (mavjud listdan)
- Backend chaqiriq yo'q

### Light/Dark Tema
- ThemeProvider orqali
- `shared_preferences`da saqlanadi
- AppBar'da toggle tugmasi

---

## Kelajak Funksiyalar (v3.0) — Backend tayyor bo'lganda

> Hozirgi demo backend uchun bu funksiyalar QO'SHILMAYDI.
> Real backend tayyor bo'lganda amalga oshiriladi.

| Funksiya | Tavsif |
|----------|--------|
| Kategoriya sync | Server bilan sinxronlashtirish |
| Haftalik statistika | Grafik, progress |
| Server-side push | FCM orqali bildirishnoma |
| Ko'p qurilma | Bir hisob, bir necha telefon |
| Eslatma ulashish | Boshqa foydalanuvchiga yuborish |
| Takrorlanish (murakkab) | Oylik, maxsus kunlar |
| Arxiv | O'chirilgan eslatmalar 30 kun |

---

## Funksiya Prioritetlari

| Prioritet | Funksiya |
|-----------|----------|
| 🔴 Yuqori | Liquid Glass UI, Light/Dark tema |
| 🔴 Yuqori | Musiqa tizimi |
| 🟡 O'rta | Snooze, Repeat |
| 🟡 O'rta | Kategoriya |
| 🟢 Past | Qidiruv |
