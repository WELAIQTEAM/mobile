import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';

abstract final class FitColors {
  static const background = UiKitColors.espresso;
  static const surface = UiKitColors.umber;
  static const surfaceSoft = UiKitColors.brown950;
  static const primary = UiKitColors.gold400;
  static const accent = UiKitColors.gold400;
  static const text = UiKitColors.white;
  static const muted = UiKitColors.taupe;
  static const border = Color(0x22FFFFFF);
  static const accent20 = UiKitColors.gold20;
  static const accent27 = UiKitColors.gold27;
  static const accent40 = UiKitColors.gold40;
}

ThemeData fitTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  fontFamily: FontFamily.onest,
  scaffoldBackgroundColor: FitColors.background,
  colorScheme: const ColorScheme.dark(
    primary: FitColors.primary,
    onPrimary: UiKitColors.ink950,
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
      foregroundColor: UiKitColors.ink950,
      minimumSize: const Size.fromHeight(58),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: const TextStyle(fontFamily: FontFamily.onest, fontSize: 16, fontWeight: FontWeight.w700),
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
