# Reminder App — Kelajakdagi Yangiliklar

## 1. Widget (Home Screen Widget)
Android va iOS home screen'iga qo'yiladigan mini-widget.
- Eng yaqin eslatmani ko'rsatadi
- To'g'ridan-to'g'ri widgetdan bajarildi deb belgilash
- Qolgan vaqtni real-time yangilab turadi

---

## 2. Eslatmalarni Takrorlash (Backend bilan sinxronlash)
Hozir `repeatType` faqat lokal saqlanadi.
- `once`, `daily`, `weekly`, `monthly` — backendga ham yuboring
- Haftalik takrorlanishda qaysi kunlar tanlash (Du, Se, Ch...)
- Muayyan sanagacha takrorlash imkoni

---

## 3. Eslatma Guruhlari / Papkalar
Kategoriyalar bor, lekin ko'rinmaydi.
- Papka ko'rinishida guruhlash (Ish, Shaxsiy, Salomatlik...)
- Har bir papka o'z rangi va ikoniga ega
- Papka bo'yicha filtrlash

---

## 4. Snooze (Keyinroq Eslatish)
Bildirishnoma kelganda "10 daqiqadan keyin eslatib tur" tugmasi.
- 5, 10, 30 daqiqa yoki 1 soat variantlari
- Bildirishnoma action button sifatida

---

## 6. Ovozli Eslatma Yaratish
- Mikrofon tugmasini bosib, gapiring — AI matnni tushunib eslatma yaratadi
- "Ertaga soat 3 da shifokorga boring" deb gapirsa, avtomatik to'ldiriladi

---

## 7. Countdown Widget (Ekran ichida)
- Muhim sanaga (tug'ilgan kun, imtihon) qancha qolganini ko'rsatuvchi maxsus karta
- Animatsiyali countdown timer

---

## 8. Statistika Yaxshilash
Hozir statistika ekrani bor, lekin kengaytirish mumkin:
- Haftalik/oylik faollik grafigi (bar chart)
- Eng ko'p bajarilgan kategoriya
- "Streak" — ketma-ket bajarilgan kunlar soni
- Eng productiv vaqt (soat bo'yicha heatmap)

---

## 9. Aqlli Tavsiyalar (AI)
- Tez-tez qo'shiladigan eslatmalar asosida tavsiya berish
- "Har dushanba dori ichasiz, eslatma qo'shaylikmi?" deb so'rash
- Kech qolgan eslatmalarni avtomatik keyinroqqa surish taklifi

---

## 10. Offline Rejim
Hozir internet bo'lmasa ishlamaydi.
- Lokal SQLite bazasida saqlash
- Internet kelganda backendga sinxronlash
- Offline holatda ham to'liq funksionallik

---

## 12. Eslatma Shablonlari (Templates) — Kengaytirish
Hozir `templates_sheet.dart` bor.
- Foydalanuvchi o'z shablonlarini yaratib saqlashi
- Shablonlarni boshqaruv ekrani
- Ko'p ishlatiladigan shablonlar reytingi

---

## 13. Dark/Light Mode Yaxshilash
- Scheduled dark mode (kechqurun avtomatik qorayadi)
- Batareya tejash rejimi (OLED qora fon)
- Rang sxemalarini tanlash (Blue, Purple, Green...)

---

## 14. Bildirishnoma Dizayni
- Katta bildirishnomada eslatma matni + tugmalar
- Rasm qo'shish imkoni (masalan, dori rasmi)
- Custom bildirishnoma ovozi ilovadan o'rnatiladi


---

## Ustuvorlik Tartibi (Tavsiya)

| # | Yangilik | Qiyinlik | Foyda |
|---|----------|----------|-------|
| 1 | Offline rejim | O'rta | Yuqori |
| 2 | Snooze | Oson | Yuqori |
| 3 | Takrorlashni backendga ulash | O'rta | Yuqori |
| 4 | Statistika grafiklari | Oson | O'rta |
| 5 | Ovozli eslatma | Qiyin | Yuqori |
| 6 | Home screen widget | Qiyin | Yuqori |
