import 'package:flutter_test/flutter_test.dart';
import 'package:reminder_app/models/sound_option.dart';

void main() {
  test('SoundOption.assetSounds returns 6 items', () {
    expect(SoundOption.assetSounds.length, 6);
  });

  test('vibration_only has no assetPath', () {
    final vib = SoundOption.assetSounds.firstWhere((s) => s.id == 'vibration_only');
    expect(vib.assetPath, isNull);
  });

  test('rawResourceName extracts filename without extension', () {
    final alarm = SoundOption.assetSounds.firstWhere((s) => s.id == 'classic_alarm');
    expect(alarm.rawResourceName, 'classic_alarm');
  });
}
