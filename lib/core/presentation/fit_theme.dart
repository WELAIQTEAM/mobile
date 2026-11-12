import 'package:flutter/material.dart';

abstract final class FitColors {
  static const background = Color(0xFF0C0C10);
  static const surface = Color(0xFF1A191F);
  static const surfaceSoft = Color(0xFF232128);
  static const primary = Color(0xFFB81A3D);
  static const accent = Color(0xFFE06B85);
  static const text = Color(0xFFF5F5F7);
  static const muted = Color(0xFFA6A1AD);
  static const border = Color(0x22FFFFFF);
}

ThemeData fitTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  fontFamily: 'Sora',
  fontFamilyFallback: const ['Manrope'],
  scaffoldBackgroundColor: FitColors.background,
  colorScheme: const ColorScheme.dark(
    primary: FitColors.primary,
    surface: FitColors.surface,
    onSurface: FitColors.text,
  ),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.15,
    ),
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    bodyMedium: TextStyle(fontSize: 14, color: FitColors.muted),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: FitColors.primary,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(58),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: FitColors.surfaceSoft,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: FitColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: FitColors.border),
    ),
  ),
);
