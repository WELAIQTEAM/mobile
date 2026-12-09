import 'exercise.dart';
import 'planned_exercise.dart';
import 'package:flutter/foundation.dart';
import 'workout.dart';

/// Read-only presentation of a template. The exercise row IDs belong to the
/// template. Planned set IDs are assigned only when a session starts.
class WorkoutTemplate extends Workout {
  WorkoutTemplate({
    required String programId,
    required String templateId,
    required super.title,
    required super.plan,
    super.exercises,
    super.scheduledDate,
    this._originalPlan,
  }) : super(programId: programId, templateId: templateId, id: templateId, status: 'template');

  // Snapshot shared by successive edits in this preview only.
  List<PlannedExercise> get originalPlan => _originalPlan ?? plan;
  final List<PlannedExercise>? _originalPlan;

  WorkoutTemplate withRows(List<String> ids, {String? replaceRow, Exercise? replacement}) {
    final rows = {for (final row in plan) row.id: row};
    final catalog = {for (final exercise in exercises) exercise.id: exercise};
    if (replacement != null) catalog[replacement.id] = replacement;
    return WorkoutTemplate(
      templateId: id,
      programId: programId!,
      title: title,
      scheduledDate: scheduledDate,
      originalPlan: originalPlan,
      exercises: catalog.values.toList(),
      plan: [
        for (final (position, rowId) in ids.indexed)
          rows[rowId]!.forPreview(position, rowId == replaceRow ? replacement?.id : null),
      ],
    );
  }

  Map<String, String> get replacements {
    final original = {for (final row in originalPlan) row.id: row.exerciseId};
    return {
      for (final row in plan)
        if (row.exerciseId != original[row.id]) row.id: row.exerciseId,
    };
  }

  List<String>? get exerciseOrder {
    final ids = plan.map((row) => row.id).toList();
    return listEquals(ids, originalPlan.map((row) => row.id).toList()) ? null : ids;
  }

  WorkoutTemplate forDisplay({DateTime? day, List<Exercise>? catalog}) => WorkoutTemplate(
    programId: programId!,
    templateId: id,
    title: title,
    plan: plan,
    exercises: catalog ?? exercises,
    scheduledDate: day,
  );
}

typedef TemplatePreview = ({DateTime date, String? recommendedId, List<WorkoutTemplate> templates});
