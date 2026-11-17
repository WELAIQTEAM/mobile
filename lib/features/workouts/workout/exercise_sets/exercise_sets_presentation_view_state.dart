import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

abstract class ExerciseSetsViewState {
  WorkoutViewState get workout;
  int get exerciseIndex;
  bool isLogging(WorkoutSetInputTarget target);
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
  final Map<String, FutureResult<Either<LogWorkoutSetFailure, String>>> logResults;

  @override
  bool isLogging(WorkoutSetInputTarget target) => logResults[target.statusKey]?.isPending ?? false;

  @override
  int get exerciseIndex => workout.exercises.indexWhere((item) => item.planned.id == exerciseId);

  ExerciseSetsPresentationViewState copyWith({
    WorkoutViewState? workout,
    Map<String, FutureResult<Either<LogWorkoutSetFailure, String>>>? logResults,
  }) => ExerciseSetsPresentationViewState(
    workout: workout ?? this.workout,
    exerciseId: exerciseId,
    logResults: logResults ?? this.logResults,
  );
}
