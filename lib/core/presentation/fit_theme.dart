import 'package:flutter/material.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';

abstract final class FitColors {
  static const background = UiKitColors.ink950;
  static const surface = UiKitColors.charcoal900;
  static const surfaceSoft = UiKitColors.brown950;
  static const primary = UiKitColors.orange300;
  static const accent = UiKitColors.orange300;
  static const text = UiKitColors.blueGray50;
  static const muted = UiKitColors.blueGray400;
  static const border = Color(0x22FFFFFF);
  static const accent20 = UiKitColors.orange20;
  static const accent27 = UiKitColors.orange27;
  static const accent40 = UiKitColors.orange40;
}

ThemeData fitTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  fontFamily: 'Sora',
  fontFamilyFallback: const ['Manrope'],
  scaffoldBackgroundColor: FitColors.background,
  colorScheme: const ColorScheme.dark(
    primary: FitColors.primary,
    onPrimary: UiKitColors.gray800,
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
      foregroundColor: UiKitColors.gray800,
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
