import 'package:material_ui/material_ui.dart';

/// Colours and sizes of the Figma design system.
abstract final class AppColors {
  static const green = Color(0xFF2E7D32);
  static const greenDark = Color(0xFF1B5E20);
  static const greenLight = Color(0xFFE8F5E9);
  static const gold = Color(0xFFF9A825);
  static const background = Color(0xFFF7F9F4);
  static const ink = Color(0xFF1C1C1C);
  static const muted = Color(0xFF5F6B5F);
  static const danger = Color(0xFFC62828);
}

ThemeData appTheme(Locale locale) {
  final urdu = locale.languageCode == 'ur';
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
  const corner = BorderRadius.all(Radius.circular(12));
  final button = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size.fromHeight(52)),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: corner),
    ),
    textStyle: WidgetStatePropertyAll(
      text(16, FontWeight.w600).copyWith(
        fontFamily: urdu ? 'NotoNastaliqUrdu' : 'Roboto',
        height: urdu ? 1.6 : null,
      ),
    ),
  );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: urdu ? 'NotoNastaliqUrdu' : null,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: TextTheme(
      headlineSmall: text(24, FontWeight.w700),
      titleLarge: text(20, FontWeight.w700),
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
        borderRadius: corner,
        side: BorderSide(color: Color(0xFFDBE2D6)),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: corner),
      errorMaxLines: 3,
      helperMaxLines: 3,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
