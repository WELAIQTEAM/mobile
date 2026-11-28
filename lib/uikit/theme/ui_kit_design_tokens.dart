import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/widgets.dart';

/// Semantic colors from the Colors v2 collection.
@immutable
class UiKitPalette {
  const UiKitPalette({
    this.bgMain = const Color(0xFF0B0A07),
    this.bgSecondary = const Color(0xFF15171B),
    this.bgControl = const Color(0x0FFFFFFF),
    this.bgControlStrong = const Color(0x24FFFFFF),
    this.bgAccent = const Color(0xFF6ED1F5),
    this.bgAccentSubtle = const Color(0x296ED1F5),
    this.bgError = const Color(0x24FF5C5E),
    this.bgOverlay = const Color(0x8C000000),
    this.textMain = const Color(0xFFFFFFFF),
    this.textSecondary = const Color(0xFF8794A2),
    this.textAccent = const Color(0xFF6ED1F5),
    this.textOnAccent = const Color(0xFF000000),
    this.textDisabled = const Color(0x4DFFFFFF),
    this.textError = const Color(0xFFFF5C5E),
    this.textSuccess = const Color(0xFF3DF5CC),
    this.borderMain = const Color(0x14FFFFFF),
    this.borderStrong = const Color(0x33FFFFFF),
    this.borderAccent = const Color(0x996ED1F5),
    this.borderError = const Color(0x99FF5C5E),
  });

  final Color bgMain;
  final Color bgSecondary;
  final Color bgControl;
  final Color bgControlStrong;
  final Color bgAccent;
  final Color bgAccentSubtle;
  final Color bgError;
  final Color bgOverlay;
  final Color textMain;
  final Color textSecondary;
  final Color textAccent;
  final Color textOnAccent;
  final Color textDisabled;
  final Color textError;
  final Color textSuccess;
  final Color borderMain;
  final Color borderStrong;
  final Color borderAccent;
  final Color borderError;
}

@immutable
class UiKitTypeRole {
  UiKitTypeRole(this._style, this._colors);
  final TextStyle _style;
  final UiKitPalette _colors;

  late final TextStyle main = _style.copyWith(color: _colors.textMain);
  late final TextStyle secondary = _style.copyWith(color: _colors.textSecondary);
  late final TextStyle accent = _style.copyWith(color: _colors.textAccent);
  late final TextStyle onAccent = _style.copyWith(color: _colors.textOnAccent);
  late final TextStyle disabled = _style.copyWith(color: _colors.textDisabled);
  late final TextStyle error = _style.copyWith(color: _colors.textError);
  late final TextStyle success = _style.copyWith(color: _colors.textSuccess);
}

/// Nordic v2. H1–H4 and overline labels are displayed in uppercase.
@immutable
class UiKitTypeScale {
  UiKitTypeScale(this._colors);
  final UiKitPalette _colors;

  UiKitTypeRole _heading(double size, double height, {double tracking = 0}) => UiKitTypeRole(
    TextStyle(
      fontFamily: FontFamily.firaSansExtraCondensed,
      fontWeight: FontWeight.w800,
      fontSize: size,
      height: height,
      letterSpacing: tracking,
    ),
    _colors,
  );

  UiKitTypeRole _onest(double size, double height, FontWeight weight, {double tracking = 0}) => UiKitTypeRole(
    TextStyle(
      fontFamily: FontFamily.onest,
      fontSize: size,
      height: height,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      letterSpacing: tracking,
    ),
    _colors,
  );

  /// Local display treatment of the Workout program cover (64 px on a 64 px line).
  late final UiKitTypeRole progressHero = _heading(48, 58 / 48);
  late final UiKitTypeRole restCountdown = _heading(64, 77 / 64);
  late final UiKitTypeRole programHero = _heading(64, 1);
  late final UiKitTypeRole reorderTitle = _heading(48, 1);
  late final UiKitTypeRole workoutHero = _heading(60, 1);
  late final UiKitTypeRole h1 = _heading(40, 1);
  late final UiKitTypeRole h2 = _heading(32, 1);
  late final UiKitTypeRole h3 = _heading(24, 1.1);
  late final UiKitTypeRole h4 = _heading(20, 1.2, tracking: .2);
  late final UiKitTypeRole body = _onest(16, 1.25, FontWeight.w400);
  late final UiKitTypeRole bodySmall = _onest(14, 1.3, FontWeight.w400);
  late final UiKitTypeRole caption = _onest(12, 1.25, FontWeight.w500);
  late final UiKitTypeRole overline = _onest(11, 1.25, FontWeight.w600, tracking: .66);
  late final UiKitTypeRole finePrint = _onest(10, 1.3, FontWeight.w400);
}
