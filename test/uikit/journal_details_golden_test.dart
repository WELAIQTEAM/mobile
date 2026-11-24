import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_page.dart';
import 'package:fitai/features/journal/details/journal_share_view.dart';
import 'journal_golden_scene.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'local_uikit_goldens.dart';

void main() {
  const enabled = bool.fromEnvironment('UIKIT_GOLDENS');
  if (enabled) JournalGoldenBinding();
  setUpAll(() async {
    if (enabled) await loadJournalGoldenFonts();
  });
  for (final (name, mode, height) in [
    ('journal_edit', JournalDetailsMode.review, 2478.0),
    ('journal_history', JournalDetailsMode.history, 2424.0),
    ('journal_share', JournalDetailsMode.share, 852.0),
    ('journal_share_stats', JournalDetailsMode.share, 852.0),
    ('journal_share_muscles', JournalDetailsMode.share, 852.0),
    ('journal_editing', JournalDetailsMode.history, 852.0),
    ('journal_actions', JournalDetailsMode.history, 852.0),
    ('journal_loading', JournalDetailsMode.history, 852.0),
    ('journal_saving', JournalDetailsMode.review, 852.0),
    ('journal_retry', JournalDetailsMode.history, 852.0),
    ('journal_note', JournalDetailsMode.history, 852.0),
  ]) {
    final hasDesign = [
      'journal_history',
      'journal_edit',
      'journal_editing',
      'journal_share',
      'journal_actions',
    ].contains(name);
    for (final flat in [false, if (hasDesign) true]) {
      final scenario = flat ? '${name}_flat' : name;
      testWidgets(scenario, (tester) async {
        final start = mode == JournalDetailsMode.history ? DateTime(2026, 11, 20, 10) : DateTime(2024, 12, 10, 10);
        if (name == 'journal_share_muscles') await cacheJournalMuscleImages(tester);
        final workout = await fixture(tester, start);
        final changed = workout.executions[1].sets[1];
        final prior = valuesOf(changed);
        final state = WorkoutJournalDetailsPresentationViewState(
          workout: name == 'journal_retry' || name == 'journal_loading' ? null : workout,
          mode: mode,
          isLoading: name == 'journal_loading',
          saving: name == 'journal_saving',
          hasError: name == 'journal_retry',
          personalBests: 2,
          edits: {
            if (name == 'journal_editing')
              changed.id: (
                outcome: prior.outcome,
                weight: 75,
                reps: prior.reps,
                seconds: prior.seconds,
                distance: prior.distance,
              ),
          },
        );
        if (mode == JournalDetailsMode.share) {
          await tester.pumpWidget(const MaterialApp(home: SizedBox()));
          await tester.runAsync(
            () => precacheImage(Assets.workout.sharePhoto.provider(), tester.element(find.byType(SizedBox).last)),
          );
        }
        await pumpJournalFrame(
          tester,
          height,
          mode == JournalDetailsMode.share
              ? JournalShareView(state: state, onDone: () {}, onError: (_) {})
              : JournalDetailsLayout(
                  state: state,
                  onLoad: () {},
                  onBack: () {},
                  onSave: () {},
                  onShare: () {},
                  onNote: (_, _) {},
                  onChange: (_, _) {},
                ),
        );
        if (name == 'journal_loading' || name == 'journal_saving') {
          await tester.pump(const Duration(milliseconds: 100));
        } else {
          await tester.pumpAndSettle();
          if (name == 'journal_actions') await tester.tap(find.byTooltip('Workout actions'));
          if (name == 'journal_note') await tester.tap(find.text('Add a note').first);
          if (name == 'journal_share_stats') await tester.tap(find.text('Stats'));
          if (name == 'journal_share_muscles') await tester.tap(find.text('Muscles'));
          await tester.pumpAndSettle();
        }
        if (flat) await flattenJournalMaterials(tester);
        await expectUIKitGolden(find.byKey(journalFrame), scenario, folder: 'pages/WorkoutJournalDetailsPage');
      }, skip: !enabled || !autoUpdateGoldenFiles && !hasDesign);
    }
  }
}

Future<Workout> fixture(WidgetTester tester, DateTime start) async {
  const items = [
    ('cat_cow', 'Cat-cow', 'warmup', null, 45, 5, null, 0),
    ('deadlift', 'Romanian deadlift', 'working', 72, null, 10, 'a', 135),
    ('goblet', 'Goblet squat', 'working', 60, null, 10, 'a', 135),
    ('squat_hold', 'Squat hold', 'working', null, null, 15, null, 135),
    ('kickback', 'Cable kickback', 'working', 72, null, 10, 'b', 105),
    ('abductor', 'Abductor machine', 'working', 60, null, 10, 'b', 135),
    ('stretch', 'Stretching', 'cooldown', null, 120, 3, null, 0),
  ];
  final exercises = <WorkoutExercise>[];
  final executions = <WorkoutExerciseExecution>[];
  for (final (id, title, kind, kg, seconds, reps, superset, rest) in items) {
    final planned = PlannedExercise(
      id: id,
      exerciseId: id,
      position: exercises.length,
      restSeconds: rest,
      supersetId: superset,
      sets: [
        for (var i = 0; i < (kind == 'working' ? 3 : 1); i++)
          PlannedSet(
            id: '$id-$i',
            position: i,
            kind: kind,
            targetDurationSec: seconds,
            targetWeightKg: kg,
            minReps: reps,
          ),
      ],
    );
    final url = 'https://workout.invalid/$id';
    exercises.add(
      WorkoutExercise(
        planned,
        Exercise(
          id: id,
          name: title,
          measurementType: seconds != null
              ? 'duration'
              : kg != null
              ? 'reps_weight'
              : 'reps',
          categoryId: 0,
          muscles: const [
            ExerciseMuscle(muscleId: 1, profileKind: 'primary', displayPercentage: 60),
            ExerciseMuscle(muscleId: 2, profileKind: 'secondary', displayPercentage: 40),
          ],
          imageUrl: url,
        ),
      ),
    );
    {
      executions.add(
        WorkoutExerciseExecution(
          id: id,
          plannedExerciseId: id,
          actualExerciseId: id,
          outcome: 'performed',
          sets: [
            for (final set in planned.sets)
              WorkoutSetExecution(
                id: set.id,
                plannedSetId: set.id,
                kind: kind,
                weightKg: kg,
                repetitions: reps,
                durationSec: seconds,
                position: set.position,
                outcome: superset == 'a' && set.position == 2 ? WorkoutSetOutcome.skipped : WorkoutSetOutcome.performed,
              ),
          ],
        ),
      );
    }
    await tester.runAsync(() async {
      final provider = CachedNetworkImageProvider(url);
      if (PaintingBinding.instance.imageCache.containsKey(provider)) return;
      final bytes = await File('test/uikit/fixtures/$id.png').readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      PaintingBinding.instance.imageCache.putIfAbsent(
        provider,
        () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: frame.image))),
      );
    });
  }

  return Workout(
    id: 'test',
    title: 'Legs & glutes',
    status: 'finished',
    startedAt: start,
    finishedAt: start.add(const Duration(minutes: 52, seconds: 18)),
    plan: [for (final e in exercises) e.planned],
    exercises: [for (final e in exercises) e.exercise],
    executions: executions,
  );
}
