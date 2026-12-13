import 'package:uuid/uuid.dart';

import 'package:fitai/features/workouts/domain/model/workout_template.dart';

/// Immutable snapshot shared by all attempts to start this workout.
class WorkoutStartRequest {
  WorkoutStartRequest(
    this.key, {
    required this.templateId,
    Map<String, String> replacements = const {},
    Iterable<String> futureRows = const [],
    List<String>? exerciseOrder,
    Iterable<String> dissolved = const [],
    Iterable<String> detached = const [],
  }) : futureRows = Set.unmodifiable(futureRows),
       replacements = Map.unmodifiable(replacements),
       exerciseOrder = exerciseOrder == null ? null : List.unmodifiable(exerciseOrder),
       dissolved = List.unmodifiable(dissolved),
       detached = List.unmodifiable(detached);

  factory WorkoutStartRequest.fromTemplate(WorkoutTemplate template) {
    final groups = template.supersetEdits;
    return WorkoutStartRequest(
      const Uuid().v4(),
      templateId: template.id,
      replacements: template.replacements,
      futureRows: template.futureRows,
      exerciseOrder: template.exerciseOrder,
      dissolved: groups.dissolved,
      detached: groups.detached,
    );
  }

  final Set<String> futureRows;
  final String key;
  final String templateId;
  final Map<String, String> replacements;
  final List<String>? exerciseOrder;
  final List<String> dissolved;
  final List<String> detached;
}
