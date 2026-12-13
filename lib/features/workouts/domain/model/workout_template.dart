import 'exercise.dart';
import 'planned_exercise.dart';
import 'package:flutter/foundation.dart';
import 'workout.dart';

/// Read-only presentation of a template. The exercise row IDs belong to the
/// template. Planned set IDs are assigned only when a session starts.
class WorkoutTemplate extends Workout {
  WorkoutTemplate({
    required String programId,
    required super.templateId,
    required super.title,
    required super.plan,
    super.exercises,
    super.scheduledDate,
    this._originalPlan,
    this.futureRows = const {},
  }) : super(programId: programId, id: templateId, status: 'template');

  // Snapshot shared by successive edits in this preview only.
  List<PlannedExercise> get originalPlan => _originalPlan ?? plan;
  final List<PlannedExercise>? _originalPlan;
  final Set<String> futureRows;

  WorkoutTemplate withRows(
    List<String> ids, {
    String? replaceRow,
    Exercise? replacement,
    PlannedExercise? preview,
    bool useInFutureWorkouts = false,
    Set<String> detachRows = const {},
  }) {
    final rows = {for (final row in plan) row.id: row};
    final catalog = {for (final exercise in exercises) exercise.id: exercise};
    if (replacement != null) catalog[replacement.id] = replacement;
    final future = {...futureRows}..retainAll(ids);
    if (replaceRow != null) {
      future.remove(replaceRow);
      final original = originalPlan.firstWhere((row) => row.id == replaceRow);
      if (replacement?.id == original.exerciseId) {
        preview = original;
      } else if (useInFutureWorkouts) {
        future.add(replaceRow);
      }
      if (preview != null) rows[replaceRow] = preview;
    }
    final detached = {
      for (final row in plan)
        if (row.supersetId == null) row.id,
    };
    return WorkoutTemplate(
      futureRows: Set.unmodifiable(future),
      templateId: id,
      programId: programId!,
      title: title,
      scheduledDate: scheduledDate,
      originalPlan: originalPlan,
      exercises: catalog.values.toList(),
      plan: [
        for (final (position, rowId) in ids.indexed)
          rows[rowId]!.forPreview(
            position,
            rowId == replaceRow ? replacement?.id : null,
            detach: detachRows.contains(rowId) || detached.contains(rowId),
          ),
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

  ({Set<String> dissolved, List<String> detached}) get supersetEdits {
    final survivingGroups = {
      for (final row in plan)
        if (row.supersetId != null) row.supersetId!,
    };
    final standaloneRows = {
      for (final row in plan)
        if (row.supersetId == null) row.id,
    };
    final dissolved = <String>{};
    final detached = <String>[];
    for (final row in originalPlan) {
      final group = row.supersetId;
      if (group == null || group.isEmpty || !standaloneRows.contains(row.id)) continue;
      if (survivingGroups.contains(group)) {
        detached.add(row.id);
      } else {
        dissolved.add(group);
      }
    }
    return (dissolved: dissolved, detached: detached);
  }

  bool get hasLocalEdits {
    if (replacements.isNotEmpty || exerciseOrder != null) return true;
    final edits = supersetEdits;
    return edits.dissolved.isNotEmpty || edits.detached.isNotEmpty;
  }

  WorkoutTemplate forDisplay({DateTime? day, List<Exercise>? catalog}) => WorkoutTemplate(
    programId: programId!,
    templateId: id,
    title: title,
    plan: plan,
    originalPlan: originalPlan,
    exercises: catalog ?? exercises,
    scheduledDate: day,
    futureRows: futureRows,
  );
}

typedef TemplatePreview = ({DateTime date, String? recommendedId, List<WorkoutTemplate> templates});
