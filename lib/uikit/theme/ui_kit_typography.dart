import 'package:flutter/widgets.dart';

@immutable
class UiKitTextStyle {
  UiKitTextStyle(TextStyle style, Color primary, Color secondary, Color onAccent, Color accent, Color onGradient)
    : primary = style.copyWith(color: primary),
      secondary = style.copyWith(color: secondary),
      onAccent = style.copyWith(color: onAccent),
      accent = style.copyWith(color: accent),
      onGradient = style.copyWith(color: onGradient);

  final TextStyle primary;
  final TextStyle secondary;
  final TextStyle onAccent;
  final TextStyle accent;
  final TextStyle onGradient;
}

@immutable
class UiKitWeightedTextStyle {
  UiKitWeightedTextStyle(TextStyle style, Color primary, Color secondary, Color onAccent, Color accent, Color onGradient)
    : w400 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w400),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      w600 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w600),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      w700 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w700),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      );

  final UiKitTextStyle w400;
  final UiKitTextStyle w600;
  final UiKitTextStyle w700;
}

@immutable
class UiKitTypography {
  UiKitTypography({required Color primary, required Color secondary, required Color muted, required Color onAccent, required Color accent, required Color onGradient, required Color navigationSelected})
    : navigationLabel = TextStyle(fontFamily: 'Sora', fontFamilyFallback: const ['Manrope'], fontSize: 10, height: 1.3, fontWeight: FontWeight.w400, color: secondary),
      navigationSelectedLabel = TextStyle(fontFamily: 'Sora', fontFamilyFallback: const ['Manrope'], fontSize: 10, height: 1.3, fontWeight: FontWeight.w400, color: navigationSelected),
      s12Muted = TextStyle(fontFamily: 'Sora', fontFamilyFallback: const ['Manrope'], fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w400, color: muted),
      s12Line20Muted = TextStyle(fontFamily: 'Sora', fontFamilyFallback: const ['Manrope'], fontSize: 12, height: 20 / 12, fontWeight: FontWeight.w400, color: muted),
      s14Muted = TextStyle(fontFamily: 'Sora', fontFamilyFallback: const ['Manrope'], fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w400, color: muted),
      s10 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 10, height: 16 / 10),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s12 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 12, height: 16 / 12),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s12Line20 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 12, height: 20 / 12),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s13 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 13, height: 20 / 13),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s14 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 14, height: 20 / 14),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s14Line24 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 14, height: 24 / 14),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s16 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 16, height: 24 / 16),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s20 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 20, height: 28 / 20),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s24 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 24, height: 29 / 24),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s24Line32 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 24, height: 32 / 24),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s28 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 28, height: 36 / 28),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      ),
      s40 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 40, height: 48 / 40),
        primary, secondary, onAccent, accent, onGradient,
      ),
      s48 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['Manrope'], fontSize: 48, height: 56 / 48),
        primary,
        secondary,
        onAccent,
        accent,
        onGradient,
      );

  final TextStyle navigationLabel;
  final TextStyle navigationSelectedLabel;
  final TextStyle s12Muted;
  final TextStyle s12Line20Muted;
  final TextStyle s14Muted;
  final UiKitWeightedTextStyle s10;
  final UiKitWeightedTextStyle s12;
  final UiKitWeightedTextStyle s12Line20;
  final UiKitWeightedTextStyle s13;
  final UiKitWeightedTextStyle s14;
  final UiKitWeightedTextStyle s14Line24;
  final UiKitWeightedTextStyle s16;
  final UiKitWeightedTextStyle s20;
  final UiKitWeightedTextStyle s24;
  final UiKitWeightedTextStyle s24Line32;
  final UiKitWeightedTextStyle s28;
  final UiKitWeightedTextStyle s40;
  final UiKitWeightedTextStyle s48;
}
