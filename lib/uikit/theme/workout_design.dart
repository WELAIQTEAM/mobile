import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/widgets.dart';

abstract final class WorkoutColors {
  static const header = Color(0xFF0B0A07);
  static const actionSheet = Color(0xE0111316);
  static const destructive = Color(0xFFFF5C5E);
  static const sheetBarrier = Color(0x8C000000);
  static const accent = Color(0xFF6ED1F5);
  static const panel = Color(0xFF15171B);
  static const muted = Color(0xFF8794A2);
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const panelBorder = Color(0x0DFFFFFF);
  static const divider = Color(0x14FFFFFF);

}

abstract final class WorkoutText {
  static final restCardTitle = featuredExerciseTitle.copyWith(fontSize: 14, height: 18 / 14);
  static final historyEyebrow = workoutDay.copyWith(color: WorkoutColors.muted, letterSpacing: .96);
  static final disabledDiscard = secondaryAction.copyWith(color: WorkoutColors.destructive.withValues(alpha: .45));
  static final completionCount = programTitle.copyWith(fontSize: 72);
  static final completionTotal = journalTitle.copyWith(color: WorkoutColors.muted);
  static final completionTitle = sectionTitle.copyWith(fontSize: 44, height: 1);
  static final finishEyebrow = workoutDay.copyWith(letterSpacing: .96);
  static final finishDescription = caption.copyWith(fontSize: 14, height: 18 / 14);
  static final quickSetting = pillLabel.copyWith(color: const Color(0xD9FFFFFF));
  static final journalEditHint = caption.copyWith(color: const Color(0xCCFFFFFF));
  static final journalTitle = sectionTitle.copyWith(fontSize: 28, height: 34 / 28);
  static final skippedRounds = caption.copyWith(fontSize: 10, height: 1.3);
  static final phaseLabel = weekday.copyWith(letterSpacing: 1.2);
  static final stageTitle = featuredAction.copyWith(color: WorkoutColors.white, letterSpacing: 0);
  static final secondaryAction = featuredAction.copyWith(color: WorkoutColors.white);

  static const programTitle = TextStyle(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontSize: 64,
    height: 64 / 64,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: WorkoutColors.white,
  );
  static const pillLabel = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0,
    color: WorkoutColors.white,
  );
  static const sectionTitle = TextStyle(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontSize: 32,
    height: 38 / 32,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: WorkoutColors.white,
  );
  static const weekday = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0.48,
    color: WorkoutColors.muted,
  );
  static const caption = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: WorkoutColors.muted,
  );
  static const featuredExerciseTitle = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0,
    color: WorkoutColors.white,
  );
  static const featuredAction = TextStyle(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontSize: 20,
    height: 24 / 20,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.2,
    color: WorkoutColors.black,
  );
  static const workoutDay = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0.72,
    color: WorkoutColors.accent,
  );

}
