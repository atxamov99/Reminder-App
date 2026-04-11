# Tema Tizimi — Light / Dark / Liquid Glass

## ThemeProvider

```dart
class ThemeProvider extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> load() async { ... }     // shared_preferences dan yuklash
  Future<void> toggle() async { ... }  // almashtirish va saqlash
}
```

`main.dart` da:
```dart
MaterialApp(
  themeMode: themeProvider.mode,
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
)
```

## AppTheme Tuzilmasi

```
lib/theme/
├── app_theme.dart          # ThemeData (light + dark)
├── app_colors.dart         # Rang konstantalari
├── glass_decoration.dart   # GlassCard, GlassContainer dekoratsiyalari
└── app_text_styles.dart    # Tipografiya
```

## Light ThemeData

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.light(
    primary: Color(0xFF007AFF),
    secondary: Color(0xFF5856D6),
    surface: Colors.white,
    background: Color(0xFFF2F2F7),
  ),
  fontFamily: GoogleFonts.inter().fontFamily,
  cardTheme: CardTheme(
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
)
```

## Dark ThemeData

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.dark(
    primary: Color(0xFF0A84FF),
    secondary: Color(0xFF5E5CE6),
    surface: Color(0xFF1C1C1E),
    background: Color(0xFF0A0A0F),
  ),
  fontFamily: GoogleFonts.inter().fontFamily,
  // ... bir xil card, appbar sozlamalari
)
```

## GlassDecoration

```dart
class GlassDecoration {
  static BoxDecoration card({bool isDark = false}) => BoxDecoration(
    color: isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.white.withOpacity(0.65),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: Colors.white.withOpacity(isDark ? 0.15 : 0.4),
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
        blurRadius: 20,
        offset: Offset(0, 8),
      ),
    ],
  );
}
```

## GlassCard Widget

```dart
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double blur;

  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: GlassDecoration.card(isDark: isDark),
          padding: padding ?? EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}
```

## Gradient Fon

Barcha ekranlarda `Scaffold` o'rniga `GradientScaffold` ishlatiladi:

```dart
class GradientScaffold extends StatelessWidget {
  // body ni gradient ustiga qo'yadi
  // Light: ko'k-oq-binafsha gradient
  // Dark: qora-to'q ko'k gradient
}
```

## Tema Saqlash

- Key: `app_theme_mode`
- Qiymatlar: `'light'`, `'dark'`, `'system'`
- Ilova ochilganda `ThemeProvider.load()` chaqiriladi
