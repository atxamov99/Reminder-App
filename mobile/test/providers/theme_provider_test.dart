import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reminder_app/providers/theme_provider.dart';

void main() {
  test('ThemeProvider default mode is system', () {
    final provider = ThemeProvider();
    expect(provider.mode, ThemeMode.system);
  });

  test('ThemeProvider setMode changes mode', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ThemeProvider();
    await provider.setMode(ThemeMode.dark);
    expect(provider.mode, ThemeMode.dark);
  });
}
