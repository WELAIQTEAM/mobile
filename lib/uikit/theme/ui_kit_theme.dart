import 'package:flutter/widgets.dart';

import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_typography.dart';

@immutable
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitThemeData {
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  static const glassInnerHighlight = BoxShadow(color: Color(0x2EFFFFFF), offset: Offset(0, 1), blurRadius: 1);

  UiKitThemeData({
    this.textPrimary = UiKitColors.white,
    this.glassText = UiKitColors.white,
    this.textSecondary = UiKitColors.taupe,
    this.textMuted = UiKitColors.gray500,
    this.background = UiKitColors.espresso,
    this.surface = UiKitColors.umber,
    this.shimmerBase = UiKitColors.charcoal700,
    this.shimmerHighlight = UiKitColors.charcoal500,
    this.surfaceSelected = UiKitColors.brown950,
    this.menuSheetSurface = UiKitColors.ink88,
    this.goldLight = UiKitColors.sand300,
    this.goldDark = UiKitColors.ochre500,
    this.onGold = UiKitColors.brown900,
    this.workoutHeaderSurface = UiKitColors.warmInk,
    this.restCardSurface = UiKitColors.walnut80,
    this.controlSheetSurface = UiKitColors.oliveBlack88,
    this.mutedGold = UiKitColors.gold400,
    this.actionDestructive = UiKitColors.coral500,
    this.glassDivider = UiKitColors.white8,
    this.calendarSurface = UiKitColors.darkOlive,
    this.navigationSurface = UiKitColors.bronze28,
    this.actionSheetBarrier = UiKitColors.black55,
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
    this.chartHighlight = UiKitColors.wheat,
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
       );

  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color textPrimary;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color glassText;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color textSecondary;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color textMuted;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color background;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color surface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color shimmerBase;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color shimmerHighlight;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color surfaceSelected;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color menuSheetSurface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color goldLight, goldDark, onGold;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color workoutHeaderSurface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color controlSheetSurface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color restCardSurface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color mutedGold;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color actionDestructive;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color glassDivider;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  late final TextStyle exerciseBadgeText = text.pillLabel.copyWith(color: mutedGold);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  late final TextStyle destructiveTileText = text.workoutExerciseTitle.copyWith(color: actionDestructive);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color calendarSurface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color navigationSurface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color sheetBarrier;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color actionSheetBarrier;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color success;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color successSurface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  late final TextStyle successValueText = text.s16.w400.primary.copyWith(color: success, height: 1);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color destructive;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color overlay;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color overlayStrong;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color overlayBright;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color accent;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color accentBorder;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color chartBorder;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color chartHighlight;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color chartLine;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color tabSurface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color progressSuccessSurface;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  late final TextStyle progressNegativeText = text.s12.w400.primary.copyWith(color: destructive);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  late final TextStyle progressChangeText = text.s12.w400.primary.copyWith(color: success);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  late final TextStyle chartLabelText = text.s10.w400.primary.copyWith(color: textMuted, height: 1.2);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  late final TextStyle historyBadgeText = text.s10.w400.primary.copyWith(color: surface, height: 1.2);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color textOnAccent;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color textOnGradient;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Gradient primaryGradient;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Gradient compactPrimaryGradient;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitTypography text;
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitTheme extends InheritedWidget {
  const UiKitTheme({super.key, required this.data, required super.child});

  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitThemeData data;

  static final UiKitThemeData _defaultData = UiKitThemeData();

  static UiKitThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UiKitTheme>()?.data ?? _defaultData;

  @override
  bool updateShouldNotify(UiKitTheme oldWidget) => data != oldWidget.data;
}
