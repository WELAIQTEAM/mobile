import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

class HomeLiveWorkout {
  HomeLiveWorkout(this.workout, {this.muscles = const []});

  final Workout workout;
  bool matches(String id) => workout.id == id || workout.templateId == id;
  final List<String> muscles;
  late final plan = [...workout.plan]..sort((a, b) => a.position.compareTo(b.position));
  late final _outcomes = {
    for (final execution in workout.executions)
      for (final set in execution.sets)
        if (set.plannedSetId != null) set.plannedSetId!: set.outcome,
  };
  late final _skipped = {
    for (final e in workout.executions)
      if (e.outcome == 'skipped') e.plannedExerciseId,
  };
  late final _extra = {
    for (final e in workout.executions)
      for (final s in e.sets)
        if (s.plannedSetId == null && s.outcome == WorkoutSetOutcome.performed) s.id,
  }.length;
  late final _sets = plan.expand((e) => e.sessionSets);
  late final done = _sets.where((s) => _outcomes[s.id] == WorkoutSetOutcome.performed).length + _extra;
  late final total = _sets.length + _extra;
  late final current = plan.indexWhere(
    (e) => !_skipped.contains(e.id) && e.sessionSets.any((s) => !_outcomes.containsKey(s.id)),
  );
  late final labels = [
    for (var i = 0; i < plan.length; i++)
      if (i == current)
        'Now'
      else if (_skipped.contains(plan[i].id))
        'Skipped'
      else if (plan[i].sessionSets.isNotEmpty && plan[i].sessionSets.every((s) => _outcomes.containsKey(s.id)))
        (plan[i].sessionSets.every((s) => _outcomes[s.id] == WorkoutSetOutcome.skipped) ? 'Skipped' : 'Done')
      else
        null,
  ];
}
