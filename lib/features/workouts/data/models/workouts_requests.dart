import 'package:fitai/core/data/jsonable.dart';

class UpdateWorkoutRequest implements Jsonable {
  const UpdateWorkoutRequest({required this.title, required this.scheduledDate, this.notes});
  final String title;
  final String scheduledDate;
  final String? notes;

  @override
  Map<String, dynamic> toJson() => {
    'title': title,
    'scheduled_date': scheduledDate,
    if (notes != null) 'notes': notes,
  };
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

class PlannedExerciseRequest implements Jsonable {
  const PlannedExerciseRequest({required this.exerciseId, this.notes, this.sets, this.restSeconds});
  final String exerciseId;
  final int? restSeconds;
  final String? notes;
  final List<PlannedSetRequest>? sets;

  @override
  Map<String, dynamic> toJson() => {
    'exercise_id': exerciseId,
    if (restSeconds != null) 'rest_seconds': restSeconds,
    if (notes != null) 'notes': notes,
    if (sets != null) 'sets': sets?.map((item) => item.toJson()).toList(growable: false),
  };
}

class PlannedSetRequest implements Jsonable {
  const PlannedSetRequest({
    this.setKind,
    this.minReps,
    this.maxReps,
    this.targetWeightKg,
    this.targetDurationSec,
    this.targetDistanceM,
  });
  final String? setKind;
  final int? minReps;
  final int? maxReps;
  final num? targetWeightKg;
  final int? targetDurationSec;
  final num? targetDistanceM;

  @override
  Map<String, dynamic> toJson() => {
    if (setKind != null) 'set_kind': setKind,
    if (minReps != null) 'min_reps': minReps,
    if (maxReps != null) 'max_reps': maxReps,
    if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
    if (targetDurationSec != null) 'target_duration_sec': targetDurationSec,
    if (targetDistanceM != null) 'target_distance_m': targetDistanceM,
  };
}

class ReplaceWorkoutPlanRequest implements Jsonable {
  const ReplaceWorkoutPlanRequest({required this.exercises});
  final List<PlannedExerciseRequest> exercises;

  @override
  Map<String, dynamic> toJson() => {
    'exercises': exercises.map((item) => item.toJson()).toList(growable: false),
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

class CreateWorkoutRequest implements Jsonable {
  const CreateWorkoutRequest({required this.title, this.scheduledDate, this.startNow, this.exercises});
  final String title;
  final String? scheduledDate;
  final bool? startNow;
  final List<PlannedExerciseRequest>? exercises;

  @override
  Map<String, dynamic> toJson() => {
    'title': title,
    if (scheduledDate != null) 'scheduled_date': scheduledDate,
    if (startNow != null) 'start_now': startNow,
    if (exercises != null) 'exercises': exercises!.map((item) => item.toJson()).toList(growable: false),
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

class SelectWorkoutExerciseRequest implements Jsonable {
  const SelectWorkoutExerciseRequest({required this.actualExerciseId, this.plannedExerciseId, this.notes});
  final String actualExerciseId;
  final String? plannedExerciseId;
  final String? notes;

  @override
  Map<String, dynamic> toJson() => {
    'actual_exercise_id': actualExerciseId,
    if (plannedExerciseId != null) 'planned_exercise_id': plannedExerciseId,
    if (notes != null) 'notes': notes,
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
  const ListWorkoutsQuery({this.status, this.scheduledFrom, this.scheduledTo, this.limit = 50, this.offset = 0});
  final List<String>? status;
  final DateTime? scheduledFrom;
  final DateTime? scheduledTo;
  final int limit;
  final int offset;
  @override
  Map<String, dynamic> toJson() => {
    'status': ?status,
    if (scheduledFrom != null) 'scheduled_from': scheduledFrom!.toIso8601String().split('T').first,
    if (scheduledTo != null) 'scheduled_to': scheduledTo!.toIso8601String().split('T').first,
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

class SupersetRequest implements Jsonable {
  const SupersetRequest(this.plannedExerciseIds);
  final List<String> plannedExerciseIds;
  @override
  Map<String, dynamic> toJson() => {'planned_exercise_ids': plannedExerciseIds};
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
  const ReplacePlannedExerciseRequest(this.exerciseId);
  final String exerciseId;

  @override
  Map<String, dynamic> toJson() => {'exercise_id': exerciseId};
}
