import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';

const _unchanged = Object();

enum WorkoutPhase { set, rest }

abstract class WorkoutViewState {
  String get workoutTitle;
  String get exerciseName;
  int get setNumber;
  int get totalSets;
  int get seconds;
  int get restDuration;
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
  bool get showsRecordedSet;
  bool get isBusy;
  bool get canRetryFinish;
  Map<String, ({int? weight, int? repetitions})> get setInputs;
  Map<String, List<({int id, int weight, int repetitions})>> get extraSetInputs;
}

class WorkoutPresentationViewState implements WorkoutViewState {
  const WorkoutPresentationViewState({
    required this.params,
    required this.exerciseIndex,
    required this.setIndex,
    required this.seconds,
    this.restDuration = 72,
    required this.weightKg,
    required this.repetitions,
    required this.phase,
    required this.isCollapsed,
    this.workout,
    this.activeDraft,
    this.lastRecordedSetId,
    this.editingSetId,
    this.lastStartedAtMs,
    this.lastFinishedAtMs,
    this.isExerciseListOpen = false,
    this.showsRecordedSet = false,
    this.canRetryFinish = false,
    this.operationResult = const FutureResult<void>.empty(),
    this.setInputs = const {},
    this.extraSetInputs = const {},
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
      isCollapsed: true,
    );
  }

  @override
  final Map<String, List<({int id, int weight, int repetitions})>> extraSetInputs;
  final FutureResult<void> operationResult;
  @override
  final Map<String, ({int? weight, int? repetitions})> setInputs;
  @override
  bool get isBusy => operationResult.isPending;

  final WorkoutSetDraft? activeDraft;
  final String? lastRecordedSetId;
  final String? editingSetId;
  final int? lastStartedAtMs;
  final int? lastFinishedAtMs;
  final WorkoutInitialParams params;
  @override
  final Workout? workout;
  @override
  List<WorkoutExercise> get exercises => params.exercises;
  @override
  final bool isExerciseListOpen;
  @override
  final bool showsRecordedSet;
  @override
  final bool canRetryFinish;
  @override
  final int exerciseIndex;
  final int setIndex;
  @override
  final int seconds;
  @override
  final int restDuration;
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
    WorkoutInitialParams? params,
    int? exerciseIndex,
    int? setIndex,
    int? seconds,
    int? restDuration,
    int? weightKg,
    int? repetitions,
    WorkoutPhase? phase,
    bool? isCollapsed,
    Workout? workout,
    Object? activeDraft = _unchanged,
    Object? lastRecordedSetId = _unchanged,
    Object? editingSetId = _unchanged,
    Object? lastStartedAtMs = _unchanged,
    Object? lastFinishedAtMs = _unchanged,
    bool? isExerciseListOpen,
    bool? showsRecordedSet,
    bool? canRetryFinish,
    FutureResult<void>? operationResult,
    Map<String, ({int? weight, int? repetitions})>? setInputs,
    Map<String, List<({int id, int weight, int repetitions})>>? extraSetInputs,
  }) => WorkoutPresentationViewState(
    params: params ?? this.params,
    exerciseIndex: exerciseIndex ?? this.exerciseIndex,
    setIndex: setIndex ?? this.setIndex,
    seconds: seconds ?? this.seconds,
    restDuration: restDuration ?? this.restDuration,
    weightKg: weightKg ?? this.weightKg,
    repetitions: repetitions ?? this.repetitions,
    phase: phase ?? this.phase,
    isCollapsed: isCollapsed ?? this.isCollapsed,
    workout: workout ?? this.workout,
    activeDraft: identical(activeDraft, _unchanged) ? this.activeDraft : activeDraft as WorkoutSetDraft?,
    lastRecordedSetId: identical(lastRecordedSetId, _unchanged) ? this.lastRecordedSetId : lastRecordedSetId as String?,
    editingSetId: identical(editingSetId, _unchanged) ? this.editingSetId : editingSetId as String?,
    lastStartedAtMs: identical(lastStartedAtMs, _unchanged) ? this.lastStartedAtMs : lastStartedAtMs as int?,
    lastFinishedAtMs: identical(lastFinishedAtMs, _unchanged) ? this.lastFinishedAtMs : lastFinishedAtMs as int?,
    isExerciseListOpen: isExerciseListOpen ?? this.isExerciseListOpen,
    showsRecordedSet: showsRecordedSet ?? this.showsRecordedSet,
    canRetryFinish: canRetryFinish ?? this.canRetryFinish,
    operationResult: operationResult ?? this.operationResult,
    setInputs: setInputs ?? this.setInputs,
    extraSetInputs: extraSetInputs ?? this.extraSetInputs,
  );
}
