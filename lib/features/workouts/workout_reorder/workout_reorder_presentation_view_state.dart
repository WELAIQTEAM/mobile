import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';

abstract class WorkoutReorderViewState {
  List<List<WorkoutExercise>> get groups;
  bool get isSaving;
  bool get canSave;
}

class WorkoutReorderPresentationViewState implements WorkoutReorderViewState {
  const WorkoutReorderPresentationViewState({
    required this.groups,
    required this.originalIds,
    required this.saveResult,
  });

  factory WorkoutReorderPresentationViewState.initial(WorkoutReorderInitialParams params) {
    final groups = <List<WorkoutExercise>>[];
    for (final exercise in params.exercises) {
      final supersetId = exercise.planned.supersetId;
      if (supersetId != null && supersetId.isNotEmpty && groups.isNotEmpty &&
          groups.last.first.planned.supersetId == supersetId) {
        groups.last.add(exercise);
      } else {
        groups.add([exercise]);
      }
    }
    return WorkoutReorderPresentationViewState(
      groups: List.unmodifiable(groups.map((group) => List<WorkoutExercise>.unmodifiable(group))),
      originalIds: List.unmodifiable(params.exercises.map((item) => item.planned.id)),
      saveResult: const FutureResult.empty(),
    );
  }

  @override
  final List<List<WorkoutExercise>> groups;
  final List<String> originalIds;
  final FutureResult<Either<ReorderWorkoutExercisesFailure, Workout>> saveResult;

  List<String> get orderedIds => [for (final group in groups) for (final item in group) item.planned.id];
  @override
  bool get isSaving => saveResult.isPending;
  @override
  bool get canSave {
    final ids = orderedIds;
    return !isSaving && ids.length == originalIds.length &&
        List.generate(ids.length, (index) => ids[index] != originalIds[index]).any((changed) => changed);
  }

  WorkoutReorderPresentationViewState copyWith({
    List<List<WorkoutExercise>>? groups,
    FutureResult<Either<ReorderWorkoutExercisesFailure, Workout>>? saveResult,
  }) => WorkoutReorderPresentationViewState(
    groups: groups ?? this.groups,
    originalIds: originalIds,
    saveResult: saveResult ?? this.saveResult,
  );
}
