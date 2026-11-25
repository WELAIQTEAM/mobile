import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/widgets.dart';

abstract final class WorkoutColors {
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
