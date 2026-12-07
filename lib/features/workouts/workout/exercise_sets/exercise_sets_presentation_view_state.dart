import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

abstract class ExerciseSetsViewState {
  WorkoutViewState get workout;
  int get exerciseIndex;
  Iterable<WorkoutSetExecution> get postedExtras;
  bool isLogging(WorkoutSetInputTarget target);
  String? postedExecutionId(String exerciseId, String plannedSetId);
}

class ExerciseSetsPresentationViewState implements ExerciseSetsViewState {
  const ExerciseSetsPresentationViewState({
    required this.workout,
    required this.exerciseId,
    this.logResults = const {},
    this.postedExtras = const [],
  });

  factory ExerciseSetsPresentationViewState.initial(String exerciseId, WorkoutViewState workout) =>
      ExerciseSetsPresentationViewState(workout: workout, exerciseId: exerciseId);

  @override
  final WorkoutViewState workout;
  final String exerciseId;
  @override
  final List<WorkoutSetExecution> postedExtras;
  final Map<String, FutureResult<Either<LogWorkoutSetFailure, String>>> logResults;

  @override
  bool isLogging(WorkoutSetInputTarget target) => logResults[target.statusKey]?.isPending ?? false;

  @override
  String? postedExecutionId(String exerciseId, String plannedSetId) =>
      logResults[PlannedWorkoutSetInputTarget(exerciseId, plannedSetId).statusKey]?.result?.getSuccess();

  @override
  int get exerciseIndex => workout.exercises.indexWhere((item) => item.planned.id == exerciseId);

  ExerciseSetsPresentationViewState copyWith({
    WorkoutViewState? workout,
    List<WorkoutSetExecution>? postedExtras,
    Map<String, FutureResult<Either<LogWorkoutSetFailure, String>>>? logResults,
  }) => ExerciseSetsPresentationViewState(
    workout: workout ?? this.workout,
    postedExtras: postedExtras ?? this.postedExtras,
    exerciseId: exerciseId,
    logResults: logResults ?? this.logResults,
  );
}
