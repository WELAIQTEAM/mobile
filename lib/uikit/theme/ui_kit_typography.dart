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
  UiKitWeightedTextStyle(
    TextStyle style,
    Color primary,
    Color secondary,
    Color onAccent,
    Color accent,
    Color onGradient,
  ) : w400 = UiKitTextStyle(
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
  UiKitTypography({
    required Color primary,
    required this.glassText,
    required Color secondary,
    required Color muted,
    required Color onAccent,
    required Color accent,
    required Color onGradient,
    required Color navigationSelected,
  }) : navigationLabel = TextStyle(
         fontFamily: 'Sora',
         fontFamilyFallback: const ['Manrope'],
         fontSize: 10,
         height: 1.3,
         fontWeight: FontWeight.w400,
         color: secondary,
       ),
       navigationSelectedLabel = TextStyle(
         fontFamily: 'Sora',
         fontFamilyFallback: const ['Manrope'],
         fontSize: 10,
         height: 1.3,
         fontWeight: FontWeight.w400,
         color: navigationSelected,
       ),
       s12Muted = TextStyle(
         fontFamily: 'Sora',
         fontFamilyFallback: const ['Manrope'],
         fontSize: 12,
         height: 16 / 12,
         fontWeight: FontWeight.w400,
         color: muted,
       ),
       s12Line20Muted = TextStyle(
         fontFamily: 'Sora',
         fontFamilyFallback: const ['Manrope'],
         fontSize: 12,
         height: 20 / 12,
         fontWeight: FontWeight.w400,
         color: muted,
       ),
       s14Muted = TextStyle(
         fontFamily: 'Sora',
         fontFamilyFallback: const ['Manrope'],
         fontSize: 14,
         height: 20 / 14,
         fontWeight: FontWeight.w400,
         color: muted,
       ),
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
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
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

  TextStyle get programTitle => _display(s48.w700.primary, 64, 64, 0);
  TextStyle get collapsedProgramTitle => _display(s28.w700.primary, 28, 32, 0);
  TextStyle get programEyebrow => s12.w600.accent.copyWith(height: 16 / 12, letterSpacing: .96);
  TextStyle get programDescription =>
      s16.w400.primary.copyWith(height: 1.5, letterSpacing: 0, color: glassText.withValues(alpha: .72));
  TextStyle get sectionTitle => _display(s28.w700.primary, 32, 38, .32);
  TextStyle get featuredTitle => _display(s40.w700.primary, 40, 40, 0);
  TextStyle get featuredTag => s10.w600.accent.copyWith(height: 1.3, letterSpacing: .6);
  TextStyle get featuredAction => _display(s20.w700.onAccent, 20, 24, .4).copyWith(color: const Color(0xFF000000));
  TextStyle get workoutDay => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: .72);
  TextStyle get workoutRowTitle => _display(s24.w700.primary, 24, 28, .24);
  TextStyle get exerciseNumber =>
      s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: 0, color: s12.w600.accent.color!.withValues(alpha: .9));
  TextStyle get sectionAction => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: 0);
  TextStyle calendarWeekday(bool selected) => s12.w600.secondary.copyWith(
    height: 15 / 12,
    letterSpacing: .48,
    color: selected ? const Color(0xB3000000) : null,
  );
  TextStyle calendarNumber({required bool selected, required bool past}) => _display(
    past ? s24.w700.secondary : s24.w700.primary,
    24,
    29,
    0,
  ).copyWith(color: selected ? const Color(0xFF000000) : null);
  TextStyle navigationTab(bool selected) =>
      s10.w600.accent.copyWith(height: 1.3, letterSpacing: 0, color: selected ? null : const Color(0xBFFFFFFF));

  TextStyle get caption => s12.w400.secondary.copyWith(height: 15 / 12, letterSpacing: 0);
  TextStyle get compactBody => s13.w400.secondary.copyWith(height: 16 / 13, letterSpacing: 0);
  final Color glassText;

  TextStyle get compactTitle =>
      s16.w600.primary.copyWith(fontSize: 15, height: 19 / 15, letterSpacing: 0, color: glassText);
  TextStyle get pillLabel => s12.w600.primary.copyWith(height: 15 / 12, letterSpacing: 0, color: glassText);
  TextStyle get accentLabel => s10.w600.accent.copyWith(fontSize: 11, height: 14 / 11, letterSpacing: .66);
  TextStyle get supersetTitle => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: .48);
  TextStyle get phaseLabel => s12.w600.secondary.copyWith(height: 15 / 12, letterSpacing: .96);
  TextStyle get stageTitle => _display(s20.w700.primary, 20, 24, .2);
  TextStyle get stageNumber => s10.w600.secondary.copyWith(height: 1.3, letterSpacing: .4);
  TextStyle get overviewEyebrow => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: .96);
  TextStyle get groupLabel => accentLabel.copyWith(letterSpacing: .88);

  TextStyle get rowDisplay => _display(s28.w700.primary, 22, 24, .22).copyWith(color: glassText);
  TextStyle get sheetDisplay => _display(s28.w700.primary, 32, 32, .32).copyWith(color: glassText);
  TextStyle get glassButtonLabel => _display(s20.w700.primary, 20, 24, .4).copyWith(color: glassText);
  TextStyle get workoutProgressTitle => overviewEyebrow.copyWith(color: glassText.withValues(alpha: .7));
  TextStyle get workoutElapsed => _display(s40.w700.primary, 64, 64, 0).copyWith(color: glassText);
  TextStyle get workoutSetsDone => _display(s28.w700.accent, 28, 34, 0);
  TextStyle get workoutSetsTotal => _display(s20.w700.secondary, 20, 24, .2);
  TextStyle get workoutExerciseTitle => s16.w600.primary.copyWith(height: 20 / 16, letterSpacing: 0, color: glassText);
  TextStyle get workoutSection => phaseLabel.copyWith(letterSpacing: 1.2);
  TextStyle get roundCount =>
      s10.w600.primary.copyWith(height: 1.3, letterSpacing: 0, color: glassText.withValues(alpha: .85));
  TextStyle get skippedRounds => s10.w400.secondary.copyWith(height: 1.3, letterSpacing: 0);
  TextStyle get workoutSetNumber => s12.w600.secondary.copyWith(height: 15 / 12, letterSpacing: 0);
  TextStyle get workoutSetColumn => s10.w600.secondary.copyWith(height: 13 / 10, letterSpacing: .6);
  TextStyle get glowingButtonLabel =>
      _display(s20.w700.onGradient, 20, 24, .4).copyWith(color: const Color(0xFF000000));

  TextStyle _display(TextStyle base, double size, double lineHeight, double tracking) => base.copyWith(
    fontFamily: 'BarlowCondensed',
    fontFamilyFallback: const ['Sora', 'Manrope'],
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: lineHeight / size,
    letterSpacing: tracking,
  );
}
