import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';

typedef RecalledSetMetrics = ({num? weightKg, int? durationSec, num? distanceM, int revision});

enum WorkoutPhase { set, rest }

abstract class WorkoutViewState {
  Map<String, JournalHistory> get exerciseHistory;
  Map<String, RecalledSetMetrics> get recalledMetrics;
  String get workoutTitle;
  String get exerciseName;
  int get setNumber;
  int get totalSets;
  int get seconds;
  String elapsedLabel({bool padMinutes = false});
  int get restDuration;
  int get weightKg;
  int get repetitions;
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
  bool get showsList;
  bool get soundEnabled;
  Map<String, ({int? weight, int? repetitions})> get setInputs;
  Map<String, List<({int id, int weight, int repetitions})>> get extraSetInputs;
}

// Clock values are observed at the timer widgets. Collections are replaced on edit.
bool workoutContentChanged(WorkoutViewState previous, WorkoutViewState next) =>
    !identical(previous.workout, next.workout) ||
    !identical(previous.exercises, next.exercises) ||
    !identical(previous.setInputs, next.setInputs) ||
    !identical(previous.extraSetInputs, next.extraSetInputs) ||
    !identical(previous.recalledMetrics, next.recalledMetrics) ||
    previous.exerciseIndex != next.exerciseIndex ||
    previous.setNumber != next.setNumber ||
    previous.phase != next.phase ||
    previous.showsRecordedSet != next.showsRecordedSet ||
    previous.isBusy != next.isBusy ||
    previous.canRetryFinish != next.canRetryFinish ||
    previous.soundEnabled != next.soundEnabled ||
    previous.workoutTitle != next.workoutTitle;

class WorkoutPresentationViewState implements WorkoutViewState {
  const WorkoutPresentationViewState({
    required this.params,
    required this.exerciseIndex,
    required this.setIndex,
    required this.seconds,
    this.now = DateTime.now,
    this.restDuration = 72,
    required this.phase,
    required this.isCollapsed,
    this.workout,
    this.isExerciseListOpen = false,
    this.showsRecordedSet = false,
    this.canRetryFinish = false,
    this.showsList = true,
    this.soundEnabled = true,
    this.operationResult = const FutureResult<void>.empty(),
    this.exerciseHistory = const {},
    this.recalledMetrics = const {},
    this.setInputs = const {},
    this.extraSetInputs = const {},
  });

  factory WorkoutPresentationViewState.initial(WorkoutInitialParams params, {DateTime Function() now = DateTime.now}) {
    final setIndex = params.exercises.isEmpty ? 1 : 0;
    return WorkoutPresentationViewState(
      params: params,
      now: now,
      exerciseIndex: 0,
      setIndex: setIndex,
      seconds: params.exercises.isEmpty ? 23 : 0,
      phase: WorkoutPhase.set,
      isCollapsed: false,
    );
  }

  @override
  final Map<String, JournalHistory> exerciseHistory;
  @override
  final Map<String, RecalledSetMetrics> recalledMetrics;
  @override
  final Map<String, ({int? weight, int? repetitions})> setInputs;
  @override
  final Map<String, List<({int id, int weight, int repetitions})>> extraSetInputs;
  final FutureResult<void> operationResult;
  @override
  bool get isBusy => operationResult.isPending;

  final WorkoutInitialParams params;
  final DateTime Function() now;

  @override
  String elapsedLabel({bool padMinutes = false}) {
    final start = workout?.startedAt;
    final duration = start == null ? Duration.zero : (workout?.finishedAt ?? now()).difference(start);
    final seconds = duration.isNegative ? 0 : duration.inSeconds;
    final minutes = (seconds ~/ 60).toString().padLeft(padMinutes ? 2 : 1, '0');
    return '$minutes:${(seconds % 60).toString().padLeft(2, '0')}';
  }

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
  final bool showsList;
  @override
  final bool soundEnabled;
  @override
  final int exerciseIndex;
  final int setIndex;
  @override
  final int seconds;
  @override
  final int restDuration;
  PlannedSet? get _activeSet {
    if (exerciseIndex < 0 || exerciseIndex >= exercises.length) return null;
    final sets = exercises[exerciseIndex].planned.sessionSets;
    if (setIndex < 0 || setIndex >= sets.length) return null;
    return sets[setIndex];
  }

  @override
  int get weightKg =>
      setInputs[_activeSet?.id]?.weight ?? _activeSet?.targetWeightKg?.round() ?? (exercises.isEmpty ? 80 : 0);
  @override
  int get repetitions =>
      setInputs[_activeSet?.id]?.repetitions ??
      _activeSet?.minReps ??
      _activeSet?.maxReps ??
      (exercises.isEmpty ? 7 : 0);
  @override
  final WorkoutPhase phase;
  @override
  final bool isCollapsed;

  @override
  String get workoutTitle => params.workoutTitle;
  @override
  String get exerciseName =>
      params.exercises.isEmpty ? 'Жим штанги лёжа' : params.exercises[exerciseIndex].exercise.name;
  int get _setCount => params.exercises.isEmpty ? 4 : params.exercises[exerciseIndex].planned.sessionSets.length;
  @override
  int get setNumber => setIndex + 1;
  @override
  int get totalSets => _setCount == 0 ? 1 : _setCount;
  @override
  bool get isLastSet => setNumber >= totalSets;
  WorkoutPresentationViewState copyWith({
    WorkoutInitialParams? params,
    int? exerciseIndex,
    int? setIndex,
    int? seconds,
    int? restDuration,
    WorkoutPhase? phase,
    Map<String, JournalHistory>? exerciseHistory,
    Map<String, RecalledSetMetrics>? recalledMetrics,
    bool? isCollapsed,
    Workout? workout,
    bool? isExerciseListOpen,
    bool? showsRecordedSet,
    bool? canRetryFinish,
    bool? showsList,
    bool? soundEnabled,
    FutureResult<void>? operationResult,
    Map<String, ({int? weight, int? repetitions})>? setInputs,
    Map<String, List<({int id, int weight, int repetitions})>>? extraSetInputs,
  }) => WorkoutPresentationViewState(
    params: params ?? this.params,
    now: now,
    exerciseIndex: exerciseIndex ?? this.exerciseIndex,
    setIndex: setIndex ?? this.setIndex,
    seconds: seconds ?? this.seconds,
    restDuration: restDuration ?? this.restDuration,
    phase: phase ?? this.phase,
    exerciseHistory: exerciseHistory ?? this.exerciseHistory,
    recalledMetrics: recalledMetrics ?? this.recalledMetrics,
    isCollapsed: isCollapsed ?? this.isCollapsed,
    workout: workout ?? this.workout,
    isExerciseListOpen: isExerciseListOpen ?? this.isExerciseListOpen,
    showsRecordedSet: showsRecordedSet ?? this.showsRecordedSet,
    canRetryFinish: canRetryFinish ?? this.canRetryFinish,
    showsList: showsList ?? this.showsList,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    operationResult: operationResult ?? this.operationResult,
    setInputs: setInputs ?? this.setInputs,
    extraSetInputs: extraSetInputs ?? this.extraSetInputs,
  );
}
