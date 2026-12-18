
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryPink = Color(0xFFE89AB5);
  static const Color lightPink = Color(0xFFF6DCE8);
  static const Color lavender = Color(0xFFB9A5D8);
  static const Color cream = Color(0xFFFFF7F5);
  static const Color warmBrown = Color(0xFF704B60);
  static const Color softText = Color(0xFF987C8B);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryPink,
      brightness: Brightness.light,
      primary: primaryPink,
      secondary: lavender,
      surface: cream,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: warmBrown,
      elevation: 0,
      centerTitle: false,
    ),
    fontFamily: 'Roboto',
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF17151C),
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryPink,
      brightness: Brightness.dark,
      primary: const Color(0xFFEBA8C2),
      secondary: const Color(0xFFC5B2E8),
      surface: const Color(0xFF24212B),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF17151C),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: const CardThemeData(
      color: Color(0xFF24212B),
      surfaceTintColor: Colors.transparent,
    ),
    fontFamily: 'Roboto',
  );
}
