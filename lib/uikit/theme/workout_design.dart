import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/widgets.dart';

abstract final class WorkoutColors {
  static const restSurface = Color(0xCC14171B);
  static const restMuted = Color(0xFF8F9DAC);
  static const header = Color(0xFF0B0A07);
  static const compactInk = Color(0xFF131619);
  static const actionSheet = Color(0xE0111316);
  static const destructive = Color(0xFFFF5C5E);
  static const sheetBarrier = Color(0x8C000000);
  static const background = Color(0xFF0C0A07);
  static const accent = Color(0xFF6ED1F5);
  static const panel = Color(0xFF15171B);
  static const day = Color(0xFF111417);
  static const muted = Color(0xFF8794A2);
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const description = Color(0xB8FFFFFF);
  static const selectedWeekdayInk = Color(0xB3000000);
  static const indexInk = Color(0xE66ED1F5);
  static const tabInk = Color(0xBFFFFFFF);
  static const panelBorder = Color(0x0DFFFFFF);
  static const divider = Color(0x14FFFFFF);
  static const chipFill = Color(0x1AFFFFFF);
  static const chipBorder = Color(0x29FFFFFF);
  static const badge = Color(0x296ED1F5);
  static const buttonGlow = Color(0x736ED1F5);
  static const dayGlow = Color(0x8C6ED1F5);
  static const glass = Color(0x471E2228);
}

abstract final class WorkoutText {
  static final restCountdown = programTitle.copyWith(height: 77 / 64);
  static final restSection = phaseLabel.copyWith(color: WorkoutColors.restMuted);
  static final restCaption = caption.copyWith(color: WorkoutColors.restMuted);
  static final restCardTitle = featuredExerciseTitle.copyWith(fontSize: 14, height: 18 / 14);
  static final restSkip = featuredAction.copyWith(fontSize: 18, height: 22 / 18, letterSpacing: 0);
  static final historyLink = restCardTitle.copyWith(color: WorkoutColors.accent);
  static final historyEyebrow = workoutDay.copyWith(color: WorkoutColors.muted, letterSpacing: .96);
  static final historyUnit = compactFinish.copyWith(color: WorkoutColors.muted, fontSize: 14);
  static final disabledDiscard = secondaryAction.copyWith(color: WorkoutColors.destructive.withValues(alpha: .45));
  static final completionCount = programTitle.copyWith(fontSize: 72);
  static final completionTotal = journalTitle.copyWith(color: WorkoutColors.muted);
  static final completionTitle = sectionTitle.copyWith(fontSize: 44, height: 1);
  static final finishEyebrow = workoutDay.copyWith(letterSpacing: .96);
  static final finishDescription = caption.copyWith(fontSize: 14, height: 18 / 14);
  static final quickSetting = pillLabel.copyWith(color: const Color(0xD9FFFFFF));
  static final videoCounter = pillLabel.copyWith(color: white70);
  static final inactiveChip = pillLabel.copyWith(color: const Color(0x99FFFFFF));
  static final videoBadge = featuredTag.copyWith(color: WorkoutColors.white, letterSpacing: 0);
  static final activeVideoBadge = videoBadge.copyWith(color: WorkoutColors.black);
  static final inactiveMode = videoBadge.copyWith(color: const Color(0x99FFFFFF));
  static final videoLogAction = compactFinish.copyWith(letterSpacing: .16);
  static final noteInput = programDescription.copyWith(fontSize: 16, height: 1.5, color: WorkoutColors.white);
  static final noteHint = noteInput.copyWith(color: WorkoutColors.muted);
  static final noteBody = noteInput.copyWith(fontSize: 14, height: 20 / 14);
  static final journalHero = sectionTitle.copyWith(fontSize: 48, height: 58 / 48);
  static final journalWeekday = setColumn.copyWith(letterSpacing: 0);
  static final journalPastDay = stageTitle.copyWith(color: WorkoutColors.muted);
  static final journalFutureDay = stageTitle.copyWith(color: const Color(0x40FFFFFF));
  static final journalSelectedDay = stageTitle.copyWith(color: WorkoutColors.black);
  static final journalEditHint = caption.copyWith(color: const Color(0xCCFFFFFF));
  static final journalTitle = sectionTitle.copyWith(fontSize: 28, height: 34 / 28);
  static final journalDone = date.copyWith(color: WorkoutColors.accent);
  static final journalTotal = compactFinish.copyWith(color: WorkoutColors.muted);
  static final progressTitle = programEyebrow.copyWith(color: white70, height: 15 / 12);
  static const white70 = Color(0xB3FFFFFF);
  static final compactFinish = featuredAction.copyWith(fontSize: 16, height: 19 / 16, letterSpacing: 0);
  static final setsDone = programTitle.copyWith(fontSize: 28, height: 34 / 28, color: WorkoutColors.accent);
  static final setsTotal = featuredAction.copyWith(color: WorkoutColors.muted, letterSpacing: 0);
  static final setColumn = featuredTag.copyWith(color: WorkoutColors.muted);
  static final roundCount = featuredTag.copyWith(color: const Color(0xD9FFFFFF), letterSpacing: 0);
  static final skippedRounds = caption.copyWith(fontSize: 10, height: 1.3);
  static final sheetTitle = sectionTitle.copyWith(height: 1);
  static final destructiveAction = featuredExerciseTitle.copyWith(color: WorkoutColors.destructive);
  static final overviewTitle = programTitle.copyWith(fontSize: 60, height: 1);
  static final overviewEyebrow = programEyebrow.copyWith(height: 15 / 12);
  static final phaseLabel = weekday.copyWith(letterSpacing: 1.2);
  static final stageNumber = featuredTag.copyWith(color: WorkoutColors.muted, letterSpacing: .4);
  static final stageTitle = featuredAction.copyWith(color: WorkoutColors.white, letterSpacing: 0);
  static final supersetLabel = sectionAction.copyWith(letterSpacing: .48);
  static final secondaryAction = featuredAction.copyWith(color: WorkoutColors.white);

  static const programEyebrow = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0.96,
    color: WorkoutColors.accent,
  );
  static const programTitle = TextStyle(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontSize: 64,
    height: 64 / 64,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: WorkoutColors.white,
  );
  static const programDescription = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: WorkoutColors.description,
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
  static const selectedWeekday = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0.48,
    color: WorkoutColors.selectedWeekdayInk,
  );
  static const date = TextStyle(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontSize: 24,
    height: 29 / 24,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: WorkoutColors.white,
  );
  static const pastDate = TextStyle(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontSize: 24,
    height: 29 / 24,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: WorkoutColors.muted,
  );
  static const selectedDate = TextStyle(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontSize: 24,
    height: 29 / 24,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: WorkoutColors.black,
  );
  static const featuredTag = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 10,
    height: 13 / 10,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0.6,
    color: WorkoutColors.accent,
  );
  static const featuredTitle = TextStyle(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontSize: 40,
    height: 40 / 40,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: WorkoutColors.white,
  );
  static const caption = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: WorkoutColors.muted,
  );
  static const exerciseNumber = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0,
    color: WorkoutColors.indexInk,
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
  static const sectionAction = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 12,
    height: 15 / 12,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0,
    color: WorkoutColors.accent,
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
  static const workoutRowTitle = TextStyle(
    fontFamily: FontFamily.firaSansExtraCondensed,
    fontSize: 24,
    height: 28 / 24,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: WorkoutColors.white,
  );
  static const tabSelected = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 10,
    height: 13 / 10,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0,
    color: WorkoutColors.accent,
  );
  static const tab = TextStyle(
    fontFamily: FontFamily.onest,
    fontSize: 10,
    height: 13 / 10,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0,
    color: WorkoutColors.tabInk,
  );
}
