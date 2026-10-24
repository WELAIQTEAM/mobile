import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';

abstract class WorkoutOverviewViewState {
  Workout? get workout;
  List<WorkoutExercise> get exercises;
  WorkoutExercise? get selectedExercise;
  bool get isLoading;
  bool get isStarting;
  bool get isOpeningVideo;
}

class WorkoutOverviewPresentationViewState implements WorkoutOverviewViewState {
  const WorkoutOverviewPresentationViewState({
    required this.loadResult,
    required this.startResult,
    required this.videoResult,
    this.selectedExercise,
  });

  factory WorkoutOverviewPresentationViewState.initial(
    WorkoutOverviewInitialParams params,
  ) => const WorkoutOverviewPresentationViewState(
    loadResult:
        FutureResult<Either<WorkoutFailure, WorkoutOverviewContent>>.empty(),
    startResult: FutureResult<Either<WorkoutFailure, Workout>>.empty(),
    videoResult: FutureResult<Either<WorkoutFailure, Unit>>.empty(),
  );

  final FutureResult<Either<WorkoutFailure, WorkoutOverviewContent>> loadResult;
  final FutureResult<Either<WorkoutFailure, Workout>> startResult;
  final FutureResult<Either<WorkoutFailure, Unit>> videoResult;
  @override
  final WorkoutExercise? selectedExercise;

  @override
  Workout? get workout =>
      startResult.result?.getSuccess() ??
      loadResult.result?.getSuccess()?.workout;
  @override
  List<WorkoutExercise> get exercises =>
      loadResult.result?.getSuccess()?.exercises ?? const [];
  @override
  bool get isLoading => loadResult.isNotStarted || loadResult.isPending;
  @override
  bool get isStarting => startResult.isPending;
  @override
  bool get isOpeningVideo => videoResult.isPending;
  WorkoutOverviewPresentationViewState copyWith({
    FutureResult<Either<WorkoutFailure, WorkoutOverviewContent>>? loadResult,
    FutureResult<Either<WorkoutFailure, Workout>>? startResult,
    FutureResult<Either<WorkoutFailure, Unit>>? videoResult,
    WorkoutExercise? selectedExercise,
    bool clearSelection = false,
  }) => WorkoutOverviewPresentationViewState(
    loadResult: loadResult ?? this.loadResult,
    startResult: startResult ?? this.startResult,
    videoResult: videoResult ?? this.videoResult,
    selectedExercise: clearSelection
        ? null
        : selectedExercise ?? this.selectedExercise,
  );
}
