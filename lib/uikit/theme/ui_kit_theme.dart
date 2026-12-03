import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_design_tokens.dart';
import 'package:fitai/uikit/theme/ui_kit_typography.dart';
import 'package:flutter/widgets.dart';

@immutable
class UiKitThemeData {
  final UiKitPalette colors;
  final Color transparent = const Color(0x00000000);
  // Matches the falloff of the 20 px Figma accent shadow in the Android capture.
  late final accentGlow = BoxShadow(color: colors.bgAccent.withValues(alpha: .5), blurRadius: 15);
  late final selectedDayGlow = accentGlow.copyWith(spreadRadius: -2);
  late final compactAccentGlow = BoxShadow(color: colors.bgAccent.withValues(alpha: .45), blurRadius: 10);
  late final selectedTabShadow = BoxShadow(
    color: colors.textOnAccent.withValues(alpha: .25),
    offset: const Offset(0, 4),
    blurRadius: 12,
  );
  late final navigationShadow = BoxShadow(
    color: colors.textOnAccent.withValues(alpha: .35),
    offset: const Offset(0, 10),
    blurRadius: 24,
  );
  late final panelShadow = BoxShadow(
    color: colors.textOnAccent.withValues(alpha: .4),
    offset: const Offset(0, 14),
    blurRadius: 32,
  );

  late final type = UiKitTypeScale(colors);

  LinearGradient _glassGradient(List<double> alphas, List<double> stops, [Color? tint]) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [for (final alpha in alphas) (tint ?? colors.textMain).withValues(alpha: alpha)],
    stops: stops,
  );
  late final glassFill = _glassGradient([.13, .05, .08], [0, .5, 1]);
  late final confirmationSheetFill = LinearGradient(
    begin: Alignment.topLeft,
    end: const Alignment(.43, .43),
    colors: [
      for (final alpha in [.1, .03, .06]) colors.textMain.withValues(alpha: alpha),
    ],
  );
  late final confirmationSheetRim = _glassGradient([.35, .08, .05], [0, .4, 1]);
  late final glassRim = _glassGradient([.45, .07, .22], [0, .45, 1]);
  late final glassHighlight = BoxShadow(
    color: colors.textMain.withValues(alpha: .18),
    offset: const Offset(0, 1),
    blurRadius: 1,
  );
  late final sheetShadow = BoxShadow(
    color: colors.textOnAccent.withValues(alpha: .5),
    offset: const Offset(0, -8),
    blurRadius: 40,
  );

  late final journalAccentGlow = colors.bgAccent.withValues(alpha: .16);
  final journalCoolGlow = const Color(0x24383E43);
  late final splashGlow = RadialGradient(
    colors: [colors.bgAccent.withValues(alpha: .14), colors.bgAccent.withValues(alpha: 0)],
  );
  late final welcomePhotoFade = _glassGradient([.2, .35, 1, 1], [0, .45, .72, 1], colors.bgMain);
  late final bottomActionFade = _glassGradient([0, .9, 1], [0, .45, 1], colors.bgMain);

  late final volumeBar = _glassGradient([.42, .06], [0, 1], colors.bgAccent);
  late final chartPeak = Color.lerp(colors.bgAccent, colors.textMain, .5)!;
  late final currentVolumeBar = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [chartPeak, colors.bgAccent.withValues(alpha: .55)],
  );
  late final chartFill = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [colors.bgAccentSubtle, transparent],
  );
  late final chartSurface = LinearGradient(
    colors: [colors.bgMain, Color.alphaBlend(colors.bgAccentSubtle, colors.bgMain)],
  );

  UiKitThemeData({
    this.colors = const UiKitPalette(),
    Color textPrimary = UiKitColors.white,
    Color glassText = UiKitColors.white,
    Color textSecondary = UiKitColors.taupe,
    this.textMuted = UiKitColors.gray500,
    this.surface = UiKitColors.umber,
    this.menuSheetSurface = UiKitColors.ink88,
    this.onGold = UiKitColors.brown900,
    this.workoutHeaderSurface = UiKitColors.warmInk,
    this.glassDivider = UiKitColors.white8,
    this.success = UiKitColors.green700,
    this.accent = UiKitColors.gold400,
  }) : text = UiKitTypography(
         primary: textPrimary,
         glassText: glassText,
         secondary: textSecondary,
         muted: textMuted,
         accent: accent,
       );

  final Color textMuted;
  final Color surface;
  final Color menuSheetSurface;
  final Color onGold;
  final Color workoutHeaderSurface;
  final Color glassDivider;
  final Color success;
  final Color accent;
  final UiKitTypography text;
}

class UiKitTheme extends InheritedTheme {
  const UiKitTheme({super.key, required this.data, required super.child});

  final UiKitThemeData data;

  static final UiKitThemeData _defaultData = UiKitThemeData();

  @override
  Widget wrap(BuildContext context, Widget child) => UiKitTheme(data: data, child: child);

  static UiKitThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UiKitTheme>()?.data ?? _defaultData;

  @override
  bool updateShouldNotify(UiKitTheme oldWidget) => data != oldWidget.data;
}
