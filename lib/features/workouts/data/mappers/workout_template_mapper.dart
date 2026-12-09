import 'package:fitai/core/data/json_values.dart';
import '../../domain/model/workout_template.dart';
import '../../domain/model/planned_exercise.dart';
import '../../domain/model/planned_set.dart';

WorkoutTemplate workoutTemplateFromJson(Object? data) {
  final json = jsonObject(data);
  return WorkoutTemplate(
    programId: requiredString(json, 'program_id'),
    templateId: requiredString(json, 'id'),
    title: requiredString(json, 'title'),
    plan: List.unmodifiable(
      jsonArray(json['exercises']).indexed.map((entry) {
        final row = jsonObject(entry.$2);
        return PlannedExercise(
          id: requiredString(row, 'template_exercise_id'),
          position: entry.$1,
          exerciseId: requiredString(row, 'exercise_id'),
          notes: row['notes'] as String?,
          restSeconds: row['rest_seconds'] as int? ?? 0,
          supersetId: row['superset_id'] as String?,
          sets: List.unmodifiable(
            jsonArray(row['sets']).indexed.map((item) {
              final set = jsonObject(item.$2);
              final reps = set['reps'] as int?;
              return PlannedSet(
                id: '',
                position: item.$1,
                kind: requiredString(set, 'set_kind'),
                minReps: reps,
                maxReps: reps,
                targetWeightKg: optionalNumber(set, 'weight_kg'),
                targetDurationSec: set['duration_sec'] as int?,
                targetDistanceM: optionalNumber(set, 'distance_m'),
              );
            }),
          ),
        );
      }),
    ),
  );
}

Map<String, dynamic> templateExerciseToJson(PlannedExercise row) => {
  if (row.id.isNotEmpty) 'template_exercise_id': row.id,
  'exercise_id': row.exerciseId,
  'rest_seconds': row.restSeconds,
  if (row.notes != null) 'notes': row.notes,
  if (row.supersetId != null) 'superset_id': row.supersetId,
  'sets': [
    for (final set in row.sets)
      {
        'set_kind': set.kind,
        if (set.minReps != null) 'reps': set.minReps,
        if (set.targetWeightKg != null) 'weight_kg': set.targetWeightKg,
        if (set.targetDurationSec != null) 'duration_sec': set.targetDurationSec,
        if (set.targetDistanceM != null) 'distance_m': set.targetDistanceM,
      },
  ],
};
