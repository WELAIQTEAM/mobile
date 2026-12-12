import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_overview_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class LoadWorkoutOverviewUseCase {
  const LoadWorkoutOverviewUseCase(this._workouts, [this._templateFor]);
  final Future<Either<LoadHomeFailure, WorkoutTemplate>> Function(String, String, DateTime, {required bool force})?
  _templateFor;

  final WorkoutRepository _workouts;

  Future<Either<LoadWorkoutOverviewFailure, WorkoutOverviewContent>> preview(
    String programId,
    String templateId,
    DateTime date, {
    bool force = false,
  }) async {
    final result = await _templateFor!(programId, templateId, date, force: force);
    return result.fold((failure) => left(LoadWorkoutOverviewFailure.unknown(failure.error)), contentFor);
  }

  Future<Either<LoadWorkoutOverviewFailure, WorkoutOverviewContent>> execute(
    String workoutId,
  ) async {
    if (workoutId.isEmpty) {
      return failure(const LoadWorkoutOverviewFailure.missingWorkoutId());
    }
    final workoutResult = await _workouts.getById(workoutId);
    final workoutFailure = workoutResult.getFailure();
    if (workoutFailure != null) return failure(LoadWorkoutOverviewFailure.unknown(workoutFailure.error));
    final workout = workoutResult.getSuccess()!;
    if (workout.status == 'finished') {
      return success(WorkoutOverviewContent(workout: workout, exercises: const []));
    }
    return contentFor(workout);
  }

  Either<LoadWorkoutOverviewFailure, WorkoutOverviewContent> contentFor(Workout workout) {
    final planned = [...workout.plan]..sort((a, b) => a.position.compareTo(b.position));
    final byId = {for (final exercise in workout.exercises) exercise.id: exercise};
    final exercises = <WorkoutExercise>[];
    for (final item in planned) {
      final execution = workout.executions.where((entry) => entry.plannedExerciseId == item.id).firstOrNull;
      final exercise = byId[execution?.actualExerciseId ?? item.exerciseId];
      if (exercise == null) {
        return failure(
          const LoadWorkoutOverviewFailure.loadExercises(),
        );
      }
      exercises.add(WorkoutExercise(item, exercise));
    }
    return success(
      WorkoutOverviewContent(
        workout: workout,
        exercises: List.unmodifiable(exercises),
      ),
    );
  }
}
