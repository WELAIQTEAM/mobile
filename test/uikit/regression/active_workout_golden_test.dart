import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:fitai/features/workouts/workout/list/workout_leave_sheet.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'dart:convert';
import 'dart:io';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_sheet.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_active_exercise_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/active_workout_scene.dart';
import '../scenes/overview_design_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  for (final scenario in [
    'active_rest',
    'active_complete',
    'active_start',
    'active_leave',
    'active_list',
    'active_scrolled',
    'list_exercise',
    'list_sessions',
  ]) {
    final history = scenario.startsWith('list_');
    final complete = scenario == 'active_complete';
    final compact = !complete && scenario != 'active_list' && scenario != 'active_start';
    testWidgets('Active workout list $scenario', (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('active_workout_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = complete
          ? const Size(393, 2590)
          : compact
          ? activeScrolledSize
          : activeListSize;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final (family, asset) in [
        if (history) ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
        (FontFamily.onest, 'assets/fonts/Onest.ttf'),
        (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
      }
      final photos = overviewPhotos(
        jsonDecode(File('test/uikit/scenes/overview_photos.json').readAsStringSync()) as Map<String, dynamic>,
      );
      final scene = await tester.runAsync(
        () => activeWorkoutScene(
          photos,
          historyThroughNovember13: scenario == 'list_exercise',
          mode: complete
              ? WorkoutSceneMode.listComplete
              : scenario == 'active_rest'
              ? WorkoutSceneMode.listRest
              : scenario == 'active_leave'
              ? WorkoutSceneMode.listLeave
              : scenario == 'active_start'
              ? WorkoutSceneMode.listStart
              : history
              ? WorkoutSceneMode.listHistory
              : WorkoutSceneMode.list,
        ),
      );
      const key = ValueKey('active-workout');
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(key: key, child: scene!),
        ),
      );
      await tester.pumpAndSettle();
      if (history) {
        await openListHistory(tester, allSessions: true);
        if (scenario == 'list_exercise') {
          await tester.tap(find.byTooltip('Back to exercise'));
          await tester.pumpAndSettle();
        }
        final sheet = find.byType(JournalExerciseSheet);
        final group = find.ancestor(of: find.byType(AnimatedModalBarrier), matching: find.byType(BackdropGroup));
        final strips = find.descendant(
          of: group,
          matching: find.byWidgetPredicate((widget) => widget is ClipRect && widget.clipper != null),
        );
        final viewport = tester.getRect(group);
        final clips = tester.widgetList<ClipRect>(strips).map((widget) => widget.clipper!.getClip(viewport.size));
        final center = tester.getCenter(sheet) - viewport.topLeft;
        expect(clips.any((clip) => clip.contains(center)), isFalse);
        for (final visible in [
          const Offset(1, 1),
          Offset(1, center.dy),
          viewport.size.bottomRight(Offset.zero) - const Offset(1, 1),
        ]) {
          expect(clips.where((clip) => clip.contains(visible)), hasLength(1));
        }
        expect(
          find.descendant(
            of: sheet,
            matching: find.byWidgetPredicate((widget) => widget is BackdropFilter && widget.enabled),
          ),
          findsNothing,
          reason: 'Only the modal barrier needs to sample the workout behind the sheet.',
        );
      } else if (scenario == 'active_rest') {
        await scrollToRoundRest(tester);
      } else if (scenario == 'active_leave') {
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.text('LEAVE WORKOUT?'), findsOneWidget);
      } else if (compact) {
        await scrollWorkout(tester);
      }
      final root = find.byKey(key);
      await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutPage/$scenario.png'));
      if (history) {
        if (scenario == 'list_sessions') {
          await tester.tap(find.byTooltip('Back to exercise'));
          await tester.pumpAndSettle();
          expect(find.text('See all sessions'), findsOneWidget);
        }
      } else if (scenario == 'active_rest') {
        expect(find.text('Rest · round 2 next'), findsOneWidget);
        expect(find.text('1:52'), findsOneWidget);
        final upcoming = tester.widget<UiKitSetRow>(
          find.byKey(const ValueKey<(String, String, int?)>(('deadlift', 'deadlift-1', null))),
        );
        expect(upcoming.highlightCurrent, isTrue);
      } else if (complete) {
        final scale = tester.widget<UiKitWorkoutScale>(find.byType(UiKitWorkoutScale));
        expect(scale.segments, everyElement(WorkoutSegmentState.highlighted));
        expect(find.text('All sets done · 2 skipped'), findsOneWidget);
        expect(find.text('FINISH WORKOUT').hitTestable(), findsOneWidget);
      } else if (scenario == 'active_start') {
        expect(find.text('0:12'), findsOneWidget);
        expect(find.text('/ 17'), findsOneWidget);
      } else if (scenario == 'active_leave') {
        await compareComponents(tester, root, [(find.byType(WorkoutLeaveSheet), 'WorkoutLeaveSheet/active')]);
      } else if (!compact) {
        await compareComponents(tester, root, [
          (find.byType(UiKitActiveExerciseCard).first, 'UiKitActiveExerciseCard/warmup'),
          (find.byType(UiKitActiveSuperset).first, 'UiKitActiveSuperset/first'),
          for (final (key, status) in [
            (const ValueKey('cat_cow:cat_cow-0'), 'done'),
            (const ValueKey('goblet:goblet-2'), 'skipped'),
            (const ValueKey<(String, String, int?)>(('squat_hold', 'squat_hold-0', null)), 'current'),
            (const ValueKey<(String, String, int?)>(('squat_hold', 'squat_hold-1', null)), 'future'),
          ])
            (find.byKey(key), 'UiKitSetRow/$status'),
        ]);
      } else {
        final card = find.widgetWithText(UiKitActiveExerciseCard, 'Squat hold');
        for (final label in ['Rest 2:15', 'Add set']) {
          final button = find.descendant(of: card, matching: find.text(label));
          expect(button, findsOneWidget);
          final filters = find.ancestor(
            of: button,
            matching: find.byWidgetPredicate((widget) => widget is BackdropFilter && widget.enabled),
          );
          expect(
            find.descendant(of: card, matching: filters),
            findsNothing,
            reason: label,
          );
        }
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 1300));
        await tester.pumpAndSettle();
        expect(tester.widget<UiKitWorkoutProgress>(find.byType(UiKitWorkoutProgress)).collapse, 0);
      }
    });
  }
}
