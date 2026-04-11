# Backend Rejasi

## Joriy Holat (Demo Backend)

Hozirgi backend — ishlab chiqish maqsadida yaratilgan demo versiya:

| Xususiyat | Joriy holat |
|-----------|-------------|
| Texnologiya | Node.js + Express |
| Saqlash | JSON fayllar (`data/users.json`, `data/reminders.json`) |
| Auth | JWT + bcrypt |
| Miqyoslanish | Yo'q (bir nechta foydalanuvchi uchun) |
| Real-time | Yo'q |
| Push notification | Yo'q (faqat lokal) |

## Lokal Saqlash Strategiyasi

Demo backend yuqori yuklanmasligi uchun quyidagi ma'lumotlar **faqat qurilmada** saqlanadi:

| Ma'lumot | Saqlash joyi |
|----------|-------------|
| Musiqa/ovoz tanlovi | `shared_preferences` |
| Kategoriyalar | `shared_preferences` (JSON) |
| Takrorlanish turi | Reminder modelida lokal field |
| Tema rejimi | `shared_preferences` |
| Foydalanuvchi musiqasi | Fayl yo'li `shared_preferences`da |

## API Chaqiriqlar (Hozir)

Faqat minimal API chaqiriqlar saqlanadi:

```
POST /auth/login        — kirish
POST /auth/register     — ro'yxat
GET  /reminders         — eslatmalar ro'yxati
POST /reminders         — yangi eslatma
PUT  /reminders/:id     — tahrirlash
DELETE /reminders/:id   — o'chirish
PATCH /reminders/:id    — bajarildi toggle
```

**Yangi API chaqiriqlar qo'SHILMAYDI** — kategoriya, musiqa, tema sync yo'q.

## Real Backend Rejalari

Real backend tayyor bo'lganda quyidagilar qo'shiladi:

### Auth kengaytmalar
- Refresh token mexanizmi
- OAuth (Google, Apple)
- Parolni tiklash

### Reminder kengaytmalar
- `soundId`, `soundPath` maydonlari
- `repeatType`, `repeatUntil` maydonlari
- `categoryId` maydoni

### Kategoriyalar API
```
GET    /categories
POST   /categories
DELETE /categories/:id
```

### Bildirishnoma (Server-side)
- Firebase Cloud Messaging (FCM)
- Server'dan push yuborish
- Ko'p qurilma qo'llab-quvvatlash

### Statistika API
```
GET /stats/weekly
GET /stats/monthly
```

## Migration Strategiyasi

Demo → Real backend o'tishda:

1. `ApiService`dagi `baseUrl` o'zgartiriladi
2. Lokal `shared_preferences` ma'lumotlari serverga ko'chiriladi (bir martalik sync)
3. Yangi endpoint'lar `ApiService`ga qo'shiladi
4. Lokal saqlash → server saqlash (asta-sekin)

## Muhim Eslatma

> Demo backend bilan ishlashda hech qachon:
> - Katta fayllar yuklash
> - Real-time polling qilish
> - Ko'p simultaneous API chaqiriq
> 
> Barcha yangi funksiyalar **lokal birinchi** tamoyilida qurilgan.
