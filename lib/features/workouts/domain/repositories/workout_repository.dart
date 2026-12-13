import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/completion_preview.dart';
import 'package:fitai/features/workouts/domain/model/failures/add_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/cancel_workout_exercise_selection_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/change_selected_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_skipped_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_workout_finish_time_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/finish_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_completion_preview_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/preview_replacement_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/remove_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/skip_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_rest_seconds_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_execution_notes_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';

abstract class WorkoutRepository {
  Future<Either<ListWorkoutsFailure, List<Workout>>> list({
    String? programId,
    List<String>? status,
    WorkoutListSort? sort,
    int limit = 50,
    int offset = 0,
  });

  Future<Either<GetWorkoutByIdFailure, Workout>> getById(String id);
  Future<Either<StartWorkoutFailure, Workout>> start(WorkoutStartRequest request);
  Future<Either<UpdateRestSecondsFailure, Workout>> updateRestSeconds({
    required String workoutId,
    required String plannedExerciseId,
    required int restSeconds,
  });

  Future<Either<LogWorkoutSetFailure, String>> recordSet({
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

  Future<Either<PreviewReplacementFailure, PlannedExercise>> previewReplacement({
    required String templateId,
    required String rowId,
    required String exerciseId,
  });

  Future<Either<ReplacePlannedExerciseFailure, Workout>> replacePlannedExercise({
    required String workoutId,
    required String plannedExerciseId,
    required String exerciseId,
    bool useInFutureWorkouts = false,
  });

  Future<Either<AddPlannedExerciseFailure, String>> addPlannedExercise({
    required String workoutId,
    required String exerciseId,
    String? notes,
  });
  Future<Either<RemovePlannedExerciseFailure, Unit>> removePlannedExercise({
    required String workoutId,
    required String plannedExerciseId,
  });
  Future<Either<ReorderWorkoutExercisesFailure, Workout>> reorderExercises({
    required String workoutId,
    required List<String> plannedExerciseIds,
  });
  Future<Either<UpdateWorkoutSetFailure, String>> updateSet({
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

  Future<Either<DeleteWorkoutSetFailure, Unit>> deleteSet({
    required String workoutId,
    required String setId,
  });

  Future<Either<FinishWorkoutFailure, Workout>> finish({
    required String workoutId,
    required List<String> skippedPlannedExerciseIds,
    required List<String> skippedPlannedSetIds,
  });
  Future<Either<DeleteWorkoutFailure, Unit>> delete({
    required String workoutId,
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

extension WorkoutListPages on WorkoutRepository {
  Future<Either<ListWorkoutsFailure, List<Workout>>> listPages({
    String? programId,
    List<String>? status,
  }) async {
    const pageSize = 50;
    final items = <Workout>[];
    for (var offset = 0; ; offset += pageSize) {
      final result = await list(
        programId: programId,
        status: status,
        limit: pageSize,
        offset: offset,
      );
      if (result.isLeft()) return result;
      final page = result.getOrElse(() => const []);
      items.addAll(page);
      if (page.length < pageSize) return right(items);
    }
  }
}
