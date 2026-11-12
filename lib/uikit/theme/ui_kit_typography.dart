import 'package:flutter/widgets.dart';

@immutable
class UiKitTextStyle {
  UiKitTextStyle(TextStyle style, Color primary, Color secondary, Color onAccent, Color accent)
    : primary = style.copyWith(color: primary),
      secondary = style.copyWith(color: secondary),
      onAccent = style.copyWith(color: onAccent),
      accent = style.copyWith(color: accent);

  final TextStyle primary;
  final TextStyle secondary;
  final TextStyle onAccent;
  final TextStyle accent;
}

@immutable
class UiKitWeightedTextStyle {
  UiKitWeightedTextStyle(TextStyle style, Color primary, Color secondary, Color onAccent, Color accent)
    : w400 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w400),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      w600 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w600),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      w700 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w700),
        primary,
        secondary,
        onAccent,
        accent,
      );

  final UiKitTextStyle w400;
  final UiKitTextStyle w600;
  final UiKitTextStyle w700;
}

@immutable
class UiKitTypography {
  UiKitTypography({required Color primary, required Color secondary, required Color onAccent, required Color accent})
    : s10 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 10, height: 16 / 10),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      s12 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 12, height: 16 / 12),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      s12Line20 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 12, height: 20 / 12),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      s13 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 13, height: 20 / 13),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      s14 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 14, height: 20 / 14),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      s16 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 16, height: 24 / 16),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      s20 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 20, height: 28 / 20),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      s24 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 24, height: 29 / 24),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      s28 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 28, height: 36 / 28),
        primary,
        secondary,
        onAccent,
        accent,
      ),
      s48 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 48, height: 56 / 48),
        primary,
        secondary,
        onAccent,
        accent,
      );

  final UiKitWeightedTextStyle s10;
  final UiKitWeightedTextStyle s12;
  final UiKitWeightedTextStyle s12Line20;
  final UiKitWeightedTextStyle s13;
  final UiKitWeightedTextStyle s14;
  final UiKitWeightedTextStyle s16;
  final UiKitWeightedTextStyle s20;
  final UiKitWeightedTextStyle s24;
  final UiKitWeightedTextStyle s28;
  final UiKitWeightedTextStyle s48;
}
