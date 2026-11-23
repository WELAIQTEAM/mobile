import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_overview_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';

abstract class WorkoutOverviewViewState {
  Workout? get workout;
  List<WorkoutExercise> get exercises;
  WorkoutExercise? get selectedExercise;
  bool get isLoading;
  bool get isStarting;
  bool get isAdding;
  bool get isSavingOrder;
}

class WorkoutOverviewPresentationViewState implements WorkoutOverviewViewState {
  const WorkoutOverviewPresentationViewState({
    required this.loadResult,
    required this.startResult,
    this.selectedExercise,
    this.isSavingOrder = false,
    this.addResult = const FutureResult<void>.empty(),
  });

  factory WorkoutOverviewPresentationViewState.initial(
    WorkoutOverviewInitialParams params,
  ) => const WorkoutOverviewPresentationViewState(
    loadResult: FutureResult<Either<LoadWorkoutOverviewFailure, WorkoutOverviewContent>>.empty(),
    startResult: FutureResult<Either<StartWorkoutFailure, Workout>>.empty(),
  );

  final FutureResult<Either<LoadWorkoutOverviewFailure, WorkoutOverviewContent>> loadResult;
  final FutureResult<Either<StartWorkoutFailure, Workout>> startResult;
  final FutureResult<void> addResult;
  @override
  bool get isAdding => addResult.isPending;
  @override
  final WorkoutExercise? selectedExercise;
  @override
  final bool isSavingOrder;

  @override
  Workout? get workout => startResult.result?.getSuccess() ?? loadResult.result?.getSuccess()?.workout;
  @override
  List<WorkoutExercise> get exercises => loadResult.result?.getSuccess()?.exercises ?? const [];
  @override
  bool get isLoading => loadResult.isNotStarted || loadResult.isPending;
  @override
  bool get isStarting => startResult.isPending;
  WorkoutOverviewPresentationViewState copyWith({
    FutureResult<Either<LoadWorkoutOverviewFailure, WorkoutOverviewContent>>? loadResult,
    FutureResult<Either<StartWorkoutFailure, Workout>>? startResult,
    WorkoutExercise? selectedExercise,
    bool clearSelection = false,
    bool clearStartResult = false,
    bool? isSavingOrder,
    FutureResult<void>? addResult,
  }) => WorkoutOverviewPresentationViewState(
    loadResult: loadResult ?? this.loadResult,
    startResult: clearStartResult ? const FutureResult.empty() : startResult ?? this.startResult,
    selectedExercise: clearSelection ? null : selectedExercise ?? this.selectedExercise,
    isSavingOrder: isSavingOrder ?? this.isSavingOrder,
    addResult: addResult ?? this.addResult,
  );
}
