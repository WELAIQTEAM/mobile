import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/domain/model/failures/load_exercise_history_context_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

typedef ExerciseHistoryContext = ({Map<String, int> skippedByWorkout, List<String> muscles});

class LoadExerciseHistoryContextUseCase {
  LoadExerciseHistoryContextUseCase(this._historyUseCase, this._musclesUseCase);

  final LoadWorkoutHistoryUseCase _historyUseCase;
  final GetCatalogMusclesUseCase _musclesUseCase;
  Future<Map<int, String>>? _muscleNames;

  Future<Either<LoadExerciseHistoryContextFailure, ExerciseHistoryContext>> execute(
    String exerciseId,
    List<ProgressSet> sets,
  ) async {
    if (sets.isEmpty) return right((skippedByWorkout: const <String, int>{}, muscles: const <String>[]));
    var from = sets.first.workoutStartedAtMs, to = from;
    final workoutIds = <String>{};
    for (final set in sets) {
      workoutIds.add(set.workoutId);
      if (set.workoutStartedAtMs < from) from = set.workoutStartedAtMs;
      if (set.workoutStartedAtMs > to) to = set.workoutStartedAtMs;
    }
    final (history, names) = await (
      _historyUseCase.execute(
        fromDate: DateTime.fromMillisecondsSinceEpoch(from),
        toDate: DateTime.fromMillisecondsSinceEpoch(to),
      ),
      _muscleNames ??= Future.microtask(_loadNames),
    ).wait;
    return history.fold<Either<LoadExerciseHistoryContextFailure, ExerciseHistoryContext>>(
      (failure) => left(LoadExerciseHistoryContextFailure.unknown(failure.error)),
      (workouts) {
        final skipped = <String, int>{};
        final muscles = <int>{};
        for (final workout in workouts) {
          if (!workoutIds.contains(workout.id)) continue;
          var count = 0;
          for (final exercise in workout.exercises) {
            if (exercise.exerciseId != exerciseId) continue;
            muscles.addAll(exercise.muscles.map((m) => m.muscleId));
            count += exercise.sets.where((set) => set.outcome == WorkoutSetOutcome.skipped).length;
          }
          skipped[workout.id] = count;
        }
        return right((
          skippedByWorkout: Map<String, int>.unmodifiable(skipped),
          muscles: List<String>.unmodifiable(muscles.map((id) => names[id]).whereType<String>()),
        ));
      },
    );
  }

  // Concurrent pages share the catalog. A failed lookup must not discard skipped counts or block retries.
  Future<Map<int, String>> _loadNames() async {
    try {
      final muscles = (await _musclesUseCase.execute()).getSuccess();
      if (muscles != null) return {for (final muscle in muscles) muscle.id: muscle.name};
    } catch (_) {
      // Muscle labels are optional.
    }
    _muscleNames = null;
    return {};
  }
}
