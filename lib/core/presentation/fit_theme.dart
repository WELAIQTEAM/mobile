import 'package:fitai/uikit/theme/legacy_font_family.dart';
import 'package:flutter/material.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
abstract final class FitColors {
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const background = UiKitColors.espresso;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const surface = UiKitColors.umber;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const surfaceSoft = UiKitColors.brown950;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const primary = UiKitColors.gold400;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const accent = UiKitColors.gold400;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const text = UiKitColors.white;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const muted = UiKitColors.taupe;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const border = Color(0x22FFFFFF);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const accent20 = UiKitColors.gold20;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const accent27 = UiKitColors.gold27;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const accent40 = UiKitColors.gold40;
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
ThemeData fitTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  fontFamily: LegacyFontFamily.onest,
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
      textStyle: const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 16, fontWeight: FontWeight.w700),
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
