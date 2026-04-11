# Ekranlar Tavsifi

## 1. SplashScreen (yangi)

**Maqsad:** Ilova yuklanayotganda ko'rinadigan boshlang'ich ekran.

```
┌──────────────────┐
│                  │
│                  │
│    [Logo/Icon]   │
│   Reminder App   │
│                  │
│  [Loading bar]   │
└──────────────────┘
```

- Gradient fon (to'liq ekran)
- Markazda animatsiyali logo (scale + fade in)
- `SharedPreferences`dan token tekshirish
- Token bor → HomeScreen, yo'q → LoginScreen

---

## 2. LoginScreen

**Mavjud holat:** Oddiy form, Material Design
**Yangi dizayn:**

```
┌──────────────────┐
│   [Gradient fon] │
│                  │
│  🔔 Reminder App │  ← Logo + nom, fade in
│                  │
│ ┌──────────────┐ │
│ │  [Glass Card]│ │
│ │  Email       │ │
│ │  Parol       │ │
│ │  [Kirish]    │ │
│ │  Ro'yxatdan  │ │
│ └──────────────┘ │
└──────────────────┘
```

- Glass card ichida form
- Kirish animatsiyasi: slide up + fade
- Input focus'da border yonib ketadi (glow effect)

---

## 3. RegisterScreen

LoginScreen bilan bir xil uslub. Qo'shimcha: Ism field.

---

## 4. HomeScreen

**Eng muhim ekran — to'liq qayta dizayn.**

```
┌──────────────────────┐
│ [Glass AppBar]       │
│ Eslatmalarim  ☀️ 🔍  │
├──────────────────────┤
│ [Glass Stats Banner] │
│  📋 12   📅 3   ✅8  │
├──────────────────────┤
│ [Glass Segmented]    │
│ Barchasi|Kutilmoqda|✓│
├──────────────────────┤
│                      │
│  [GlassCard]         │  ← swipe left = delete
│  🔔 Dori ichi...     │     swipe right = done
│  ☀️ Bugun 09:00      │
│  🎵 Ocean Waves      │
│                      │
│  [GlassCard]         │
│  💼 Meeting          │
│  📅 Ertaga 14:00     │
│                      │
├──────────────────────┤
│  [Glass Bottom Nav]  │  ← floating pill
│   🏠    ➕    ⚙️     │
└──────────────────────┘
```

**Yangiliklar:**
- Swipe actions (chapga o'chirish, o'ngga bajarildi)
- Musiqa ikonkasi karta ichida
- Kategoriya rangli tag
- Animatsiyali counter (stats)
- Qidiruv — AppBar'da 🔍 bosganda kengayadi
- BottomNav: Home, Add (+), Settings

---

## 5. AddReminderScreen

```
┌──────────────────────┐
│ ← Yangi eslatma      │
├──────────────────────┤
│  [Glass Card]        │
│  📝 Sarlavha *       │
│  ─────────────────   │
│  📋 Tavsif           │
│  ─────────────────   │
│  📅 Sana    🕐 Vaqt  │
│  ─────────────────   │
│  🔁 Bir marta     >  │  ← repeat picker
│  ─────────────────   │
│  🏷️ Umumiy        >  │  ← kategoriya
│  ─────────────────   │
│  🎵 Classic Alarm >  │  ← ovoz picker
│                      │
│  [Glass Save Button] │
└──────────────────────┘
```

**Yangiliklar:**
- Repeat tanlash → bottom sheet (Once/Daily/Weekly)
- Kategoriya tanlash → bottom sheet (emoji + rang)
- Ovoz tanlash → SoundPickerSheet

---

## 6. EditReminderScreen

AddReminderScreen bilan bir xil, ammo mavjud ma'lumotlar to'ldirilgan holda.

---

## 7. SoundPickerSheet (yangi)

```
┌──────────────────────┐
│  ▬  Ovoz tanlang     │
├──────────────────────┤
│ [Asset][Tizim][Mening│
├──────────────────────┤
│ 🔔 Classic Alarm  ▶ ✓│
│ 🌊 Ocean Waves    ▶  │
│ 🌿 Forest Birds   ▶  │
│ ☔ Rain Drops     ▶  │
│ 🎵 Gentle Bell    ▶  │
│ 📳 Faqat Vibrasiya   │
├──────────────────────┤
│     [Saqlash]        │
└──────────────────────┘
```

---

## 8. SettingsScreen (yangi)

```
┌──────────────────────┐
│ ← Sozlamalar         │
├──────────────────────┤
│  [Glass Card]        │
│  Interfeys           │
│  ─────────────────   │
│  ☀️ Tema    [toggle] │
│  ─────────────────   │
│  Hisob               │
│  ─────────────────   │
│  👤 Foydalanuvchi    │
│  🚪 Chiqish          │
│  ─────────────────   │
│  Ilova haqida        │
│  ─────────────────   │
│  📱 Versiya: 2.0.0   │
└──────────────────────┘
```

Logout HomeScreen'dan olib, SettingsScreen'ga ko'chiriladi.
