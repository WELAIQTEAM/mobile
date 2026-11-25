import 'package:fitai/gen/fonts.gen.dart';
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
  }) : s12Muted = TextStyle(
         fontFamily: FontFamily.onest,
         fontSize: 12,
         height: 16 / 12,
         fontWeight: FontWeight.w400,
         color: muted,
       ),
       s12Line20Muted = TextStyle(
         fontFamily: FontFamily.onest,
         fontSize: 12,
         height: 20 / 12,
         fontWeight: FontWeight.w400,
         color: muted,
       ),
       s14Muted = TextStyle(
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
         onAccent,
         accent,
         onGradient,
       ),
       s12 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 12, height: 16 / 12),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s13 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 13, height: 20 / 13),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s14 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 14, height: 20 / 14),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s14Line24 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 14, height: 24 / 14),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s16 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 16, height: 24 / 16),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s20 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 20, height: 28 / 20),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s24 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 24, height: 29 / 24),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s24Line32 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 24, height: 32 / 24),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s28 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 28, height: 36 / 28),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s40 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 40, height: 48 / 40),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s48 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: FontFamily.onest, fontSize: 48, height: 56 / 48),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       );

  final TextStyle s12Muted;
  final TextStyle s12Line20Muted;
  final TextStyle s14Muted;
  final UiKitWeightedTextStyle s10;
  final UiKitWeightedTextStyle s12;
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
  TextStyle get sectionTitle => _display(s28.w700.primary, 32, 38, 0);
  TextStyle get featuredTitle => _display(s40.w700.primary, 40, 40, 0);
  TextStyle get featuredTag => s10.w600.accent.copyWith(height: 1.3, letterSpacing: .6);
  TextStyle get featuredExerciseTitle => s16.w600.primary.copyWith(height: 20 / 16, letterSpacing: 0);
  TextStyle get featuredAction => _display(s20.w700.onAccent, 20, 24, .4).copyWith(color: const Color(0xFF000000));
  TextStyle get workoutDay => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: .72);
  TextStyle get completedWorkoutDay => _videoSemibold(programEyebrow).copyWith(height: 15 / 12);
  TextStyle get completedWorkoutTitle => _display(s28.w700.primary, 28, 34, 0);
  TextStyle get workoutRowTitle => _display(s24.w700.primary, 24, 28, 0);
  TextStyle get exerciseNumber =>
      s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: 0, color: s12.w600.accent.color!.withAlpha(229));
  TextStyle get sectionAction => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: 0);
  TextStyle calendarWeekday(bool selected) => s12.w600.secondary.copyWith(
    fontFamily: FontFamily.sora,
    height: 15 / 12,
    letterSpacing: .48,
    color: selected ? const Color(0xB2000000) : null,
  );
  TextStyle calendarNumber({required bool selected, required bool past}) => _display(
    past ? s24.w700.secondary : s24.w700.primary,
    24,
    29,
    0,
  ).copyWith(fontFamily: FontFamily.barlowCondensed, color: selected ? const Color(0xFF000000) : null);
  TextStyle navigationTab(bool selected) =>
      s10.w600.accent.copyWith(
        fontFamily: FontFamily.sora,
        fontFamilyFallback: const [FontFamily.onest],
        height: 1.3,
        letterSpacing: 0,
        color: selected ? null : const Color(0xBFFFFFFF),
      );

  TextStyle get caption => s12.w400.secondary.copyWith(height: 15 / 12, letterSpacing: 0);
  final Color glassText;

  TextStyle get pillLabel => s12.w600.primary.copyWith(height: 15 / 12, letterSpacing: 0, color: glassText);
  TextStyle get supersetTitle => _videoSemibold(s12.w600.accent).copyWith(height: 15 / 12, letterSpacing: .48);
  TextStyle get phaseLabel => s12.w600.secondary.copyWith(height: 15 / 12, letterSpacing: .96);
  TextStyle get stageTitle => _display(s20.w700.primary, 20, 24, .2);
  TextStyle get stageNumber => s10.w600.secondary.copyWith(fontFamily: FontFamily.sora, height: 1.3, letterSpacing: .4);
  TextStyle get progressInactiveTab => videoChipLabel.copyWith(color: glassText.withAlpha(178));
  TextStyle get progressDelta => _videoSemibold(s14.w600.accent).copyWith(height:18/14);
  TextStyle get progressSelectedTab => videoChipLabel.copyWith(color: const Color(0xFF000000));
  TextStyle get progressAxisLabel => _videoSemibold(completionMetricCaption);
  TextStyle get reorderHint => caption.copyWith(height: 16 / 12, color: glassText.withAlpha(166));
  TextStyle get restSection => workoutSection.copyWith(color: const Color(0xFFA8A194));
  TextStyle get restCaption => caption.copyWith(color: const Color(0xFFA8A194));
  TextStyle get videoInactiveChipLabel => videoCounter.copyWith(color: glassText.withAlpha(153));
  TextStyle get overviewStageTitle => stageTitle.copyWith(fontFamily: FontFamily.barlowCondensed);
  TextStyle get overviewExerciseBadge => s12.w600.accent.copyWith(fontFamily: FontFamily.sora, height: 15 / 12, letterSpacing: 0);
  TextStyle get stageCaption => caption.copyWith(fontFamily: FontFamily.sora);
  TextStyle get progressHero => _display(s48.w700.primary,48,58,0);
  TextStyle get progressUnit => _display(s20.w700.secondary,20,24,0);
  TextStyle get progressBarLabel => _display(s14.w700.onAccent,14,17,0).copyWith(color: const Color(0xFF000000));
  TextStyle get reorderTitle => _display(s48.w700.primary, 48, 48, 0);
  TextStyle get overviewTitle => _display(s48.w700.primary, 60, 60, 0);
  TextStyle get overviewEyebrow => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: .96);

  TextStyle get sheetDisplay => _display(s28.w700.primary, 32, 32, 0).copyWith(color: glassText);
  TextStyle get glassButtonLabel => _display(s20.w700.primary, 20, 24, .4).copyWith(color: glassText);
  TextStyle get workoutProgressTitle => overviewEyebrow.copyWith(color: glassText.withAlpha(178));
  TextStyle _videoSemibold(TextStyle style) =>
      style.copyWith(fontWeight: FontWeight.w400, fontVariations: const [FontVariation('wght', 600)]);
  TextStyle get videoChipLabel => _videoSemibold(pillLabel);
  TextStyle get videoDockTitle => _videoSemibold(workoutExerciseTitle);
  TextStyle get videoEyebrow => _videoSemibold(workoutDay);
  TextStyle get journalOnVideo => _videoSemibold(s12.w600.accent).copyWith(height: 15 / 12, letterSpacing: 0);
  TextStyle get selectedJournalYear => _display(s28.w700.accent, 32, 38, 0);
  TextStyle get journalDone => _display(s24.w700.accent, 24, 29, 0);
  TextStyle get journalTotal => _display(s16.w700.secondary, 16, 19, 0);
  TextStyle get videoCounter => videoChipLabel.copyWith(color: glassText.withAlpha(178));
  TextStyle get videoBadge =>
      _videoSemibold(s10.w600.primary).copyWith(color: glassText, height: 1.3, letterSpacing: 0);
  TextStyle get videoInactiveMode => videoBadge.copyWith(color: glassText.withValues(alpha: .6));
  TextStyle get videoBadgeActive => videoBadge.copyWith(color: glowingButtonLabel.color);
  TextStyle get completionTitle => _display(s40.w700.primary, 44, 44, 0);
  TextStyle get completionTotal => _display(s28.w700.secondary, 28, 34, 0);
  TextStyle get completionBody => _videoSemibold(s14.w600.primary).copyWith(height: 18 / 14);
  TextStyle get completionSubtitle => s14.w400.secondary.copyWith(height: 18 / 14, letterSpacing: 0);
  TextStyle get completionMetricCaption => s10.w400.secondary.copyWith(height: 1.3);
  TextStyle get completionCount => _display(s48.w700.primary, 72, 72, 0);
  TextStyle get restCountdown => workoutElapsed.copyWith(height: 77 / 64);
  TextStyle get restCardTitle => _videoSemibold(s14.w600.primary);
  TextStyle get restSkip => _display(glowingButtonLabel, 18, 22, 0);
  TextStyle get videoLogButton => _display(glowingButtonLabel, 16, 19, .16);
  TextStyle get compactElapsed => _display(s28.w700.primary, 32, 38, 0);
  TextStyle get compactFinish => _display(s16.w700.accent, 16, 19, 0);
  TextStyle get workoutElapsed => _display(s40.w700.primary, 64, 64, 0).copyWith(color: glassText);
  TextStyle get workoutSetsDone => _display(s28.w700.accent, 28, 34, 0);
  TextStyle get workoutSetsTotal => _display(s20.w700.secondary, 20, 24, .2);
  TextStyle get activeExerciseTitle => _videoSemibold(s16.w600.primary).copyWith(height: 20 / 16, letterSpacing: 0);
  TextStyle get workoutExerciseTitle => s16.w600.primary.copyWith(height: 20 / 16, letterSpacing: 0, color: glassText);
  TextStyle get workoutSection => phaseLabel.copyWith(letterSpacing: 1.2);
  TextStyle get roundCount =>
      _videoSemibold(s10.w600.primary).copyWith(height: 1.3, letterSpacing: 0, color: glassText.withValues(alpha: .85));
  TextStyle get skippedRounds => s10.w400.secondary.copyWith(height: 1.3, letterSpacing: 0);
  TextStyle get workoutSetValue => s16.w600.primary.copyWith(fontFamily: FontFamily.sora, height: 20 / 16, letterSpacing: 0);
  TextStyle get workoutSetTarget => caption.copyWith(fontFamily: FontFamily.sora);
  TextStyle get workoutSetAction => _videoSemibold(pillLabel);
  TextStyle get workoutSetNumber => s12.w600.secondary.copyWith(fontFamily: FontFamily.sora, height: 15 / 12, letterSpacing: 0);
  TextStyle get workoutSetColumn => _videoSemibold(s10.w600.secondary).copyWith(height: 13 / 10, letterSpacing: .6);
  TextStyle get glowingButtonLabel =>
      _display(s20.w700.onGradient, 20, 24, .4).copyWith(color: const Color(0xFF000000));

  TextStyle _display(TextStyle base, double size, double lineHeight, double tracking) => base.copyWith(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: lineHeight / size,
    letterSpacing: tracking,
  );
}
