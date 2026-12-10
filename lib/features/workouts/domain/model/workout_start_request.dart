import 'package:fitai/core/data/jsonable.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:uuid/uuid.dart';

/// Body and key are frozen together before the first delivery.
class WorkoutStartRequest implements Jsonable {
  WorkoutStartRequest(this.key, this._body);

  factory WorkoutStartRequest.fromTemplate(WorkoutTemplate template) {
    final replacements = template.replacements;
    final groups = template.supersetEdits;
    return WorkoutStartRequest(const Uuid().v4(), {
      'template_id': template.id,
      if (replacements.isNotEmpty)
        'replacements': [
          for (final row in replacements.entries) {'template_exercise_id': row.key, 'exercise_id': row.value},
        ],
      'exercise_order': ?template.exerciseOrder,
      if (groups.dissolved.isNotEmpty) 'dissolve_superset_ids': groups.dissolved.toList(),
      if (groups.detached.isNotEmpty) 'detach_template_exercise_ids': groups.detached,
    });
  }

  final String key;
  final Map<String, dynamic> _body;
  @override
  Map<String, dynamic> toJson() => _body;
}
