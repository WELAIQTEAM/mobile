import 'package:fitai/features/workouts/workout/video/journal_exercise_sheet.dart';
import 'package:fitai/features/workouts/presentation/exercise_video.dart';
import 'dart:convert';
import 'package:fitai/features/workouts/workout/video/workout_rest_view.dart';
import 'dart:io';
import 'package:fitai/gen/fonts.gen.dart';
import '../scenes/video_capture_scene.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/active_workout_scene.dart';
import '../scenes/overview_design_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Rest controls adjust by 15 seconds and skip once', (tester) async {
    final adjustments = <int>[];
    var skips = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorkoutRestView(
            clock: const WorkoutRestClock(seconds: 112, duration: 135),
            next: null,
            onAdjust: adjustments.add,
            onSkip: () => skips++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('−15s'));
    await tester.tap(find.text('+15s'));
    await tester.tap(find.text('SKIP REST'));
    expect(adjustments, [-15, 15]);
    expect(skips, 1);
  });
  for (final scenario in [
    'workout_video',
    'video_journal',
    'video_journal_scrolled',
    'workout_rest',
    'video_actions',
    'journal_exercise',
    'finish_video',
    'finish_list',
    'note_empty',
    'note_filled',
    'note_saved',
  ]) {
    testWidgets('Video workout $scenario', (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('video_workout_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(393, scenario == 'video_journal' ? 1116 : 852);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final (family, asset) in [
        ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
        (FontFamily.onest, 'assets/fonts/Onest.ttf'),
        (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
      }
      final photos = overviewPhotos(
        jsonDecode(File('test/uikit/scenes/overview_photos.json').readAsStringSync()) as Map<String, dynamic>,
      );
      final frame = switch (scenario) {
        'workout_video' => 'workout_video_round.webp',
        'workout_rest' => 'workout_video_overview.webp',
        _ => 'workout_video.jpg',
      };
      final still = MemoryImage(File('test/uikit/scenes/$frame').readAsBytesSync());
      installStillVideo(still);
      final journal = scenario.startsWith('video_journal');
      final exerciseMenu = scenario.startsWith('journal_');
      final finish = scenario.startsWith('finish_');
      final note = scenario.startsWith('note_');
      final mode = note
          ? (scenario == 'note_saved' ? WorkoutSceneMode.noteSaved : WorkoutSceneMode.noteEditor)
          : finish
          ? (scenario == 'finish_list' ? WorkoutSceneMode.finishList : WorkoutSceneMode.finishVideo)
          : exerciseMenu
          ? WorkoutSceneMode.journalActions
          : journal
          ? WorkoutSceneMode.journal
          : scenario == 'workout_rest'
          ? WorkoutSceneMode.rest
          : scenario == 'video_actions'
          ? WorkoutSceneMode.settings
          : WorkoutSceneMode.video;
      final scene = await tester.runAsync(() => activeWorkoutScene(photos, mode: mode));
      const key = ValueKey('active-workout');
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(key: key, child: scene!),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() => precacheImage(still, tester.element(find.byKey(key))));
      await tester.pumpAndSettle();
      if (note) await openWorkoutNote(tester, scenario);
      if (finish) await openFinishConfirmation(tester, list: scenario == 'finish_list');
      if (scenario == 'video_actions') await openVideoSettings(tester);
      if (exerciseMenu) await openJournalExercise(tester);
      if (journal) await openVideoJournal(tester, scrolled: scenario == 'video_journal_scrolled');
      if (scenario == 'workout_video') {
        for (final label in ['FINISH', 'LOG A1']) {
          final paragraph = tester.renderObject<RenderParagraph>(find.text(label).hitTestable());
          expect(paragraph.didExceedMaxLines, isFalse, reason: label);
        }
      }
      bool activeVideoPlaying() =>
          tester.widgetList<ExerciseVideo>(find.byType(ExerciseVideo)).singleWhere((video) => video.isActive).isPlaying;
      if (journal || exerciseMenu || scenario == 'video_actions') expect(activeVideoPlaying(), isFalse);
      final root = find.byKey(key);
      await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutPage/$scenario.png'));
      if (finish) {
        await tester.tap(find.text('KEEP TRAINING'));
        await tester.pumpAndSettle();
        expect(find.text('FINISH WORKOUT?'), findsNothing);
        expect(find.text('FINISH').hitTestable(), findsOneWidget);
      } else if (exerciseMenu) {
        final sheet = find.byType(JournalExerciseSheet);
        expect(find.descendant(of: sheet, matching: find.text('HISTORY')), findsNothing);
        await tester.tap(find.text('Add note').hitTestable());
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
      } else if (journal) {
        await tester.tap(find.byTooltip('Collapse to video'));
        await tester.pumpAndSettle();
        expect(find.text('Tap to open log'), findsOneWidget);
        expect(activeVideoPlaying(), isTrue);
      } else if (scenario == 'workout_rest') {
        expect(find.text('1:52'), findsOneWidget);
        expect(find.text('Romanian deadlift + Goblet squat'), findsOneWidget);
      } else if (scenario == 'video_actions') {
        await tester.tap(find.text('End without saving'));
        await tester.pumpAndSettle();
        expect(find.text('WORKOUT SETTINGS'), findsOneWidget);
        await tester.tap(find.text('Sound on'));
        await tester.pumpAndSettle();
        expect(find.text('Sound off'), findsOneWidget);
        await tester.tap(find.text('Rest 2:15'));
        await tester.pumpAndSettle();
        expect(find.text('WORKOUT SETTINGS'), findsNothing);
        expect(activeVideoPlaying(), isTrue);
      } else if (!note) {
        await compareComponents(tester, root, [
          (find.byType(WorkoutVideoTitle), 'WorkoutVideoTitle/superset'),
          (find.byType(WorkoutVideoDock), 'WorkoutVideoDock/round'),
        ]);
      }
    });
  }
}
