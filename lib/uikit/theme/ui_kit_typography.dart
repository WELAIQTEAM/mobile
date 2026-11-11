import 'package:flutter/widgets.dart';

@immutable
class UiKitTextStyle {
  UiKitTextStyle(TextStyle style, Color primary, Color secondary, Color onAccent)
    : primary = style.copyWith(color: primary),
      secondary = style.copyWith(color: secondary),
      onAccent = style.copyWith(color: onAccent);

  final TextStyle primary;
  final TextStyle secondary;
  final TextStyle onAccent;
}

@immutable
class UiKitWeightedTextStyle {
  UiKitWeightedTextStyle(TextStyle style, Color primary, Color secondary, Color onAccent)
    : w400 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w400),
        primary,
        secondary,
        onAccent,
      ),
      w600 = UiKitTextStyle(
        style.copyWith(fontWeight: FontWeight.w600),
        primary,
        secondary,
        onAccent,
      );

  final UiKitTextStyle w400;
  final UiKitTextStyle w600;
}

@immutable
class UiKitTypography {
  UiKitTypography({required Color primary, required Color secondary, required Color onAccent})
    : s10 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontSize: 10, height: 16 / 10),
        primary,
        secondary,
        onAccent,
      ),
      s12 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontSize: 12, height: 16 / 12),
        primary,
        secondary,
        onAccent,
      ),
      s14 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontSize: 14, height: 20 / 14),
        primary,
        secondary,
        onAccent,
      ),
      s16 = UiKitWeightedTextStyle(
        const TextStyle(fontFamily: 'Sora', fontSize: 16, height: 24 / 16),
        primary,
        secondary,
        onAccent,
      );

  final UiKitWeightedTextStyle s10;
  final UiKitWeightedTextStyle s12;
  final UiKitWeightedTextStyle s14;
  final UiKitWeightedTextStyle s16;
}
