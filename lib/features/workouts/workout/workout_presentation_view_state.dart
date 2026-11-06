import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';

enum WorkoutPhase { set, rest }

abstract class WorkoutViewState {
  String get workoutTitle;
  String get exerciseName;
  String? get exerciseImageUrl;
  String? get exerciseVideoUrl;
  int get setNumber;
  int get totalSets;
  int get seconds;
  int get weightKg;
  int get repetitions;
  int get targetWeightKg;
  int get targetMinReps;
  int get targetMaxReps;
  WorkoutPhase get phase;
  bool get isCollapsed;
  bool get isLastSet;
  Workout? get workout;
  List<WorkoutExercise> get exercises;
  int get exerciseIndex;
  bool get isExerciseListOpen;
}

class WorkoutPresentationViewState implements WorkoutViewState {
  const WorkoutPresentationViewState({
    required this.params,
    required this.exerciseIndex,
    required this.setIndex,
    required this.seconds,
    required this.weightKg,
    required this.repetitions,
    required this.phase,
    required this.isCollapsed,
    this.workout,
    this.isExerciseListOpen = false,
  });

  factory WorkoutPresentationViewState.initial(WorkoutInitialParams params) {
    final List<PlannedSet> sets = params.exercises.isEmpty ? const [] : params.exercises.first.planned.workingSets;
    final setIndex = params.exercises.isEmpty ? 1 : 0;
    final set = sets.isEmpty ? null : sets[setIndex.clamp(0, sets.length - 1).toInt()];
    return WorkoutPresentationViewState(
      params: params,
      exerciseIndex: 0,
      setIndex: setIndex,
      seconds: params.exercises.isEmpty ? 23 : 0,
      weightKg: set?.targetWeightKg?.round() ?? 80,
      repetitions: set?.minReps ?? 7,
      phase: WorkoutPhase.set,
      isCollapsed: false,
    );
  }

  final WorkoutInitialParams params;
  @override
  final Workout? workout;
  @override
  List<WorkoutExercise> get exercises => params.exercises;
  @override
  final bool isExerciseListOpen;
  @override
  final int exerciseIndex;
  final int setIndex;
  @override
  final int seconds;
  @override
  final int weightKg;
  @override
  final int repetitions;
  @override
  final WorkoutPhase phase;
  @override
  final bool isCollapsed;

  @override
  String get workoutTitle => params.workoutTitle;
  @override
  String get exerciseName =>
      params.exercises.isEmpty ? 'Жим штанги лёжа' : params.exercises[exerciseIndex].exercise.name;
  @override
  String? get exerciseImageUrl => params.exercises.isEmpty ? null : params.exercises[exerciseIndex].exercise.imageUrl;
  @override
  String? get exerciseVideoUrl => params.exercises.isEmpty ? null : params.exercises[exerciseIndex].exercise.videoUrl;
  int get _setCount => params.exercises.isEmpty ? 4 : params.exercises[exerciseIndex].planned.workingSets.length;
  @override
  int get setNumber => setIndex + 1;
  @override
  int get totalSets => _setCount == 0 ? 1 : _setCount;
  @override
  bool get isLastSet => setNumber >= totalSets;
  @override
  int get targetWeightKg => _plannedSet?.targetWeightKg?.round() ?? 80;
  @override
  int get targetMinReps => _plannedSet?.minReps ?? 6;
  @override
  int get targetMaxReps => _plannedSet?.maxReps ?? _plannedSet?.minReps ?? 8;

  PlannedSet? get _plannedSet {
    if (params.exercises.isEmpty) return null;
    final sets = params.exercises[exerciseIndex].planned.workingSets;
    return sets.isEmpty ? null : sets[setIndex.clamp(0, sets.length - 1).toInt()];
  }

  WorkoutPresentationViewState copyWith({
    int? exerciseIndex,
    int? setIndex,
    int? seconds,
    int? weightKg,
    int? repetitions,
    WorkoutPhase? phase,
    bool? isCollapsed,
    Workout? workout,
    bool? isExerciseListOpen,
  }) => WorkoutPresentationViewState(
    params: params,
    exerciseIndex: exerciseIndex ?? this.exerciseIndex,
    setIndex: setIndex ?? this.setIndex,
    seconds: seconds ?? this.seconds,
    weightKg: weightKg ?? this.weightKg,
    repetitions: repetitions ?? this.repetitions,
    phase: phase ?? this.phase,
    isCollapsed: isCollapsed ?? this.isCollapsed,
    workout: workout ?? this.workout,
    isExerciseListOpen: isExerciseListOpen ?? this.isExerciseListOpen,
  );
}
