import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import '../models/sound_option.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _platform = MethodChannel('reminder_app/battery');

  static Future<void> init() async {
    tz_data.initializeTimeZones();
    final timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (_) {},
    );

    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidImpl != null) {
      await androidImpl.requestNotificationsPermission();
      await androidImpl.requestExactAlarmsPermission();

      // Silent channel — ovoz AlarmManager + MediaPlayer orqali chiqadi (MIUI bypass)
      await androidImpl.createNotificationChannel(
        const AndroidNotificationChannel(
          'reminder_v7_silent',
          'Eslatma (ovoz alohida)',
          description: 'Eslatmalar bildirishnomalari',
          importance: Importance.max,
          playSound: false,
          enableVibration: true,
        ),
      );

      // Faqat vibrasiya
      await androidImpl.createNotificationChannel(
        const AndroidNotificationChannel(
          'reminder_v7_vibration_only',
          'Faqat vibrasiya',
          description: 'Ovozsiz eslatmalar',
          importance: Importance.max,
          playSound: false,
          enableVibration: true,
        ),
      );
    }

    if (Platform.isAndroid) {
      try {
        await _platform.invokeMethod('requestIgnoreBatteryOptimizations');
      } catch (_) {}
    }
  }

  // Asset sound IDs that use raw resources (AlarmManager plays these directly)
  static const _assetSoundIds = {
    'classic_alarm', 'ocean_waves', 'forest_birds', 'rain_drops', 'gentle_bell',
  };

  /// soundPath for AlarmManager: for system sounds pass systemUri, for custom pass customPath
  static String? _alarmSoundPath(String soundId, String? soundPath) {
    if (_assetSoundIds.contains(soundId)) return null; // raw resource, no path needed
    final sys = SoundOption.systemSounds.where((s) => s.id == soundId).toList();
    if (sys.isNotEmpty) return sys.first.systemUri;
    return soundPath; // custom
  }

  static Future<void> schedule(
    int id,
    String title,
    String? body,
    DateTime dateTime, {
    String soundId = 'system_alarm',
    String? soundPath,
    String repeatType = 'once',
  }) async {
    if (dateTime.isBefore(DateTime.now())) return;

    final isVibOnly = soundId == 'vibration_only';

    // For non-vibration sounds: schedule AlarmManager to play sound via MediaPlayer
    // This bypasses MIUI notification channel sound restrictions
    if (!isVibOnly && Platform.isAndroid) {
      final alarmSoundPath = _alarmSoundPath(soundId, soundPath);
      try {
        await _platform.invokeMethod('scheduleSound', {
          'notifId': id,
          'soundId': soundId,
          'soundPath': alarmSoundPath,
          'triggerAtMillis': dateTime.millisecondsSinceEpoch,
        });
      } catch (e) {
        debugPrint('scheduleSound error: $e');
      }
    }

    // Schedule the visual notification (silent — sound handled by AlarmManager)
    final androidDetails = AndroidNotificationDetails(
      isVibOnly ? 'reminder_v7_vibration_only' : 'reminder_v7_silent',
      isVibOnly ? 'Faqat vibrasiya' : 'Eslatma (ovoz alohida)',
      channelDescription: 'Eslatmalar bildirishnomalari',
      importance: Importance.max,
      priority: Priority.high,
      playSound: false,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 500, 200, 500, 200, 500]),
      fullScreenIntent: true,
      category: AndroidNotificationCategory.reminder,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(
        sound: 'default',
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final tzDateTime = tz.TZDateTime.from(dateTime, tz.local);

    if (repeatType == 'daily') {
      await _plugin.zonedSchedule(
        id, title, body ?? 'Eslatma vaqti keldi!',
        tzDateTime, details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } else if (repeatType == 'weekly') {
      await _plugin.zonedSchedule(
        id, title, body ?? 'Eslatma vaqti keldi!',
        tzDateTime, details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } else {
      await _plugin.zonedSchedule(
        id, title, body ?? 'Eslatma vaqti keldi!',
        tzDateTime, details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  static Future<void> cancel(int id) async {
    await _plugin.cancel(id);
    if (Platform.isAndroid) {
      try {
        await _platform.invokeMethod('cancelSound', {'notifId': id});
      } catch (_) {}
    }
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
    // Individual cancels are not possible for all — AlarmManager alarms expire naturally
  }
}
