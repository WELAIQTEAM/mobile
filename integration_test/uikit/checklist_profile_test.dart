import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/splash/splash_layout.dart';
import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../../test/uikit/scenes/active_workout_scene.dart';
import '../../test/uikit/scenes/all_exercises_scene.dart';
import '../../test/uikit/scenes/all_workouts_scene.dart';
import '../../test/uikit/scenes/coach_onboarding_scene.dart';
import '../../test/uikit/scenes/exercise_actions_scene.dart';
import '../../test/uikit/scenes/exercise_progress_scene.dart';
import '../../test/uikit/scenes/home_design_scene.dart';
import '../../test/uikit/scenes/journal_details_scene.dart';
import '../../test/uikit/scenes/new_program_scene.dart';
import '../../test/uikit/scenes/overview_design_scene.dart';
import '../../test/uikit/scenes/profile_scene.dart';
import '../../test/uikit/scenes/profile_settings_scene.dart';
import '../../test/uikit/scenes/progress_design_scene.dart';
import '../../test/uikit/scenes/reorder_design_scene.dart';
import '../../test/uikit/scenes/reorder_drop_check.dart';
import '../../test/uikit/scenes/saved_workout_scene.dart';
import '../../test/uikit/scenes/video_capture_scene.dart';
import '../../test/uikit/scenes/welcome_scene.dart';
import '../../test/uikit/scenes/workout_completion_scene.dart';
import '../../test/uikit/scenes/workout_journal_scene.dart';
import 'checklist_extra_scenes.dart';
import 'overview_photos.dart';

typedef _Prepare = Future<void> Function(WidgetTester tester);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final only = const String.fromEnvironment('profileOnly').split(',');
  final photos = deviceOverviewPhotos();
  final portrait = MemoryImage(base64Decode(const String.fromEnvironment('portrait')));
  void scenario(
    String name,
    FutureOr<Widget> Function() build, {
    _Prepare? prepare,
    _Prepare? interaction,
    String action = 'dismiss-open',
  }) {
    if (only.first.isNotEmpty && !only.contains(name)) return;
    testWidgets('Profile $name', (tester) async {
      final previous = binding.framePolicy;
      binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
      addTearDown(() => binding.framePolicy = previous);
      final scene = await build();
      Future<void> open() async {
        await tester.pumpWidget(MaterialApp(key: UniqueKey(), theme: fitTheme(), home: scene));
        await tester.pumpAndSettle();
        await prepare?.call(tester);
        await tester.pumpAndSettle();
      }

      final frames = <FrameTiming>[];
      final callback = frames.addAll;
      SchedulerBinding.instance.addTimingsCallback(callback);
      addTearDown(() => SchedulerBinding.instance.removeTimingsCallback(callback));
      await tester.pumpWidget(const SizedBox.shrink());
      Future<void> drain() => Future<void>.delayed(const Duration(milliseconds: 1100));
      await drain();
      frames.clear();
      final watch = Stopwatch()..start();
      await open();
      watch.stop();
      await drain();
      List<List<int>> samples() => [
        for (final frame in frames) [frame.buildDuration.inMicroseconds, frame.rasterDuration.inMicroseconds],
      ];
      final first = samples();
      final positions = [
        for (final scroll in tester.stateList<ScrollableState>(find.byType(Scrollable)))
          if (ModalRoute.of(scroll.context)?.isCurrent != false &&
              scroll.position.hasContentDimensions &&
              scroll.position.maxScrollExtent.isFinite &&
              scroll.position.maxScrollExtent - scroll.position.minScrollExtent > 2)
            scroll.position,
      ];
      final position = positions.where((p) => p.axis == Axis.vertical).firstOrNull ?? positions.lastOrNull;
      Future<void> interact() async {
        if (interaction != null) return interaction(tester);
        if (position == null) return open();
        final start = position.pixels;
        final end = start - position.minScrollExtent > position.maxScrollExtent - start
            ? math.max(position.minScrollExtent, start - position.viewportDimension)
            : math.min(position.maxScrollExtent, start + position.viewportDimension);
        for (final target in [end, start]) {
          await position.animateTo(target, duration: const Duration(milliseconds: 350), curve: Curves.linear);
        }
      }

      await interact();
      await drain();
      frames.clear();
      for (var i = 0; i < 3; i++) {
        await interact();
      }
      await drain();
      final warm = samples();
      expect(first, isNotEmpty);
      expect(warm, isNotEmpty);
      final result = {
        'openUs': watch.elapsedMicroseconds,
        'action': interaction != null
            ? action
            : position == null
            ? 'reopen'
            : 'scroll-${position.axis.name}',
        'refreshHz': tester.view.display.refreshRate,
        'first': first,
        'warm': warm,
      };
      (binding.reportData ??= {})[name] = result;
      // Keep completed cases recoverable if a later case fails or USB disconnects.
      for (final phase in ['first', 'warm']) {
        final values = phase == 'first' ? first : warm;
        for (var i = 0; i < values.length; i += 60) {
          debugPrintSynchronously('FITAI_FRAMES $name $phase $i ${jsonEncode(values.skip(i).take(60).toList())}');
        }
      }
      debugPrintSynchronously(
        'FITAI_CASE $name ${result['openUs']} ${result['action']} ${result['refreshHz']} ${first.length} ${warm.length}',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  }

  scenario('splash', () => const SplashLayout());
  scenario('welcome', welcomeScene);
  scenario('coach_selection', () {
    configureCoachScene();
    return coachSelectionScene();
  });
  scenario('agent_setup', () {
    configureCoachScene();
    return agentSetupScene();
  });
  scenario('new_program', () => const NewProgramScene());
  scenario('home', () => const HomeDesignScene());
  scenario('home_done', () => const HomeDesignScene(completed: true));
  scenario('exercise_actions', () => ExerciseActionsScene(photos));
  scenario('overview', () => overviewDesignScene(photos));
  scenario('reorder', () => reorderDesignScene(photos));
  scenario(
    'reorder_drag',
    () => reorderDesignScene(photos),
    action: 'drag-and-return',
    interaction: (tester) async {
      final drag = await tester.startGesture(tester.getCenter(find.text('A2')));
      for (final dy in [-4.0, 4.0]) {
        for (var i = 0; i < 21; i++) {
          await drag.moveBy(Offset(0, dy));
          await tester.pump(const Duration(milliseconds: 8));
        }
      }
      await drag.up();
      await tester.pumpAndSettle();
    },
  );
  scenario(
    'superset_split',
    () => splitDesignScene(photos),
    action: 'split-and-undo',
    interaction: (tester) async {
      final drag = await pullSupersetRow(tester, 'A2');
      await drag.up();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
    },
  );
  scenario('replace_exercise', () => replacementProfileScene(photos));
  scenario('rest_duration', restProfileScene);
  for (final (name, mode, prepare) in <(String, WorkoutSceneMode, _Prepare?)>[
    ('active_start', WorkoutSceneMode.listStart, null),
    ('active_complete', WorkoutSceneMode.listComplete, null),
    ('active_list', WorkoutSceneMode.list, null),
    ('active_scrolled', WorkoutSceneMode.list, scrollWorkout),
    ('active_rest', WorkoutSceneMode.listRest, scrollToRoundRest),
    (
      'active_leave',
      WorkoutSceneMode.listLeave,
      (t) async {
        await t.tap(find.byTooltip('Back'));
        await t.pumpAndSettle();
        expect(find.text('LEAVE WORKOUT?'), findsOneWidget);
      },
    ),
    ('list_exercise', WorkoutSceneMode.listHistory, (t) => openListHistory(t, allSessions: false)),
    ('list_sessions', WorkoutSceneMode.listHistory, (t) => openListHistory(t, allSessions: true)),
    ('finish_list', WorkoutSceneMode.finishList, (t) => openFinishConfirmation(t, list: true)),
    ('finish_video', WorkoutSceneMode.finishVideo, (t) => openFinishConfirmation(t, list: false)),
    ('workout_video', WorkoutSceneMode.video, null),
    ('workout_rest', WorkoutSceneMode.rest, null),
    ('video_actions', WorkoutSceneMode.settings, openVideoSettings),
    ('video_journal', WorkoutSceneMode.journal, (t) => openVideoJournal(t)),
    ('video_journal_scrolled', WorkoutSceneMode.journal, (t) => openVideoJournal(t, scrolled: true)),
    ('journal_exercise', WorkoutSceneMode.journalActions, openJournalExercise),
    for (final note in ['note_empty', 'note_filled', 'note_saved'])
      (
        note,
        note == 'note_saved' ? WorkoutSceneMode.noteSaved : WorkoutSceneMode.noteEditor,
        (t) => openWorkoutNote(t, note),
      ),
  ]) {
    scenario(name, () {
      installStillVideo(MemoryImage(base64Decode(const String.fromEnvironment('videoFrame'))));
      return activeWorkoutScene(photos, mode: mode, historyThroughNovember13: name == 'list_exercise');
    }, prepare: prepare);
  }
  for (final name in ['summary', 'leave']) {
    scenario(
      name,
      () => completionScene(const String.fromEnvironment('back'), const String.fromEnvironment('front'), name),
      prepare: name == 'leave' ? openCompletionLeave : null,
      interaction: name == 'leave'
          ? (tester) async {
              await tester.tap(find.text('KEEP WORKOUT'));
              await tester.pumpAndSettle();
              await openCompletionLeave(tester);
            }
          : null,
    );
  }
  scenario('share', savedWorkoutScene);
  for (final entry in calendarScenarios.entries) {
    scenario(entry.key, () => workoutJournalScene(selectedDay: entry.value));
  }
  for (final name in ['review', 'edited', 'history']) {
    scenario(name, () => journalDetailsScene(photos, name), prepare: name == 'edited' ? editJournalScene : null);
  }
  scenario('progress', () => progressDesignScene(photos));
  for (final measure in ProgressMeasure.values) {
    scenario(measure.slug, () => detailDesignScene(measure));
  }
  scenario('all_workouts', allWorkoutsScene);
  scenario('all_exercises', () => allExercisesScene(photos));
  scenario('exercise_progress', () => exerciseProgressScene(photos['deadlift']!));
  scenario('profile', () => profileScene(portrait));
  scenario('profile_multiple', () => profileScene(portrait, multiple: true));
  for (final name in profileSettingsScenes) {
    scenario(name, () => profileSettingsScene(name, portrait), prepare: (t) => prepareProfileSheet(t, name));
  }
}
