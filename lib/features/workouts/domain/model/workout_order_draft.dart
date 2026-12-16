import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

/// Planned row IDs distinguish multiple occurrences of the same catalog exercise.
typedef SupersetSplit = ({
  int number,
  int position,
  String detachedId,
  String anchorId,
  bool dissolved,
});

class WorkoutOrderDraft {
  WorkoutOrderDraft({
    required List<List<WorkoutExercise>> groups,
    required List<String> originalIds,
    List<SupersetSplit> splits = const [],
  }) : groups = List.unmodifiable(groups.map(List<WorkoutExercise>.unmodifiable)),
       originalIds = List.unmodifiable(originalIds),
       splits = List.unmodifiable(splits);

  factory WorkoutOrderDraft.fromExercises(List<WorkoutExercise> exercises) {
    final groups = <List<WorkoutExercise>>[];
    var start = 0;
    while (start < exercises.length) {
      final end = workoutGroupEnd(exercises, start);
      groups.add(exercises.sublist(start, end));
      start = end;
    }
    return WorkoutOrderDraft(groups: groups, originalIds: [for (final item in exercises) item.planned.id]);
  }

  final List<List<WorkoutExercise>> groups;
  final List<String> originalIds;
  final List<SupersetSplit> splits;

  late final List<String> orderedIds = List.unmodifiable([
    for (final group in groups)
      for (final item in group) item.planned.id,
  ]);

  late final bool hasChanges = _hasChanges();

  bool _hasChanges() {
    if (orderedIds.length != originalIds.length) return false;
    if (splits.isNotEmpty) return true;
    for (var i = 0; i < originalIds.length; i++) {
      if (orderedIds[i] != originalIds[i]) return true;
    }
    return false;
  }

  WorkoutOrderDraft withGroups(List<List<WorkoutExercise>> groups, {List<SupersetSplit>? splits}) =>
      WorkoutOrderDraft(groups: groups, originalIds: originalIds, splits: splits ?? this.splits);
}
