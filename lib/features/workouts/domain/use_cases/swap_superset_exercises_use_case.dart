import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/failures/swap_superset_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';

/// Each overview owns its confirmed snapshot and the latest unsent order.
class SwapSupersetExercisesUseCase {
  SwapSupersetExercisesUseCase(this._reorderUseCase, this._loadOverviewUseCase);

  final ReorderWorkoutExercisesUseCase _reorderUseCase;
  final LoadWorkoutOverviewUseCase _loadOverviewUseCase;
  WorkoutOverviewContent? _confirmed;
  List<WorkoutExercise>? _pending;

  bool get hasPending => _pending != null;

  Either<SwapSupersetExercisesFailure, WorkoutOverviewContent?> swap(
    WorkoutOverviewContent content, {
    required String supersetId,
    required int index,
  }) {
    final workout = content.workout;
    if (workout.status == 'finished' || supersetId.isEmpty || index < 0) return right(null);
    if (_confirmed case final active? when active.workout.id != workout.id) return right(null);
    final rows = content.exercises;
    final first = rows.indexWhere((item) => item.planned.supersetId == supersetId);
    if (first < 0 || index >= workoutGroupEnd(rows, first) - first - 1) return right(null);
    final position = first + index;

    final reordered = [...rows];
    reordered[position] = rows[position + 1];
    reordered[position + 1] = rows[position];
    if (workout is WorkoutTemplate) {
      final ids = reordered.map((item) => item.planned.id).toList(growable: false);
      return _loadOverviewUseCase
          .contentFor(workout.withRows(ids))
          .leftMap((failure) => SwapSupersetExercisesFailure.invalidContent(content, failure.error));
    }

    _confirmed ??= content;
    final preview = List<WorkoutExercise>.unmodifiable(reordered);
    _pending = preview;
    return right(WorkoutOverviewContent(workout: workout, exercises: preview));
  }

  /// Send one snapshot. A newer preview remains visible until its own write completes.
  Future<Either<SwapSupersetExercisesFailure, WorkoutOverviewContent?>> save() async {
    final rows = _pending;
    final confirmed = _confirmed;
    if (rows == null || confirmed == null) return right(null);
    _pending = null;
    try {
      final ids = List<String>.unmodifiable(rows.map((item) => item.planned.id));
      final result = await _reorderUseCase.execute(workoutId: confirmed.workout.id, plannedExerciseIds: ids);
      if (result.getFailure() case final failure?) {
        return _rollback(SwapSupersetExercisesFailure.reorder(confirmed, failure));
      }
      final workout = result.getSuccess()!;
      if (workout.id != confirmed.workout.id) {
        return _rollback(
          SwapSupersetExercisesFailure.invalidContent(confirmed, const ApiError(type: ApiErrorType.invalidResponse)),
        );
      }
      if (workout.status == 'finished') {
        _clear();
        return right(WorkoutOverviewContent(workout: workout, exercises: const []));
      }
      final content = _loadOverviewUseCase.contentFor(workout);
      if (content.getFailure() case final failure?) {
        return _rollback(SwapSupersetExercisesFailure.invalidContent(confirmed, failure.error));
      }
      final saved = content.getSuccess()!;
      if (_pending case final newer?) {
        _confirmed = saved;
        return right(WorkoutOverviewContent(workout: workout, exercises: newer));
      }
      _clear();
      return right(saved);
    } catch (_) {
      return _rollback(SwapSupersetExercisesFailure.unknown(confirmed, const ApiError(type: ApiErrorType.unknown)));
    }
  }

  Either<SwapSupersetExercisesFailure, WorkoutOverviewContent?> _rollback(SwapSupersetExercisesFailure failure) {
    _clear();
    return left(failure);
  }

  void _clear() {
    _confirmed = null;
    _pending = null;
  }
}
