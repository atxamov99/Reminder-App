# 📱 Reminder App — Flutter Mobile

## 🧠 Overview
Mavjud backend bilan ishlovchi cross-platform mobil ilova (Flutter).

---

## ⚙️ Stack
- Flutter (Dart)
- Provider (state management)
- http (API calls)
- shared_preferences (JWT saqlash)
- flutter_local_notifications (bildirishnomalar)
- intl (sana formatlash)

---

## 📁 Structure
```
mobile/
  ├── lib/
  │   ├── main.dart
  │   ├── models/
  │   │   └── reminder.dart
  │   ├── providers/
  │   │   ├── auth_provider.dart
  │   │   └── reminder_provider.dart
  │   ├── screens/
  │   │   ├── login_screen.dart
  │   │   ├── register_screen.dart
  │   │   ├── home_screen.dart
  │   │   └── add_reminder_screen.dart
  │   ├── services/
  │   │   ├── api_service.dart
  │   │   └── notification_service.dart
  │   └── widgets/
  │       └── reminder_card.dart
  ├── android/
  │   └── app/src/main/AndroidManifest.xml
  └── pubspec.yaml
```

---

## 🔌 API
Mavjud backend API ga ulanadi:
```
POST /auth/login
POST /auth/register
GET  /reminders
POST /reminders
DELETE /reminders/:id
```

`api_service.dart` dagi `baseUrl` ni o'zgartiring:
```dart
// Android emulator
static const String baseUrl = 'http://10.0.2.2:5000';

// iOS simulator
static const String baseUrl = 'http://localhost:5000';

// Real qurilma
static const String baseUrl = 'http://YOUR_IP:5000';
```

---

## 🔔 Notifications
- `flutter_local_notifications` — scheduled notification
- Eslatma vaqtida sound + alert
- Android va iOS da ishlaydi

---

## 🎨 UI
- Material 3 design
- Dark mode (system sozlamasiga qarab)
- Responsive layout

---

## 🔐 Auth
- JWT `shared_preferences` da saqlanadi
- App ochilganda token tekshiriladi (auto-login)
- Logout — tokenni o'chiradi

---

## 📦 Setup

### 1. Flutter o'rnatish
```
https://docs.flutter.dev/get-started/install
```

### 2. Dependencylar
```bash
cd mobile
flutter pub get
```

### 3. Ishga tushirish
```bash
flutter run
```

---

## 🚀 Build

### Android APK
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

---

## 📈 Future
- Offline mode (local DB)
- Widget support
- Biometric auth
- Dark/Light theme toggle
