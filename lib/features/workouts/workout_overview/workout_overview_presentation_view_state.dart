import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_overview_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';

typedef WorkoutOverviewSection = ({String title, List<WorkoutExerciseGroup> groups});

extension WorkoutOverviewSectionDetails on WorkoutOverviewSection {
  Iterable<WorkoutExercise> get exercises => groups.expand((group) => group.exercises);
  int get exerciseCount => exercises.length;

  String? get plannedDuration {
    var seconds = 0;
    for (final exercise in exercises) {
      final sets = exercise.planned.sessionSets;
      if (sets.isEmpty) return null;
      for (final set in sets) {
        final duration = set.targetDurationSec;
        if (duration == null || duration <= 0) return null;
        seconds += duration;
      }
    }
    return seconds == 0
        ? null
        : seconds % 60 == 0
        ? '${seconds ~/ 60} min'
        : '$seconds sec';
  }
}

abstract class WorkoutOverviewViewState {
  Workout? get workout;
  List<WorkoutExercise> get exercises;
  List<WorkoutOverviewSection> get sections;
  WorkoutExercise? get selectedExercise;
  bool get isLoading;
  bool get isStarting;
  bool get isAdding;
  bool get isSavingOrder;
}

class WorkoutOverviewPresentationViewState implements WorkoutOverviewViewState {
  WorkoutOverviewPresentationViewState({
    required this.loadResult,
    required this.startResult,
    this.selectedExercise,
    this.isSavingOrder = false,
    this.addResult = const FutureResult<void>.empty(),
    List<WorkoutOverviewSection>? sections,
  }) : sections = sections ?? _sections(loadResult.result?.getSuccess()?.exercises ?? const []);

  factory WorkoutOverviewPresentationViewState.initial(
    WorkoutOverviewInitialParams params,
  ) => WorkoutOverviewPresentationViewState(
    loadResult: const FutureResult<Either<LoadWorkoutOverviewFailure, WorkoutOverviewContent>>.empty(),
    startResult: const FutureResult<Either<StartWorkoutFailure, Workout>>.empty(),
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
  final List<WorkoutOverviewSection> sections;

  static List<WorkoutOverviewSection> _sections(List<WorkoutExercise> exercises) {
    final result = <WorkoutOverviewSection>[];
    for (final group in groupWorkoutExercises(exercises)) {
      if (result.isEmpty || result.last.title != group.section) {
        result.add((title: group.section, groups: []));
      }
      result.last.groups.add(group);
    }
    return List.unmodifiable([
      for (final section in result)
        (title: section.title, groups: List<WorkoutExerciseGroup>.unmodifiable(section.groups)),
    ]);
  }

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
    sections: loadResult == null || identical(loadResult.result?.getSuccess()?.exercises, exercises) ? sections : null,
    startResult: clearStartResult ? const FutureResult.empty() : startResult ?? this.startResult,
    selectedExercise: clearSelection ? null : selectedExercise ?? this.selectedExercise,
    isSavingOrder: isSavingOrder ?? this.isSavingOrder,
    addResult: addResult ?? this.addResult,
  );
}
