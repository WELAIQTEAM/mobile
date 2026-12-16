import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/use_cases/recall_workout_set_use_case.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

abstract class ExerciseSetsViewState {
  WorkoutViewState get workout;
  int get exerciseIndex;
  Iterable<WorkoutSetExecution> get postedExtras;
  bool isLogging(WorkoutSetInputTarget target);
  WorkoutSetExecution? postedExecution(String exerciseId, String plannedSetId);
}

extension ExerciseSetRecall on ExerciseSetsViewState {
  bool acceptsRecall(WorkoutViewState session, PlannedWorkoutSetInputTarget? target) =>
      target != null &&
      !session.isBusy &&
      session.phase == WorkoutPhase.set &&
      !session.showsRecordedSet &&
      !isLogging(target) &&
      postedExecution(target.exerciseId, target.setId) == null;

  bool get canRecallSet {
    final row = workout.exercises.elementAtOrNull(exerciseIndex)?.planned;
    if (row == null) return false;
    return acceptsRecall(
      workout,
      RecallWorkoutSetUseCase.targetFor(
        workout: workout.workout,
        exerciseId: row.id,
        currentExercise: workout.exercises.elementAtOrNull(workout.exerciseIndex)?.planned,
        currentSetIndex: workout.setNumber - 1,
      ),
    );
  }
}

class ExerciseSetsPresentationViewState implements ExerciseSetsViewState {
  const ExerciseSetsPresentationViewState({
    required this.workout,
    required this.exerciseId,
    this.logResults = const {},
  });

  factory ExerciseSetsPresentationViewState.initial(String exerciseId, WorkoutViewState workout) =>
      ExerciseSetsPresentationViewState(workout: workout, exerciseId: exerciseId);

  @override
  final WorkoutViewState workout;
  final String exerciseId;
  @override
  Iterable<WorkoutSetExecution> get postedExtras => logResults.values
      .map((status) => status.result?.getSuccess())
      .whereType<WorkoutSetExecution>()
      .where((set) => set.plannedSetId == null);
  final Map<String, FutureResult<Either<LogWorkoutSetFailure, WorkoutSetExecution>>> logResults;

  @override
  bool isLogging(WorkoutSetInputTarget target) => logResults[target.statusKey]?.isPending ?? false;

  @override
  WorkoutSetExecution? postedExecution(String exerciseId, String plannedSetId) =>
      logResults[PlannedWorkoutSetInputTarget(exerciseId, plannedSetId).statusKey]?.result?.getSuccess();

  @override
  int get exerciseIndex => workout.exercises.indexWhere((item) => item.planned.id == exerciseId);

  ExerciseSetsPresentationViewState copyWith({
    WorkoutViewState? workout,
    Map<String, FutureResult<Either<LogWorkoutSetFailure, WorkoutSetExecution>>>? logResults,
  }) => ExerciseSetsPresentationViewState(
    workout: workout ?? this.workout,
    exerciseId: exerciseId,
    logResults: logResults ?? this.logResults,
  );
}
