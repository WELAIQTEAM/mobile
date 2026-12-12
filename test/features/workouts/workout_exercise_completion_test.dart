import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  WorkoutSetExecution log(String id, [WorkoutSetOutcome outcome = WorkoutSetOutcome.performed]) =>
      WorkoutSetExecution(id: 'log-$id', plannedSetId: id, outcome: outcome, kind: null);

  Workout workout(String status) => Workout(
    templateId: 't',
    id: 'test',
    title: 'Workout',
    status: status,
    plan: const [
      PlannedExercise(
        id: 'a',
        exerciseId: 'a',
        position: 1,
        sets: [
          PlannedSet(id: 'prep', position: 1, kind: 'warmup'),
          PlannedSet(id: 'one', position: 2, kind: 'working'),
          PlannedSet(id: 'two', position: 3, kind: 'working'),
        ],
      ),
      PlannedExercise(
        id: 'b',
        exerciseId: 'b',
        position: 2,
        sets: [
          PlannedSet(id: 'stretch', position: 1, kind: 'cooldown'),
        ],
      ),
    ],
    executions: [
      WorkoutExerciseExecution(
        id: 'A',
        plannedExerciseId: 'a',
        actualExerciseId: 'a',
        outcome: 'performed',
        sets: [log('one'), log('one'), log('two', WorkoutSetOutcome.skipped), log('extra')],
      ),
      WorkoutExerciseExecution(
        id: 'B',
        plannedExerciseId: 'b',
        actualExerciseId: 'b',
        outcome: 'performed',
        sets: [log('stretch'), log('two')],
      ),
    ],
  );

  for (final status in ['in_progress', 'finished']) {
    test('exercise completion for $status counts each performed planned set once', () {
      expect(workout(status).exerciseCompletion, {'a': .5, 'b': 1.0});
    });
  }
  test('exercise completion is empty before starting', () {
    expect(workout('template').exerciseCompletion, isEmpty);
  });
}
