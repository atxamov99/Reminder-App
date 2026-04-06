import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reminder_app/theme/app_colors.dart';

void main() {
  test('AppColors light primary is iOS blue', () {
    expect(AppColors.lightPrimary, const Color(0xFF007AFF));
  });

  test('AppColors dark primary is iOS dark blue', () {
    expect(AppColors.darkPrimary, const Color(0xFF0A84FF));
  });
}
