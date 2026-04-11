# Mobile Improvements Design — v2.0

**Sana:** 2026-04-06
**Muallif:** Abdulaziz
**Holat:** Tasdiqlangan ✅

---

## Xulosa

Reminder App Flutter ilovasini iOS 26 "Liquid Glass" uslubida to'liq qayta dizayn qilish va yangi funksiyalar qo'shish. Demo backend yuklanmasligi uchun barcha yangi ma'lumotlar `shared_preferences`da lokal saqlanadi.

---

## Maqsadlar

1. iOS 26 Liquid Glass uslubiga yaqin vizual dizayn
2. Light / Dark tema almashtirish
3. Musiqa/ovoz tizimi (asset + tizim + foydalanuvchi)
4. Lokal funksiyalar: snooze, repeat, kategoriya, qidiruv
5. `mobile/docs/` papkasida to'liq hujjatlashtirish

---

## Tanlangan Yondashuv

**Design System + Feature Parallel (Yondashuv 3)**

Avval `AppTheme` va glass komponentlar quriladi, so'ng barcha funksiyalar shu design system ustiga quriladi. Hamma ekran bir uslubda bo'ladi.

---

## Arxitektura O'zgarishlari

### Yangi fayllar

```
lib/
├── theme/
│   ├── app_theme.dart
│   ├── app_colors.dart
│   ├── glass_decoration.dart
│   └── app_text_styles.dart
├── providers/
│   └── theme_provider.dart         # yangi
├── services/
│   └── sound_service.dart          # yangi
├── models/
│   └── sound_option.dart           # yangi
└── widgets/
    ├── glass_card.dart             # yangi
    ├── gradient_scaffold.dart      # yangi
    ├── sound_picker_sheet.dart     # yangi
    └── category_picker_sheet.dart  # yangi

assets/
└── sounds/
    ├── classic_alarm.mp3
    ├── ocean_waves.mp3
    ├── forest_birds.mp3
    ├── rain_drops.mp3
    └── gentle_bell.mp3
```

### O'zgartirilgan fayllar

```
lib/
├── main.dart                    # ThemeProvider qo'shiladi
├── models/reminder.dart         # soundId, soundPath, repeatType, categoryId
├── screens/home_screen.dart     # To'liq qayta yoziladi
├── screens/add_reminder_screen.dart   # Yangi fieldlar
├── screens/edit_reminder_screen.dart  # Yangi fieldlar
├── screens/login_screen.dart    # Liquid Glass dizayn
├── screens/register_screen.dart # Liquid Glass dizayn
├── widgets/reminder_card.dart   # GlassCard, swipe actions
├── services/notification_service.dart # soundPath parametr
└── pubspec.yaml                 # Yangi paketlar
```

### Yangi ekranlar

```
lib/screens/
├── splash_screen.dart    # yangi
└── settings_screen.dart  # yangi
```

---

## Reminder Model O'zgarishlari

```dart
class Reminder {
  // Mavjud
  final String id;
  final String title;
  final String? description;
  final DateTime dateTime;
  final bool isCompleted;

  // Yangi (lokal, backend bilan sync qilinmaydi)
  final String soundId;          // 'classic_alarm', 'system_alarm', 'custom', ...
  final String? soundPath;       // Custom musiqa yo'li
  final String repeatType;       // 'once', 'daily', 'weekly'
  final String categoryId;       // 'general', 'health', 'work', 'home', 'study'
}
```

Yangi maydonlar backend'ga yuborilmaydi — faqat lokal `shared_preferences`dan yuklash/saqlash.
bu saqlash vaqtinchalik !!!

---

## Paketlar

```yaml
# Yangi qo'shiladigan
just_audio: ^0.9.40
file_picker: ^8.0.0
path_provider: ^2.1.3
google_fonts: ^6.2.1
cupertino_icons: ^1.0.8
```

---

## Backend Ta'siri

**Nol.** Barcha yangi funksiyalar lokal ishlaydi. Demo backend'ga hech qanday yangi API chaqiriq qo'shilmaydi. Real backend tayyor bo'lganda alohida migration rejasi bor (`07-backend-plan.md`).

---

## Muvaffaqiyat Mezonlari

- [ ] Barcha ekranlar Liquid Glass uslubida
- [ ] Light/Dark tema ishlaydi va saqlanadi
- [ ] Har bir eslatmaga ovoz belgilash mumkin
- [ ] Asset ovozlar preview ishlaydi
- [ ] Foydalanuvchi o'z musiqasini qo'sha oladi
- [ ] Snooze 5/10/15 daqiqa ishlaydi
- [ ] Repeat (once/daily/weekly) ishlaydi
- [ ] Kategoriya belgilash ishlaydi
- [ ] Qidiruv ishlaydi
- [ ] Splash + Settings ekranlar mavjud
- [ ] Swipe actions ishlaydi
- [ ] `mobile/docs/` to'liq hujjatlar bilan to'ldirilgan

---

## Bog'liq Hujjatlar

- [Umumiy Tavsif](../01-overview.md)
- [Design System](../02-design-system.md)
- [Musiqa Tizimi](../03-sound-music.md)
- [Funksiyalar](../04-features.md)
- [Ekranlar](../05-screens.md)
- [Tema](../06-theme.md)
- [Backend Rejasi](../07-backend-plan.md)
