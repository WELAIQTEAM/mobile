import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/core/data/jsonable.dart';

class PlannedExerciseRequest implements Jsonable {
  const PlannedExerciseRequest({required this.exerciseId, this.notes});
  final String exerciseId;
  final String? notes;

  @override
  Map<String, dynamic> toJson() => {'exercise_id': exerciseId, if (notes != null) 'notes': notes};
}

class SetExecutionRequest implements Jsonable {
  const SetExecutionRequest({
    required this.outcome,
    this.plannedSetId,
    this.setKind,
    this.reps,
    this.weightKg,
    this.durationSec,
    this.distanceM,
    this.startedAtMs,
    this.finishedAtMs,
  });
  final String outcome;
  final String? plannedSetId;
  final String? setKind;
  final int? reps;
  final num? weightKg;
  final int? durationSec;
  final num? distanceM;
  final int? startedAtMs;
  final int? finishedAtMs;

  @override
  Map<String, dynamic> toJson() => {
    'outcome': outcome,
    if (plannedSetId != null) 'planned_set_id': plannedSetId,
    if (setKind != null) 'set_kind': setKind,
    if (reps != null) 'reps': reps,
    if (weightKg != null) 'weight_kg': weightKg,
    if (durationSec != null) 'duration_sec': durationSec,
    if (distanceM != null) 'distance_m': distanceM,
    if (startedAtMs != null) 'started_at_ms': startedAtMs,
    if (finishedAtMs != null) 'finished_at_ms': finishedAtMs,
  };
}

class CorrectWorkoutFinishTimeRequest implements Jsonable {
  const CorrectWorkoutFinishTimeRequest({required this.finishedAtMs});
  final int finishedAtMs;

  @override
  Map<String, dynamic> toJson() => {
    'finished_at_ms': finishedAtMs,
  };
}

class UpdateExecutionNotesRequest implements Jsonable {
  const UpdateExecutionNotesRequest({this.notes});
  final String? notes;

  @override
  Map<String, dynamic> toJson() => {
    'notes': notes,
  };
}

class FinishWorkoutRequest implements Jsonable {
  const FinishWorkoutRequest({this.confirmSkips, this.skipPlannedExerciseIds, this.skipPlannedSetIds});
  final bool? confirmSkips;
  final List<String>? skipPlannedExerciseIds;
  final List<String>? skipPlannedSetIds;

  @override
  Map<String, dynamic> toJson() => {
    if (confirmSkips != null) 'confirm_skips': confirmSkips,
    if (skipPlannedExerciseIds != null) 'skip_planned_exercise_ids': skipPlannedExerciseIds,
    if (skipPlannedSetIds != null) 'skip_planned_set_ids': skipPlannedSetIds,
  };
}

class CorrectSkippedExerciseRequest implements Jsonable {
  const CorrectSkippedExerciseRequest({required this.actualExerciseId, required this.sets, this.notes});
  final String actualExerciseId;
  final List<SetExecutionRequest> sets;
  final String? notes;

  @override
  Map<String, dynamic> toJson() => {
    'actual_exercise_id': actualExerciseId,
    'sets': sets.map((item) => item.toJson()).toList(growable: false),
    if (notes != null) 'notes': notes,
  };
}

class ChangeSelectedExerciseRequest implements Jsonable {
  const ChangeSelectedExerciseRequest({required this.actualExerciseId, this.notes});
  final String actualExerciseId;
  final String? notes;

  @override
  Map<String, dynamic> toJson() => {
    'actual_exercise_id': actualExerciseId,
    if (notes != null) 'notes': notes,
  };
}

class ListWorkoutsQuery implements Jsonable {
  const ListWorkoutsQuery({
    this.programId,
    this.status,
    this.sort,
    this.limit = 50,
    this.offset = 0,
  }) : assert(limit >= 1 && limit <= 100),
       assert(offset >= 0);
  final String? programId;
  final List<String>? status;
  final WorkoutListSort? sort;
  final int limit;
  final int offset;
  @override
  Map<String, dynamic> toJson() => {
    'program_id': ?programId,
    'status': ?status,
    'sort': ?sort?.value,
    'limit': limit,
    'offset': offset,
  };
}

class RecordPlannedSetRequest implements Jsonable {
  const RecordPlannedSetRequest({required this.set, this.actualExerciseId});
  final SetExecutionRequest set;
  final String? actualExerciseId;
  @override
  Map<String, dynamic> toJson() => {
    'set': set.toJson(),
    if (actualExerciseId != null) 'actual_exercise_id': actualExerciseId,
  };
}

class ReorderWorkoutExercisesRequest implements Jsonable {
  const ReorderWorkoutExercisesRequest(this.plannedExerciseIds);
  final List<String> plannedExerciseIds;
  @override
  Map<String, dynamic> toJson() => {'planned_exercise_ids': plannedExerciseIds};
}

class UpdateRestSecondsRequest implements Jsonable {
  const UpdateRestSecondsRequest(this.restSeconds);
  final int restSeconds;

  @override
  Map<String, dynamic> toJson() => {'rest_seconds': restSeconds};
}

class ReplacePlannedExerciseRequest implements Jsonable {
  const ReplacePlannedExerciseRequest(this.exerciseId, this.useInFutureWorkouts);
  final bool useInFutureWorkouts;
  final String exerciseId;

  @override
  Map<String, dynamic> toJson() => {'exercise_id': exerciseId, 'use_in_future_workouts': useInFutureWorkouts};
}

class PreviewReplacementRequest implements Jsonable {
  const PreviewReplacementRequest(this.templateId, this.rowId, this.exerciseId);
  final String templateId, rowId, exerciseId;
  @override
  Map<String, dynamic> toJson() => {
    'template_id': templateId,
    'template_exercise_id': rowId,
    'exercise_id': exerciseId,
  };
}
