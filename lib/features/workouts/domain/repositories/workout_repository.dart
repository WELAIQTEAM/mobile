import 'package:fitai/features/workouts/domain/model/failures/get_workout_completion_preview_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/change_selected_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/cancel_workout_exercise_selection_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_skipped_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/skip_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_execution_notes_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_workout_finish_time_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_workout_plan_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_rest_seconds_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/remove_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_metadata_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/completion_preview.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';

abstract class WorkoutRepository {
  Future<Either<WorkoutFailure, List<WorkoutSummary>>> list({
    List<String>? status,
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
    List<PlannedExerciseInput>? exercises,
  });
  Future<Either<WorkoutFailure, Workout>> start(String id);
  Future<Either<UpdateRestSecondsFailure, Workout>> updateRestSeconds({
    required String workoutId,
    required String plannedExerciseId,
    required int restSeconds,
  });

  Future<Either<WorkoutFailure, String>> selectExercise({
    required String workoutId,
    String? plannedExerciseId,
    required String actualExerciseId,
  });

  Future<Either<WorkoutFailure, String>> recordSet({
    required String workoutId,
    required String plannedExerciseId,
    String? actualExerciseId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
    int? startedAtMs,
    int? finishedAtMs,
  });

  Future<Either<ReplacePlannedExerciseFailure, Workout>> replacePlannedExercise({
    required String workoutId,
    required String plannedExerciseId,
    required String exerciseId,
  });

  Future<Either<WorkoutFailure, String>> addPlannedExercise({required String workoutId, required String exerciseId, String? notes});
  Future<Either<RemovePlannedExerciseFailure, Unit>> removePlannedExercise({
    required String workoutId,
    required String plannedExerciseId,
  });
  Future<Either<ReorderWorkoutExercisesFailure, Workout>> reorderExercises({required String workoutId, required List<String> plannedExerciseIds});
  Future<Either<WorkoutFailure, Workout>> createSuperset({required String workoutId, required List<String> plannedExerciseIds});
  Future<Either<WorkoutFailure, Workout>> updateSuperset({required String workoutId, required String supersetId, required List<String> plannedExerciseIds});
  Future<Either<WorkoutFailure, Workout>> deleteSuperset({required String workoutId, required String supersetId});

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
    int? startedAtMs,
    int? finishedAtMs,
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
  Future<Either<UpdateWorkoutMetadataFailure, Workout>> updateMetadata({
    required String workoutId,
    required String title,
    required DateTime scheduledDate,
    String? notes,
  });
  Future<Either<DeleteWorkoutFailure, Unit>> delete({
    required String workoutId,
  });
  Future<Either<ReplaceWorkoutPlanFailure, Workout>> replacePlan({
    required String workoutId,
    required List<PlannedExerciseInput> exercises,
  });
  Future<Either<CorrectWorkoutFinishTimeFailure, Workout>> correctFinishTime({
    required String workoutId,
    required DateTime finishedAt,
  });
  Future<Either<UpdateWorkoutExecutionNotesFailure, String>> updateExecutionNotes({
    required String workoutId,
    required String executionId,
    required String? notes,
  });
  Future<Either<SkipWorkoutExerciseFailure, String>> skipExercise({
    required String workoutId,
    required String plannedExerciseId,
  });
  Future<Either<CorrectSkippedWorkoutExerciseFailure, Workout>> correctSkippedExercise({
    required String workoutId,
    required String executionId,
    required String actualExerciseId,
    required List<SetExecutionInput> sets,
    String? notes,
  });
  Future<Either<CancelWorkoutExerciseSelectionFailure, Unit>> cancelExerciseSelection({
    required String workoutId,
    required String executionId,
  });
  Future<Either<ChangeSelectedWorkoutExerciseFailure, String>> changeSelectedExercise({
    required String workoutId,
    required String executionId,
    required String actualExerciseId,
    String? notes,
  });
  Future<Either<GetWorkoutCompletionPreviewFailure, CompletionPreview>> completionPreview({
    required String workoutId,
  });
}
