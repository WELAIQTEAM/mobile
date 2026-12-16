import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_finish_decision.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/use_cases/prepare_workout_finish_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const prepare = PrepareWorkoutFinishUseCase(ResolveWorkoutProgressUseCase());
  const exercise = Exercise(id: 'press', name: 'Press', measurementType: 'reps', categoryId: 1, muscles: []);
  const row = PlannedExercise(
    id: 'row',
    exerciseId: 'press',
    position: 0,
    sets: [
      PlannedSet(id: 'warmup', position: 0, kind: 'warmup'),
      PlannedSet(id: 'first', position: 1, kind: 'working'),
      PlannedSet(id: 'second', position: 2, kind: 'working'),
    ],
  );

  WorkoutSetExecution recorded(String? id, {WorkoutSetOutcome outcome = WorkoutSetOutcome.performed}) =>
      WorkoutSetExecution(id: 'log-$id', plannedSetId: id, outcome: outcome, kind: 'working');

  WorkoutFinishDecision decide(
    List<WorkoutSetExecution> sets, {
    String outcome = 'performed',
    WorkoutFinishMode mode = WorkoutFinishMode.allowIncomplete,
  }) {
    final workout = Workout(
      templateId: 'template',
      id: 'workout',
      title: 'Workout',
      status: 'in_progress',
      plan: const [row],
      executions: [
        WorkoutExerciseExecution(
          id: 'execution',
          plannedExerciseId: row.id,
          actualExerciseId: outcome == 'skipped' ? null : exercise.id,
          outcome: outcome,
          sets: sets,
        ),
      ],
    );
    return prepare.execute(
      content: WorkoutOverviewContent(workout: workout, exercises: const [WorkoutExercise(row, exercise)]),
      mode: mode,
    );
  }

  test('Early finish counts each missing set but submits a single untouched row', () {
    final decision = decide([], outcome: 'pending') as WorkoutNeedsConfirmation;
    expect(decision.unloggedSetCount, 3);
    expect(decision.plan.skippedPlannedExerciseIds, ['row']);
    expect(decision.plan.skippedPlannedSetIds, isEmpty);
  });

  test('An extra set counts as performed without covering any planned set', () {
    final decision = decide([recorded(null)]) as WorkoutNeedsConfirmation;
    expect(decision.unloggedSetCount, 3);
    expect(decision.plan.skippedPlannedExerciseIds, isEmpty);
    expect(decision.plan.skippedPlannedSetIds, ['warmup', 'first', 'second']);
  });

  test('An exercise already skipped as a whole needs no new confirmation', () {
    final ready = decide([], outcome: 'skipped') as WorkoutReadyToFinish;
    expect(ready.skippedPlannedExerciseIds, isEmpty);
    expect(ready.skippedPlannedSetIds, isEmpty);
  });

  test('Only early finish prompts for an unmarked warm-up in a mixed exercise', () {
    final sets = [recorded('first'), recorded('second', outcome: WorkoutSetOutcome.skipped)];
    final early = decide(sets) as WorkoutNeedsConfirmation;
    expect(early.unloggedSetCount, 1);
    expect(early.plan.skippedPlannedSetIds, ['warmup']);
    final complete = decide(sets, mode: WorkoutFinishMode.requireComplete) as WorkoutReadyToFinish;
    expect(complete.skippedPlannedSetIds, ['warmup']);
  });

  test('Normal finish returns to the first unmarked working set', () {
    final decision = decide([recorded('first')], mode: WorkoutFinishMode.requireComplete) as WorkoutHasRemainingSets;
    expect(decision.resume.exerciseIndex, 0);
    expect(decision.resume.setIndex, 1);
  });
}
