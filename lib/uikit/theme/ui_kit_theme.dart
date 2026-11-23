import 'package:flutter/widgets.dart';

import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_typography.dart';

@immutable
class UiKitThemeData {
  static const glassInnerHighlight = BoxShadow(color: Color(0x2EFFFFFF), offset: Offset(0, 1), blurRadius: 1);

  UiKitThemeData({
    this.textPrimary = UiKitColors.white,
    this.glassText = UiKitColors.white,
    this.textSecondary = UiKitColors.taupe,
    this.textMuted = UiKitColors.gray500,
    this.dragHandle = UiKitColors.lightGreen50,
    this.background = UiKitColors.espresso,
    this.surface = UiKitColors.umber,
    this.shimmerBase = UiKitColors.charcoal700,
    this.shimmerHighlight = UiKitColors.charcoal500,
    this.surfaceSelected = UiKitColors.brown950,
    this.sheetSurface = UiKitColors.ink72,
    this.menuSheetSurface = UiKitColors.ink88,
    this.workoutHeaderSurface = UiKitColors.warmInk,
    this.controlSheetSurface = UiKitColors.warmInk55,
    this.mutedGold = UiKitColors.gold400,
    this.actionDestructive = UiKitColors.coral500,
    this.glassDivider = UiKitColors.white8,
    this.calendarSurface = UiKitColors.darkOlive,
    this.navigationSurface = UiKitColors.bronze28,
    this.navigationSeparator = UiKitColors.black10,
    this.navigationSelectedLabel = UiKitColors.gold60,
    this.sheetBarrier = UiKitColors.black40,
    this.success = UiKitColors.green700,
    this.successSurface = UiKitColors.green950,
    this.destructive = UiKitColors.red700,
    this.overlay = UiKitColors.black24,
    this.overlayStrong = UiKitColors.black84,
    this.overlayBright = UiKitColors.white8,
    this.accent = UiKitColors.gold400,
    this.accentBorder = UiKitColors.gold40,
    this.chartBorder = UiKitColors.gold12,
    this.chartLine = UiKitColors.gold400,
    this.tabSurface = UiKitColors.white4,
    this.progressSuccessSurface = UiKitColors.green20,
    this.textOnAccent = UiKitColors.ink950,
    this.textOnGradient = UiKitColors.ink950,
    this.primaryGradient = const LinearGradient(
      begin: Alignment(-1, -1),
      end: Alignment(1, 1),
      colors: [UiKitColors.gold400, UiKitColors.gold400],
      stops: [0.055543, 0.98374],
    ),
    this.compactPrimaryGradient = const LinearGradient(
      begin: Alignment(-1, -0.16),
      end: Alignment(1, 0.16),
      colors: [UiKitColors.gold400, UiKitColors.gold400],
      stops: [0.055543, 0.98374],
    ),
  }) : text = UiKitTypography(
         primary: textPrimary,
         glassText: glassText,
         secondary: textSecondary,
         muted: textMuted,
         onAccent: textOnAccent,
         accent: accent,
         onGradient: textOnGradient,
         navigationSelected: navigationSelectedLabel,
       );

  final Color textPrimary;
  final Color glassText;
  final Color textSecondary;
  final Color textMuted;
  final Color dragHandle;
  final Color background;
  final Color surface;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final Color surfaceSelected;
  final Color sheetSurface;
  final Color menuSheetSurface;
  final Color workoutHeaderSurface;
  final Color controlSheetSurface;
  final Color mutedGold;
  final Color actionDestructive;
  final Color glassDivider;
  late final TextStyle exerciseBadgeText = text.pillLabel.copyWith(color: mutedGold);
  late final TextStyle destructiveTileText = text.workoutExerciseTitle.copyWith(color: actionDestructive);
  final Color calendarSurface;
  final Color navigationSurface;
  final Color navigationSeparator;
  final Color navigationSelectedLabel;
  final Color sheetBarrier;
  final Color success;
  final Color successSurface;
  late final TextStyle successValueText = text.s16.w400.primary.copyWith(color: success, height: 1);
  final Color destructive;
  late final TextStyle destructiveActionText = text.s16.w400.primary.copyWith(color: destructive);
  final Color overlay;
  final Color overlayStrong;
  final Color overlayBright;
  final Color accent;
  final Color accentBorder;
  final Color chartBorder;
  final Color chartLine;
  final Color tabSurface;
  final Color progressSuccessSurface;
  late final TextStyle progressNegativeText = text.s12.w400.primary.copyWith(color: destructive);
  late final TextStyle progressChangeText = text.s12.w400.primary.copyWith(color: success);
  late final TextStyle chartLabelText = text.s10.w400.primary.copyWith(color: textMuted, height: 1.2);
  late final TextStyle historyBadgeText = text.s10.w400.primary.copyWith(color: surface, height: 1.2);
  final Color textOnAccent;
  final Color textOnGradient;
  final Gradient primaryGradient;
  final Gradient compactPrimaryGradient;
  final UiKitTypography text;
}

class UiKitTheme extends InheritedWidget {
  const UiKitTheme({super.key, required this.data, required super.child});

  final UiKitThemeData data;

  static final UiKitThemeData _defaultData = UiKitThemeData();

  static UiKitThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UiKitTheme>()?.data ?? _defaultData;

  @override
  bool updateShouldNotify(UiKitTheme oldWidget) => data != oldWidget.data;
}
