import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

typedef WorkoutExerciseGroup = ({int start, List<WorkoutExercise> exercises, String section, int? number});

List<WorkoutExerciseGroup> groupWorkoutExercises(List<WorkoutExercise> exercises) {
  final groups = <WorkoutExerciseGroup>[];
  var next = 0;
  var number = 0;
  while (next < exercises.length) {
    final start = next++;
    final id = exercises[start].planned.supersetId;
    final inSuperset = id != null && id.isNotEmpty;
    while (inSuperset && next < exercises.length && exercises[next].planned.supersetId == id) {
      next++;
    }
    final items = exercises.sublist(start, next);
    final sets = items.expand((item) => item.planned.sets);
    final section = sets.isNotEmpty && sets.every((set) => set.kind == 'warmup')
        ? 'Warm-up'
        : sets.isNotEmpty && sets.every((set) => set.kind == 'cooldown')
        ? 'Cool down'
        : 'Main';
    groups.add((start: start, exercises: items, section: section, number: inSuperset ? ++number : null));
  }
  return groups;
}

String supersetLetter(int number) {
  var label = '';
  while (number > 0) {
    number--;
    label = String.fromCharCode(65 + number % 26) + label;
    number ~/= 26;
  }
  return label;
}
