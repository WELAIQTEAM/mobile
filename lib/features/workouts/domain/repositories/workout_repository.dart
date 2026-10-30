import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';

abstract class WorkoutRepository {
  Future<Either<WorkoutFailure, List<WorkoutSummary>>> list({
    String? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    int limit = 50,
    int offset = 0,
  });

  Future<Either<WorkoutFailure, Workout>> getById(String id);
  Future<Either<WorkoutFailure, Workout>> create({
    required String title,
    DateTime? scheduledDate,
    bool startNow = false,
  });
  Future<Either<WorkoutFailure, Workout>> start(String id);

  Future<Either<WorkoutFailure, String>> selectExercise({
    required String workoutId,
    String? plannedExerciseId,
    required String actualExerciseId,
  });

  Future<Either<WorkoutFailure, String>> recordSet({
    required String workoutId,
    required String executionId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
  });

  Future<Either<WorkoutFailure, String>> updateSet({
    required String workoutId,
    required String setId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
  });

  Future<Either<WorkoutFailure, Unit>> deleteSet({
    required String workoutId,
    required String setId,
  });

  Future<Either<WorkoutFailure, Workout>> finish({
    required String workoutId,
    required List<String> skippedPlannedExerciseIds,
    required List<String> skippedPlannedSetIds,
  });
  Future<Either<dynamic, Workout>> updateMetadata({
    required String workoutId,
    required String title,
    required DateTime scheduledDate,
    String? notes,
  });
  Future<Either<dynamic, Unit>> delete({required String workoutId});
  Future<Either<dynamic, Workout>> replacePlan({
    required String workoutId,
    required List<PlannedExerciseInput> exercises,
  });
  Future<Either<dynamic, Workout>> correctFinishTime({
    required String workoutId,
    required int finishedAtMs,
  });
  Future<Either<dynamic, String>> updateExecutionNotes({
    required String workoutId,
    required String executionId,
    required String? notes,
  });
  Future<Either<dynamic, String>> skipExercise({
    required String workoutId,
    required String plannedExerciseId,
  });
  Future<Either<dynamic, Workout>> correctSkippedExercise({
    required String workoutId,
    required String executionId,
    required String actualExerciseId,
    required List<SetExecutionInput> sets,
    String? notes,
  });
  Future<Either<dynamic, Unit>> cancelExerciseSelection({
    required String workoutId,
    required String executionId,
  });
  Future<Either<dynamic, String>> changeSelectedExercise({
    required String workoutId,
    required String executionId,
    required String actualExerciseId,
    String? notes,
  });
  Future<Either<dynamic, CompletionPreview>> completionPreview({
    required String workoutId,
  });
}
