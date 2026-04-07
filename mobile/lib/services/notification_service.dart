import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import '../models/sound_option.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'reminders_alarm_v3';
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
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();

    if (Platform.isAndroid) {
      try {
        await _platform.invokeMethod('requestIgnoreBatteryOptimizations');
      } catch (_) {}
    }
  }

  static AndroidNotificationSound _buildSound(String soundId, String? soundPath) {
    if (soundId == 'vibration_only') {
      return const RawResourceAndroidNotificationSound('');
    }

    final assetOption = SoundOption.assetSounds.where((s) => s.id == soundId).toList();
    if (assetOption.isNotEmpty) {
      final rawName = assetOption.first.rawResourceName;
      if (rawName != null) {
        return RawResourceAndroidNotificationSound(rawName);
      }
    }

    final systemOption = SoundOption.systemSounds.where((s) => s.id == soundId).toList();
    if (systemOption.isNotEmpty && systemOption.first.systemUri != null) {
      return UriAndroidNotificationSound(systemOption.first.systemUri!);
    }

    if (soundId.startsWith('custom_') && soundPath != null) {
      return UriAndroidNotificationSound(soundPath);
    }

    return const UriAndroidNotificationSound('content://settings/system/alarm_alert');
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

    final sound = _buildSound(soundId, soundPath);
    final isVibOnly = soundId == 'vibration_only';

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      'Eslatmalar',
      channelDescription: 'Eslatmalar uchun bildirishnomalar',
      importance: Importance.max,
      priority: Priority.high,
      playSound: !isVibOnly,
      sound: isVibOnly ? null : sound,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 500, 200, 500, 200, 500]),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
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

  static Future<void> cancel(int id) async => _plugin.cancel(id);
  static Future<void> cancelAll() async => _plugin.cancelAll();
}
