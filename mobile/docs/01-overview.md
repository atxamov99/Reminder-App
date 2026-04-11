# Reminder App — Umumiy Tavsif

## Loyiha haqida

Reminder App — Flutter bilan qurilgan Android eslatma ilovasi. Foydalanuvchilar eslatmalar yaratadi, vaqt belgilaydi, va alarm orqali xabardor bo'ladi.

## Texnologiyalar

| Qatlam | Texnologiya |
|--------|-------------|
| Mobile | Flutter 3.x (Dart) |
| Backend (demo) | Node.js + Express + JSON fayl |
| Backend (real) | Ishlab chiqilmoqda |
| Bildirishnoma | flutter_local_notifications |
| Holat boshqaruvi | Provider |
| Saqlash | shared_preferences (lokal), REST API (server) |

## Papka tuzilmasi

```
mobile/
├── lib/
│   ├── main.dart
│   ├── models/         # Reminder modeli
│   ├── providers/      # AuthProvider, ReminderProvider, ThemeProvider
│   ├── screens/        # Barcha ekranlar
│   ├── services/       # NotificationService, ApiService, SoundService
│   ├── theme/          # AppTheme, GlassComponents
│   └── widgets/        # ReminderCard, GlassCard, SoundPickerSheet
├── assets/
│   └── sounds/         # Asset ovozlar (mp3)
└── docs/               # Hujjatlar (siz hozir o'qiyotgan papka)
```

## Versiyalar

| Versiya | Tavsif |
|---------|--------|
| v1.0 | Asosiy CRUD, bildirishnoma, login/register |
| v2.0 | Liquid Glass UI, musiqa tizimi, snooze, repeat, kategoriya |

## Bog'liq hujjatlar

- [Design System](./02-design-system.md)
- [Musiqa Tizimi](./03-sound-music.md)
- [Funksiyalar](./04-features.md)
- [Ekranlar](./05-screens.md)
- [Tema](./06-theme.md)
- [Backend Rejasi](./07-backend-plan.md)
