import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

abstract class HomeViewState {
  String get userName;
  List<WorkoutSummary> get workouts;
  List<WorkoutSummary> get upcomingWorkouts;
  bool get isLoading;
  bool get isCreating;
  bool get canRetryLoad;
  WorkoutSummary? get nextWorkout;
  WorkoutSummary? get lastWorkout;
  Workout? get upcomingPlan;
  Exercise? get firstExercise;
}

class HomePresentationViewState implements HomeViewState {
  const HomePresentationViewState({
    required this.loadResult,
    required this.createResult,
  });

  factory HomePresentationViewState.initial(HomeInitialParams params) =>
      const HomePresentationViewState(
        loadResult: FutureResult<Either<HomeFailure, HomeContent>>.empty(),
        createResult: FutureResult<Either<HomeFailure, Workout>>.empty(),
      );

  final FutureResult<Either<HomeFailure, HomeContent>> loadResult;
  final FutureResult<Either<HomeFailure, Workout>> createResult;

  @override
  String get userName => loadResult.result?.getSuccess()?.userName ?? '';
  @override
  List<WorkoutSummary> get workouts =>
      loadResult.result?.getSuccess()?.workouts ?? const [];
  @override
  List<WorkoutSummary> get upcomingWorkouts =>
      loadResult.result?.getSuccess()?.upcomingWorkouts ?? const [];
  @override
  WorkoutSummary? get nextWorkout =>
      loadResult.result?.getSuccess()?.nextWorkout;
  @override
  WorkoutSummary? get lastWorkout =>
      loadResult.result?.getSuccess()?.lastWorkout;
  @override
  Workout? get upcomingPlan => loadResult.result?.getSuccess()?.upcomingPlan;
  @override
  Exercise? get firstExercise => loadResult.result?.getSuccess()?.firstExercise;
  @override
  bool get isLoading => loadResult.isNotStarted || loadResult.isPending;
  @override
  bool get isCreating => createResult.isPending;
  @override
  bool get canRetryLoad =>
      loadResult.isRejected || loadResult.result?.isFailure == true;

  HomePresentationViewState copyWith({
    FutureResult<Either<HomeFailure, HomeContent>>? loadResult,
    FutureResult<Either<HomeFailure, Workout>>? createResult,
  }) => HomePresentationViewState(
    loadResult: loadResult ?? this.loadResult,
    createResult: createResult ?? this.createResult,
  );
}
