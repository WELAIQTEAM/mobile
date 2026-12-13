import 'package:fitai/core/data/jsonable.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';

class WorkoutStartBody implements Jsonable {
  const WorkoutStartBody(this.request);
  final WorkoutStartRequest request;

  static WorkoutStartRequest restore(String key, Map<String, dynamic> body) => WorkoutStartRequest(
    key,
    templateId: body['template_id'] as String,
    replacements: {
      for (final row in body['replacements'] as List? ?? const [])
        (row['template_exercise_id'] as String): row['exercise_id'] as String,
    },
    futureRows: {
      for (final row in body['replacements'] as List? ?? const [])
        if (row['use_in_future_workouts'] == true) row['template_exercise_id'] as String,
    },
    exerciseOrder: (body['exercise_order'] as List?)?.cast<String>(),
    dissolved: (body['dissolve_superset_ids'] as List?)?.cast<String>() ?? const [],
    detached: (body['detach_template_exercise_ids'] as List?)?.cast<String>() ?? const [],
  );

  @override
  Map<String, dynamic> toJson() => {
    'template_id': request.templateId,
    if (request.replacements.isNotEmpty)
      'replacements': [
        for (final row in request.replacements.entries)
          {
            'template_exercise_id': row.key,
            'exercise_id': row.value,
            if (request.futureRows.contains(row.key)) 'use_in_future_workouts': true,
          },
      ],
    'exercise_order': ?request.exerciseOrder,
    if (request.dissolved.isNotEmpty) 'dissolve_superset_ids': request.dissolved,
    if (request.detached.isNotEmpty) 'detach_template_exercise_ids': request.detached,
  };
}
