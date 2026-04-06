import 'package:flutter/material.dart';
import 'app_colors.dart';

class GlassDecoration {
  GlassDecoration._();

  static BoxDecoration card({required bool isDark, double radius = 20}) {
    return BoxDecoration(
      color: isDark ? AppColors.darkSurfaceGlass : AppColors.lightSurfaceGlass,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  static BoxDecoration pill({required bool isDark}) {
    return BoxDecoration(
      color: isDark ? AppColors.darkSurfaceGlass : AppColors.lightSurfaceGlass,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.4 : 0.12),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }
}
