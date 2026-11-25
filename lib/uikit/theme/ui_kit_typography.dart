import 'package:fitai/uikit/theme/legacy_font_family.dart';
import 'package:flutter/widgets.dart';

@immutable
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitTextStyle {
  UiKitTextStyle(TextStyle style, Color primary, Color secondary, Color onAccent, Color accent, Color onGradient)
    : primary = style.copyWith(color: primary),
      secondary = style.copyWith(color: secondary),
      onAccent = style.copyWith(color: onAccent),
      accent = style.copyWith(color: accent),
      onGradient = style.copyWith(color: onGradient);

  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final TextStyle primary;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final TextStyle secondary;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final TextStyle onAccent;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final TextStyle accent;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final TextStyle onGradient;
}

@immutable
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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

  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitTextStyle w400;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitTextStyle w600;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitTextStyle w700;
}

@immutable
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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
         fontFamily: LegacyFontFamily.onest,
         fontSize: 12,
         height: 16 / 12,
         fontWeight: FontWeight.w400,
         color: muted,
       ),
       s12Line20Muted = TextStyle(
         fontFamily: LegacyFontFamily.onest,
         fontSize: 12,
         height: 20 / 12,
         fontWeight: FontWeight.w400,
         color: muted,
       ),
       s14Muted = TextStyle(
         fontFamily: LegacyFontFamily.onest,
         fontSize: 14,
         height: 20 / 14,
         fontWeight: FontWeight.w400,
         color: muted,
       ),
       s10 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 10, height: 16 / 10),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s12 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 12, height: 16 / 12),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s13 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 13, height: 20 / 13),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s14 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 14, height: 20 / 14),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s14Line24 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 14, height: 24 / 14),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s16 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 16, height: 24 / 16),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s20 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 20, height: 28 / 20),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s24 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 24, height: 29 / 24),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s24Line32 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 24, height: 32 / 24),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s28 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 28, height: 36 / 28),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s40 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 40, height: 48 / 40),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       ),
       s48 = UiKitWeightedTextStyle(
         const TextStyle(fontFamily: LegacyFontFamily.onest, fontSize: 48, height: 56 / 48),
         primary,
         secondary,
         onAccent,
         accent,
         onGradient,
       );

  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final TextStyle s12Muted;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final TextStyle s12Line20Muted;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final TextStyle s14Muted;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s10;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s12;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s13;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s14;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s14Line24;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s16;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s20;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s24;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s24Line32;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s28;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s40;
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final UiKitWeightedTextStyle s48;

  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get programTitle => _display(s48.w700.primary, 64, 64, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get collapsedProgramTitle => _display(s28.w700.primary, 28, 32, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get programEyebrow => s12.w600.accent.copyWith(height: 16 / 12, letterSpacing: .96);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get programDescription =>
      s16.w400.primary.copyWith(height: 1.5, letterSpacing: 0, color: glassText.withValues(alpha: .72));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get sectionTitle => _display(s28.w700.primary, 32, 38, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get featuredTitle => _display(s40.w700.primary, 40, 40, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get featuredTag => s10.w600.accent.copyWith(height: 1.3, letterSpacing: .6);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get featuredExerciseTitle => s16.w600.primary.copyWith(height: 20 / 16, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get featuredAction => _display(s20.w700.onAccent, 20, 24, .4).copyWith(color: const Color(0xFF000000));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutDay => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: .72);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get completedWorkoutDay => _videoSemibold(programEyebrow).copyWith(height: 15 / 12);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get completedWorkoutTitle => _display(s28.w700.primary, 28, 34, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutRowTitle => _display(s24.w700.primary, 24, 28, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get exerciseNumber =>
      s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: 0, color: s12.w600.accent.color!.withAlpha(229));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get sectionAction => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle calendarWeekday(bool selected) => s12.w600.secondary.copyWith(
    fontFamily: LegacyFontFamily.sora,
    height: 15 / 12,
    letterSpacing: .48,
    color: selected ? const Color(0xB2000000) : null,
  );
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle calendarNumber({required bool selected, required bool past}) => _display(
    past ? s24.w700.secondary : s24.w700.primary,
    24,
    29,
    0,
  ).copyWith(fontFamily: LegacyFontFamily.barlowCondensed, color: selected ? const Color(0xFF000000) : null);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle navigationTab(bool selected) =>
      s10.w600.accent.copyWith(
        fontFamily: LegacyFontFamily.sora,
        fontFamilyFallback: const [LegacyFontFamily.onest],
        height: 1.3,
        letterSpacing: 0,
        color: selected ? null : const Color(0xBFFFFFFF),
      );

  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get caption => s12.w400.secondary.copyWith(height: 15 / 12, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  final Color glassText;

  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get pillLabel => s12.w600.primary.copyWith(height: 15 / 12, letterSpacing: 0, color: glassText);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get supersetTitle => _videoSemibold(s12.w600.accent).copyWith(height: 15 / 12, letterSpacing: .48);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get phaseLabel => s12.w600.secondary.copyWith(height: 15 / 12, letterSpacing: .96);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get stageTitle => _display(s20.w700.primary, 20, 24, .2);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get stageNumber => s10.w600.secondary.copyWith(fontFamily: LegacyFontFamily.sora, height: 1.3, letterSpacing: .4);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get progressInactiveTab => videoChipLabel.copyWith(color: glassText.withAlpha(178));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get progressDelta => _videoSemibold(s14.w600.accent).copyWith(height:18/14);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get progressSelectedTab => videoChipLabel.copyWith(color: const Color(0xFF000000));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get progressAxisLabel => _videoSemibold(completionMetricCaption);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get reorderHint => caption.copyWith(height: 16 / 12, color: glassText.withAlpha(166));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get restSection => workoutSection.copyWith(color: const Color(0xFFA8A194));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get restCaption => caption.copyWith(color: const Color(0xFFA8A194));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get videoInactiveChipLabel => videoCounter.copyWith(color: glassText.withAlpha(153));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get overviewStageTitle => stageTitle.copyWith(fontFamily: LegacyFontFamily.barlowCondensed);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get overviewExerciseBadge => s12.w600.accent.copyWith(fontFamily: LegacyFontFamily.sora, height: 15 / 12, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get stageCaption => caption.copyWith(fontFamily: LegacyFontFamily.sora);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get progressHero => _display(s48.w700.primary,48,58,0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get progressUnit => _display(s20.w700.secondary,20,24,0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get progressBarLabel => _display(s14.w700.onAccent,14,17,0).copyWith(color: const Color(0xFF000000));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get reorderTitle => _display(s48.w700.primary, 48, 48, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get overviewTitle => _display(s48.w700.primary, 60, 60, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get overviewEyebrow => s12.w600.accent.copyWith(height: 15 / 12, letterSpacing: .96);

  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get sheetDisplay => _display(s28.w700.primary, 32, 32, 0).copyWith(color: glassText);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get glassButtonLabel => _display(s20.w700.primary, 20, 24, .4).copyWith(color: glassText);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutProgressTitle => overviewEyebrow.copyWith(color: glassText.withAlpha(178));
  TextStyle _videoSemibold(TextStyle style) =>
      style.copyWith(fontWeight: FontWeight.w400, fontVariations: const [FontVariation('wght', 600)]);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get videoChipLabel => _videoSemibold(pillLabel);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get videoDockTitle => _videoSemibold(workoutExerciseTitle);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get videoEyebrow => _videoSemibold(workoutDay);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get journalOnVideo => _videoSemibold(s12.w600.accent).copyWith(height: 15 / 12, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get selectedJournalYear => _display(s28.w700.accent, 32, 38, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get journalDone => _display(s24.w700.accent, 24, 29, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get journalTotal => _display(s16.w700.secondary, 16, 19, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get videoCounter => videoChipLabel.copyWith(color: glassText.withAlpha(178));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get videoBadge =>
      _videoSemibold(s10.w600.primary).copyWith(color: glassText, height: 1.3, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get videoInactiveMode => videoBadge.copyWith(color: glassText.withValues(alpha: .6));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get videoBadgeActive => videoBadge.copyWith(color: glowingButtonLabel.color);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get completionTitle => _display(s40.w700.primary, 44, 44, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get completionTotal => _display(s28.w700.secondary, 28, 34, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get completionBody => _videoSemibold(s14.w600.primary).copyWith(height: 18 / 14);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get completionSubtitle => s14.w400.secondary.copyWith(height: 18 / 14, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get completionMetricCaption => s10.w400.secondary.copyWith(height: 1.3);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get completionCount => _display(s48.w700.primary, 72, 72, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get restCountdown => workoutElapsed.copyWith(height: 77 / 64);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get restCardTitle => _videoSemibold(s14.w600.primary);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get restSkip => _display(glowingButtonLabel, 18, 22, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get videoLogButton => _display(glowingButtonLabel, 16, 19, .16);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get compactElapsed => _display(s28.w700.primary, 32, 38, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get compactFinish => _display(s16.w700.accent, 16, 19, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutElapsed => _display(s40.w700.primary, 64, 64, 0).copyWith(color: glassText);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutSetsDone => _display(s28.w700.accent, 28, 34, 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutSetsTotal => _display(s20.w700.secondary, 20, 24, .2);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get activeExerciseTitle => _videoSemibold(s16.w600.primary).copyWith(height: 20 / 16, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutExerciseTitle => s16.w600.primary.copyWith(height: 20 / 16, letterSpacing: 0, color: glassText);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutSection => phaseLabel.copyWith(letterSpacing: 1.2);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get roundCount =>
      _videoSemibold(s10.w600.primary).copyWith(height: 1.3, letterSpacing: 0, color: glassText.withValues(alpha: .85));
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get skippedRounds => s10.w400.secondary.copyWith(height: 1.3, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutSetValue => s16.w600.primary.copyWith(fontFamily: LegacyFontFamily.sora, height: 20 / 16, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutSetTarget => caption.copyWith(fontFamily: LegacyFontFamily.sora);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutSetAction => _videoSemibold(pillLabel);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutSetNumber => s12.w600.secondary.copyWith(fontFamily: LegacyFontFamily.sora, height: 15 / 12, letterSpacing: 0);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get workoutSetColumn => _videoSemibold(s10.w600.secondary).copyWith(height: 13 / 10, letterSpacing: .6);
  @Deprecated('Legacy FitAI UI. Replace during screen migration.')
  TextStyle get glowingButtonLabel =>
      _display(s20.w700.onGradient, 20, 24, .4).copyWith(color: const Color(0xFF000000));

  TextStyle _display(TextStyle base, double size, double lineHeight, double tracking) => base.copyWith(
    fontFamily: LegacyFontFamily.firaSansExtraCondensed,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: lineHeight / size,
    letterSpacing: tracking,
  );
}
