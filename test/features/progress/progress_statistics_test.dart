import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  WorkoutHistory workout(DateTime date, int weight) => WorkoutHistory(
    id: date.toString(),
    title: 'Legs',
    startedAt: date,
    finishedAt: date,
    exercises: [
      WorkoutHistoryExercise(
        id: 'execution',
        exerciseId: 'squat',
        name: 'Squat',
        outcome: WorkoutHistoryExerciseOutcome.performed,
        muscles: const [
          ExerciseMuscle(muscleId: 1, profileKind: 'primary', displayPercentage: 75),
          ExerciseMuscle(muscleId: 2, profileKind: 'secondary', displayPercentage: 25),
        ],
        sets: [
          WorkoutHistorySet(id: 'logged', outcome: WorkoutSetOutcome.performed, weightKg: weight, repetitions: 10),
          const WorkoutHistorySet(id: 'skipped', outcome: WorkoutSetOutcome.skipped, weightKg: 200, repetitions: 30),
        ],
      ),
    ],
  );
  final start = DateTime(2026, 11, 16), middle = DateTime(2026, 11, 18), end = DateTime(2026, 11, 20);
  final summary = ProgressSummary(
    range: ProgressRange(fromMs: start.millisecondsSinceEpoch, toMs: end.millisecondsSinceEpoch),
    totalLiftedKg: 2200,
    best: const [],
    chart: [
      ProgressInterval(fromMs: start.millisecondsSinceEpoch, toMs: middle.millisecondsSinceEpoch, valueKg: 1400),
      ProgressInterval(fromMs: middle.millisecondsSinceEpoch, toMs: end.millisecondsSinceEpoch, valueKg: 800),
    ],
  );
  test('Periods use historical records, performed sets and per-workout averages', () {
    final stats = ProgressStatistics.fromHistory(
      [
        workout(end, 80),
        workout(start, 70),
        workout(DateTime(2026, 11, 9), 75),
        workout(DateTime(2026, 11, 17), 70),
        workout(DateTime(2026, 11, 21), 100),
      ],
      const [CatalogMuscle(id: 1, name: 'Glutes'), CatalogMuscle(id: 2, name: 'Quads')],
      summary,
    );
    expect(stats.workouts, 3);
    expect(stats.sets, 3);
    expect(stats.records, 1);
    expect(stats.streak, 2);
    expect(stats.latest?.detail, contains('+5 kg'));
    expect(stats.averages, [700, 800]);
    expect(stats.muscles.map((m) => m.fraction), [.75, .25]);
  });
  test('Week totals use calendar boundaries, performed sets and proportional muscle volume', () {
    final week = ProgressWeek.fromSource(start, (
      history: [workout(start, 70), workout(DateTime(2026, 11, 15), 50), workout(DateTime(2026, 11, 23), 90)],
      muscles: const [
        CatalogMuscle(id: 1, name: 'Glutes'),
        CatalogMuscle(id: 2, name: 'Quads'),
      ],
    ), []);
    expect(week.dailySets, [1, 0, 0, 0, 0, 0, 0]);
    expect(week.dailyVolume, [700, 0, 0, 0, 0, 0, 0]);
    expect(week.previousSets, 1);
    expect(week.previousVolume, 500);
    expect(week.trained.single.name, 'Glutes');
    expect(week.byVolume.map((m) => m.volume), [525, 175]);
    expect(week.untrained.single.name, 'Quads');
    expect(week.atTarget, 0);
  });
  test('Two workouts on one day retain chronological contributions to volume and sets', () {
    final later = start.add(const Duration(hours: 8));
    final week = ProgressWeek.fromSource(start, (history: [workout(later, 40), workout(start, 60)], muscles: []), []);
    final segments = week.workoutsByDay[0]!;
    expect(segments.map((w) => w.start), [start, later]);
    expect(segments.map((w) => w.volume), [600, 400]);
    expect(segments.map((w) => w.sets), [1, 1]);
    expect(week.dailyVolume.first, 1000);
    expect(week.dailySets.first, 2);
  });
  test('Empty history has no record, streak, or muscle shares', () {
    final s = ProgressStatistics.fromHistory([], [], summary);
    expect(s.streak, 0);
    expect(s.latest, isNull);
    expect(s.muscles, isEmpty);
    expect(s.averages, [0, 0]);
  });
}
