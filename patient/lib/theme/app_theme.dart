import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF0D5C6A);
  static const primaryPressed = Color(0xFF0A4955);
  static const aqua = Color(0xFF26B3BD);
  static const tealTint = Color(0xFFE8F6F7);
  static const accent = Color(0xFFF97E4E);
  static const accentTint = Color(0xFFFFF1EA);
  static const bg = Color(0xFFF6FAFB);
  static const surface = Colors.white;
  static const ink = Color(0xFF0F1F24);
  static const slate = Color(0xFF55666C);
  static const line = Color(0xFFE3ECEE);
  static const success = Color(0xFF16A34A);
  static const successTint = Color(0xFFE7F6EC);
  static const warning = Color(0xFFD97706);
  static const warningTint = Color(0xFFFEF3C7);
  static const error = Color(0xFFDC2626);
  static const errorTint = Color(0xFFFDECEC);
  static const star = Color(0xFFF5B73B);
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      error: AppColors.error,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardTheme(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary, width: 1.6)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.error)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: AppColors.primary, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    textTheme: base.textTheme.copyWith(
      headlineMedium: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 30, height: 1.15),
      titleLarge: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 22),
      titleMedium: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700, fontSize: 16),
      bodyMedium: const TextStyle(color: AppColors.slate, fontSize: 15, height: 1.45),
      bodySmall: const TextStyle(color: AppColors.slate, fontSize: 13, height: 1.4),
    ),
  );
}
