import 'package:flutter/material.dart';

enum SoundType { asset, system, custom }

class SoundOption {
  final String id;
  final String name;
  final SoundType type;
  final String? assetPath;
  final String? systemUri;
  final String? customPath;
  final IconData icon;

  const SoundOption({
    required this.id,
    required this.name,
    required this.type,
    this.assetPath,
    this.systemUri,
    this.customPath,
    required this.icon,
  });

  String? get rawResourceName {
    if (type == SoundType.asset && assetPath != null) {
      return assetPath!.split('/').last.replaceAll('.mp3', '');
    }
    return null;
  }

  static const List<SoundOption> assetSounds = [
    SoundOption(
      id: 'classic_alarm',
      name: 'Classic Alarm',
      type: SoundType.asset,
      assetPath: 'assets/sounds/classic_alarm.mp3',
      icon: Icons.alarm_rounded,
    ),
    SoundOption(
      id: 'ocean_waves',
      name: 'Ocean Waves',
      type: SoundType.asset,
      assetPath: 'assets/sounds/ocean_waves.mp3',
      icon: Icons.water_rounded,
    ),
    SoundOption(
      id: 'forest_birds',
      name: 'Forest Birds',
      type: SoundType.asset,
      assetPath: 'assets/sounds/forest_birds.mp3',
      icon: Icons.park_rounded,
    ),
    SoundOption(
      id: 'rain_drops',
      name: 'Rain Drops',
      type: SoundType.asset,
      assetPath: 'assets/sounds/rain_drops.mp3',
      icon: Icons.water_drop_rounded,
    ),
    SoundOption(
      id: 'gentle_bell',
      name: 'Gentle Bell',
      type: SoundType.asset,
      assetPath: 'assets/sounds/gentle_bell.mp3',
      icon: Icons.notifications_rounded,
    ),
    SoundOption(
      id: 'vibration_only',
      name: 'Faqat Vibrasiya',
      type: SoundType.asset,
      assetPath: null,
      icon: Icons.vibration_rounded,
    ),
  ];

  static const List<SoundOption> systemSounds = [
    SoundOption(
      id: 'system_alarm',
      name: 'Default Alarm',
      type: SoundType.system,
      systemUri: 'content://settings/system/alarm_alert',
      icon: Icons.alarm_rounded,
    ),
    SoundOption(
      id: 'system_ringtone',
      name: 'Default Ringtone',
      type: SoundType.system,
      systemUri: 'content://settings/system/ringtone',
      icon: Icons.phone_rounded,
    ),
    SoundOption(
      id: 'system_notification',
      name: 'Notification Sound',
      type: SoundType.system,
      systemUri: 'content://settings/system/notification_sound',
      icon: Icons.notifications_outlined,
    ),
  ];
}
