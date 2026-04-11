# Musiqa va Ovoz Tizimi

## Arxitektura

```
SoundService (singleton)
├── playAssetSound(String assetPath)
├── playSystemSound(SystemSoundType type)
├── playCustomSound(String filePath)
├── stopSound()
└── previewSound(SoundOption option)

SoundOption (model)
├── id: String
├── name: String
├── type: SoundType (asset | system | custom)
├── path: String
└── icon: IconData
```

## Ovoz Turlari

### 1. Asset Ovozlar (ilovaga joylashtirilgan)

| ID | Nomi | Fayl | Ikonka |
|----|------|------|--------|
| `classic_alarm` | Classic Alarm | `assets/sounds/classic_alarm.mp3` | 🔔 |
| `ocean_waves` | Ocean Waves | `assets/sounds/ocean_waves.mp3` | 🌊 |
| `forest_birds` | Forest Birds | `assets/sounds/forest_birds.mp3` | 🌿 |
| `rain_drops` | Rain Drops | `assets/sounds/rain_drops.mp3` | ☔ |
| `gentle_bell` | Gentle Bell | `assets/sounds/gentle_bell.mp3` | 🎵 |
| `vibration_only` | Faqat Vibrasiya | `null` | 📳 |

### 2. Android Tizim Ovozlari

| ID | Nomi | URI |
|----|------|-----|
| `system_alarm` | Default Alarm | `content://settings/system/alarm_alert` |
| `system_ringtone` | Default Ringtone | `content://settings/system/ringtone` |
| `system_notification` | Notification | `content://settings/system/notification_sound` |

### 3. Foydalanuvchi Musiqasi

- `file_picker` paketi orqali MP3, M4A, WAV fayllar
- Tanlangan fayl yo'li `shared_preferences`ga saqlanadi
- Key: `custom_sounds_list` — JSON array
- Har bir eslatmaga bitta musiqa bog'lanishi mumkin
- Eslatma modelida `soundId` va `soundPath` fieldi

## SoundPickerSheet UI

```
┌─────────────────────────────┐
│  Ovoz tanlang               │
├─────────────────────────────┤
│  [Asset] [Tizim] [Mening]   │  ← 3 tab
├─────────────────────────────┤
│  ▶  Classic Alarm      ✓   │
│  ▶  Ocean Waves            │
│  ▶  Forest Birds           │
│  ▶  Rain Drops             │
│  ▶  Gentle Bell            │
│  📳 Faqat Vibrasiya        │
├─────────────────────────────┤
│     [Saqlash]               │
└─────────────────────────────┘
```

- Bottom sheet, `DraggableScrollableSheet`
- Har qatorda: ikonka, nom, ▶ preview, ✓ tanlangan
- "Mening" tabida: `+ Musiqa qo'shish` tugmasi (file picker)
- Qo'shilgan musiqa saqlanadi va keyingi marta ham ko'rinadi

## Bildirishnomaga Ovoz Ulash

```dart
// NotificationService.schedule() ga soundPath parametr qo'shiladi
static Future<void> schedule(
  int id,
  String title,
  String? body,
  DateTime dateTime,
  String? soundPath,  // yangi
) async { ... }
```

- Asset ovoz: `RawResourceAndroidNotificationSound('classic_alarm')`
- Tizim ovozi: `UriAndroidNotificationSound(uri)`
- Custom: `UriAndroidNotificationSound(filePath)`
- Vibrasiya only: `playSound: false, enableVibration: true`

## Paketlar

```yaml
dependencies:
  just_audio: ^0.9.40        # Preview uchun
  file_picker: ^8.0.0        # Fayl tanlash uchun
  path_provider: ^2.1.3      # Fayl saqlash uchun
```
