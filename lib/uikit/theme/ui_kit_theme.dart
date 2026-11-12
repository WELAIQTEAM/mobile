import 'package:flutter/widgets.dart';

import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_typography.dart';

@immutable
class UiKitThemeData {
  UiKitThemeData({
    this.textPrimary = UiKitColors.blueGray50,
    this.textSecondary = UiKitColors.blueGray400,
    this.surface = UiKitColors.blueGray950,
    this.surfaceSelected = UiKitColors.teal950,
    this.overlay = UiKitColors.black24,
    this.overlayBright = UiKitColors.white8,
    this.accent = UiKitColors.cyan400,
    this.textOnAccent = UiKitColors.gray800,
  }) : text = UiKitTypography(primary: textPrimary, secondary: textSecondary, onAccent: textOnAccent, accent: accent);

  final Color textPrimary;
  final Color textSecondary;
  final Color surface;
  final Color surfaceSelected;
  final Color overlay;
  final Color overlayBright;
  final Color accent;
  final Color textOnAccent;
  final UiKitTypography text;
}

class UiKitTheme extends InheritedWidget {
  const UiKitTheme({super.key, required this.data, required super.child});

  final UiKitThemeData data;

  static final UiKitThemeData _defaultData = UiKitThemeData();

  static UiKitThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UiKitTheme>()?.data ??
      _defaultData;

  @override
  bool updateShouldNotify(UiKitTheme oldWidget) => data != oldWidget.data;
}
