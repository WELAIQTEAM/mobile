import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/widgets.dart';

@immutable
class UiKitTextStyle {
  UiKitTextStyle(TextStyle style, Color primary, Color secondary, Color accent)
    : primary = style.copyWith(color: primary),
      secondary = style.copyWith(color: secondary),
      accent = style.copyWith(color: accent);

  final TextStyle primary;
  final TextStyle secondary;
  final TextStyle accent;
}

@immutable
class UiKitWeightedTextStyle {
  UiKitWeightedTextStyle(
    TextStyle style,
    Color primary,
    Color secondary,
    Color accent,
  ) : w400 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w400),
        primary,
        secondary,
        accent,
      ),
      w600 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w600),
        primary,
        secondary,
        accent,
      ),
      w700 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w700),
        primary,
        secondary,
        accent,
      );

  final UiKitTextStyle w400;
  final UiKitTextStyle w600;
  final UiKitTextStyle w700;
}

@immutable
class UiKitTypography {
  UiKitTypography({
    required Color primary,
    required this.glassText,
    required Color secondary,
    required Color muted,
    required Color accent,
  }) : s14Muted = TextStyle(
         fontFamily: FontFamily.onest,
         fontSize: 14,
         height: 20 / 14,
         fontWeight: FontWeight.w400,
         color: muted,
       ),
       s10 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 10, height: 16 / 10),
         primary,
         secondary,
         accent,
       ),
       s12 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 12, height: 16 / 12),
         primary,
         secondary,
         accent,
       ),
       s14 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 14, height: 20 / 14),
         primary,
         secondary,
         accent,
       ),
       s14Line24 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 14, height: 24 / 14),
         primary,
         secondary,
         accent,
       ),
       s16 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 16, height: 24 / 16),
         primary,
         secondary,
         accent,
       ),
       s20 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 20, height: 28 / 20),
         primary,
         secondary,
         accent,
       ),
       s24Line32 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 24, height: 32 / 24),
         primary,
         secondary,
         accent,
       ),
       s28 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 28, height: 36 / 28),
         primary,
         secondary,
         accent,
       ),
       s40 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 40, height: 48 / 40),
         primary,
         secondary,
         accent,
       ),
       s48 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 48, height: 56 / 48),
         primary,
         secondary,
         accent,
       );

  final TextStyle s14Muted;
  final UiKitWeightedTextStyle s10;
  final UiKitWeightedTextStyle s12;
  final UiKitWeightedTextStyle s14;
  final UiKitWeightedTextStyle s14Line24;
  final UiKitWeightedTextStyle s16;
  final UiKitWeightedTextStyle s20;
  final UiKitWeightedTextStyle s24Line32;
  final UiKitWeightedTextStyle s28;
  final UiKitWeightedTextStyle s40;
  final UiKitWeightedTextStyle s48;

  TextStyle get sectionTitle => _display(s28.w700.primary, 32, 38, 0);

  TextStyle get workoutDay => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: .72);

  TextStyle get caption => s12.w400.secondary.copyWith(height: 15 / 12, letterSpacing: 0);

  final Color glassText;

  TextStyle get pillLabel => s12.w600.primary.copyWith(height: 15 / 12, letterSpacing: 0, color: glassText);

  TextStyle get stageTitle => _display(s20.w700.primary, 20, 24, .2);

  TextStyle get glassButtonLabel => _display(s20.w700.primary, 20, 24, .4).copyWith(color: glassText);
  TextStyle _videoSemibold(TextStyle style) =>
      style.copyWith(fontWeight: FontWeight.w400, fontVariations: const [FontVariation('wght', 600)]);

  TextStyle get videoChipLabel => _videoSemibold(pillLabel);

  TextStyle get videoEyebrow => _videoSemibold(workoutDay);

  TextStyle get videoBadge =>
      _videoSemibold(s10.w600.primary).copyWith(color: glassText, height: 1.3, letterSpacing: 0);

  TextStyle get completionTitle => _display(s40.w700.primary, 44, 44, 0);

  TextStyle get completionTotal => _display(s28.w700.secondary, 28, 34, 0);

  TextStyle get completionMetricCaption => s10.w400.secondary.copyWith(height: 1.3);

  TextStyle get completionCount => _display(s48.w700.primary, 72, 72, 0);

  TextStyle get glowingButtonLabel => _display(s20.w700.primary, 20, 24, .4).copyWith(color: const Color(0xFF000000));

  TextStyle _display(TextStyle base, double size, double lineHeight, double tracking) => base.copyWith(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: lineHeight / size,
    letterSpacing: tracking,
  );
}
