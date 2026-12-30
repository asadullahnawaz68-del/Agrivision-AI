import 'package:material_ui/material_ui.dart';

/// Colours and sizes of the Figma design system.
abstract final class AppColors {
  static const green = Color(0xFF2E7D32);
  static const greenDark = Color(0xFF1B5E20);

  /// Behind the 3D leaf.
  static const night = Color(0xFF0A1F13);
  static const forest = Color(0xFF1C5136);
  static const greenLight = Color(0xFFE8F5E9);
  static const gold = Color(0xFFF9B52B);
  static const background = Color(0xFFF5F7F4);
  static const ink = Color(0xFF142217);
  static const muted = Color(0xFF566356);
  static const danger = Color(0xFFC62828);
}

ThemeData appTheme(Locale locale) {
  final urdu = locale.languageCode == 'ur';
  final font = urdu ? 'NotoNastaliqUrdu' : 'Geist';
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
    error: AppColors.danger,
    surface: AppColors.background,
    onSurface: AppColors.ink,
  );
  // Nastaliq letters are tall, so Urdu needs more space between the lines.
  TextStyle text(double size, [FontWeight weight = FontWeight.w400]) =>
      TextStyle(fontSize: size, fontWeight: weight, height: urdu ? 2 : 1.4);
  const corner = BorderRadius.all(Radius.circular(14));
  final button = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: corner),
    ),
    textStyle: WidgetStatePropertyAll(
      text(
        16,
        FontWeight.w600,
      ).copyWith(fontFamily: font, height: urdu ? 1.6 : null),
    ),
  );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: font,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: TextTheme(
      headlineSmall: text(
        urdu ? 24 : 27,
        FontWeight.w600,
      ).copyWith(letterSpacing: urdu ? 0 : -0.7, height: urdu ? 2 : 1.2),
      titleLarge: text(20, FontWeight.w600),
      titleMedium: text(16, FontWeight.w600),
      bodyLarge: text(16),
      bodyMedium: text(16),
      bodySmall: text(13).copyWith(color: AppColors.muted),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(style: button),
    outlinedButtonTheme: OutlinedButtonThemeData(style: button),
    textButtonTheme: TextButtonThemeData(style: button),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        side: BorderSide(color: Color(0xFFDDE5DA)),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: corner),
      enabledBorder: OutlineInputBorder(
        borderRadius: corner,
        borderSide: BorderSide(color: Color(0xFF93A392)),
      ),
      errorMaxLines: 3,
      helperMaxLines: 3,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
