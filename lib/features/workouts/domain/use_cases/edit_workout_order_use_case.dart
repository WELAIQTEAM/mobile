import 'package:fitai/features/workouts/domain/model/workout_order_draft.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';

class EditWorkoutOrderUseCase {
  const EditWorkoutOrderUseCase();

  WorkoutOrderDraft moveGroup(WorkoutOrderDraft draft, int from, int to) {
    final groups = _move(draft.groups, from, to);
    return groups == null ? draft : draft.withGroups(groups);
  }

  WorkoutOrderDraft moveWithinSuperset(WorkoutOrderDraft draft, int groupIndex, int from, int to) {
    if (groupIndex < 0) return draft;
    final members = draft.groups.elementAtOrNull(groupIndex);
    if (members == null) return draft;
    final moved = _move(members, from, to);
    if (moved == null) return draft;
    return draft.withGroups([...draft.groups]..[groupIndex] = moved);
  }

  List<T>? _move<T>(List<T> items, int from, int to) {
    if (from == to || from < 0 || to < 0 || from >= items.length || to >= items.length) return null;
    final moved = [...items];
    moved.insert(to, moved.removeAt(from));
    return moved;
  }

  WorkoutOrderDraft split(WorkoutOrderDraft draft, int groupIndex, int rowIndex) {
    if (groupIndex < 0) return draft;
    final members = draft.groups.elementAtOrNull(groupIndex);
    if (members == null || members.length < 2 || rowIndex < 0 || rowIndex >= members.length) return draft;
    final remaining = [...members];
    final detached = remaining.removeAt(rowIndex);
    final number = draft.groups.take(groupIndex + 1).where((group) => group.length > 1).length;
    final groups = [...draft.groups];
    groups[groupIndex] = remaining;
    groups.insert(groupIndex + 1, [detached]);
    return draft.withGroups(
      groups,
      splits: [
        ...draft.splits,
        (
          number: number,
          position: rowIndex,
          detachedId: detached.planned.id,
          anchorId: remaining.first.planned.id,
          dissolved: remaining.length == 1,
        ),
      ],
    );
  }

  /// Undo only the split, keeping later moves of the group and its other members.
  WorkoutOrderDraft undoSplit(WorkoutOrderDraft draft) {
    final split = draft.splits.lastOrNull;
    if (split == null) return draft;
    final groups = [...draft.groups];
    final detachedIndex = groups.indexWhere((group) => group.singleOrNull?.planned.id == split.detachedId);
    if (detachedIndex < 0) return draft;
    final detached = groups.removeAt(detachedIndex).single;
    final anchor = groups.indexWhere((group) => group.any((item) => item.planned.id == split.anchorId));
    if (anchor < 0 || split.position < 0 || split.position > groups[anchor].length) return draft;
    groups[anchor] = [...groups[anchor]]..insert(split.position, detached);
    return draft.withGroups(groups, splits: draft.splits.sublist(0, draft.splits.length - 1));
  }

  WorkoutOrderDecision? prepareSave(
    WorkoutOrderDraft draft, {
    required String workoutId,
    required WorkoutTemplate? template,
  }) {
    if (!draft.hasChanges) return null;
    if (template != null) {
      final detached = <String>{
        for (final split in draft.splits) ...[
          split.detachedId,
          if (split.dissolved) split.anchorId,
        ],
      };
      return WorkoutTemplateOrder(template.withRows(draft.orderedIds, detachRows: detached));
    }
    if (workoutId.isEmpty) return null;
    if (draft.splits.isNotEmpty) return const WorkoutOrderNeedsUndo();
    return WorkoutSessionOrder(workoutId, draft.orderedIds);
  }
}

sealed class WorkoutOrderDecision {
  const WorkoutOrderDecision();
}

final class WorkoutTemplateOrder extends WorkoutOrderDecision {
  const WorkoutTemplateOrder(this.template);
  final WorkoutTemplate template;
}

final class WorkoutSessionOrder extends WorkoutOrderDecision {
  const WorkoutSessionOrder(this.workoutId, this.plannedExerciseIds);
  final String workoutId;
  final List<String> plannedExerciseIds;
}

final class WorkoutOrderNeedsUndo extends WorkoutOrderDecision {
  const WorkoutOrderNeedsUndo();
}
