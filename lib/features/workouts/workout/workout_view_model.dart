import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/presentation/workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout/workout_navigator.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

class WorkoutViewModel extends AppCubit<WorkoutViewState> {
  WorkoutViewModel(
    super.initialState,
    this._navigator,
    this._workoutRepository,
  );

  final WorkoutNavigator _navigator;
  final WorkoutRepository _workoutRepository;
  Timer? _ticker;
  Workout? _workout;
  String? _lastRecordedSetId;
  String? _editingSetId;
  var _isMutating = false;

  WorkoutPresentationViewState get _current =>
      state as WorkoutPresentationViewState;

  @override
  void onInit() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    if (_current.params.workoutId.isNotEmpty) {
      unawaited(_loadWorkout(restoreProgress: true));
    }
  }

  Future<void> _loadWorkout({
    bool showFailure = true,
    bool restoreProgress = false,
  }) async {
    final result = await _workoutRepository.getById(_current.params.workoutId);
    if (isClosed) return;
    result.fold(
      (failure) {
        if (showFailure) _navigator.showError(failure.displayableError());
      },
      (workout) {
        _workout = workout;
        if (restoreProgress) _restoreProgress(workout);
      },
    );
  }

  void _tick() {
    if (isClosed) return;
    if (_current.phase == WorkoutPhase.rest) {
      if (_current.seconds <= 1) {
        unawaited(startNextSet());
      } else {
        emit(_current.copyWith(seconds: _current.seconds - 1));
      }
    } else {
      final seconds = _current.seconds + 1;
      emit(
        _current.copyWith(
          seconds: seconds,
          isCollapsed: seconds >= 60 ? false : null,
        ),
      );
    }
  }

  void changeWeight(int delta) => emit(
    _current.copyWith(
      weightKg: (_current.weightKg + delta).clamp(0, 500).toInt(),
    ),
  );

  void changeRepetitions(int delta) => emit(
    _current.copyWith(
      repetitions: (_current.repetitions + delta).clamp(0, 100).toInt(),
    ),
  );

  void collapseSheet() => emit(_current.copyWith(isCollapsed: true));

  void expandSheet() => emit(_current.copyWith(isCollapsed: false));

  Future<void> logSet() async {
    if (_current.phase != WorkoutPhase.set || _isMutating) return;
    if (_current.params.workoutId.isEmpty) {
      _showRest();
      return;
    }

    _isMutating = true;
    final plannedSet = _plannedSet;
    final executionId = await _ensureExerciseExecution();
    if (plannedSet == null || executionId == null || isClosed) {
      _isMutating = false;
      return;
    }

    final result = _editingSetId == null
        ? await _workoutRepository.recordSet(
            workoutId: _current.params.workoutId,
            executionId: executionId,
            outcome: WorkoutSetOutcome.performed,
            plannedSetId: plannedSet.id,
            kind: plannedSet.kind,
            repetitions: _current.repetitions,
            weightKg: _current.weightKg,
          )
        : await _workoutRepository.updateSet(
            workoutId: _current.params.workoutId,
            setId: _editingSetId!,
            outcome: WorkoutSetOutcome.performed,
            plannedSetId: plannedSet.id,
            kind: plannedSet.kind,
            repetitions: _current.repetitions,
            weightKg: _current.weightKg,
          );
    if (isClosed) {
      _isMutating = false;
      return;
    }
    final failure = result.fold((failure) => failure, (_) => null);
    if (failure != null) {
      _isMutating = false;
      _navigator.showError(failure.displayableError());
      return;
    }
    await _loadWorkout(showFailure: false);
    _isMutating = false;
    if (isClosed) return;
    _lastRecordedSetId = _recordedSetForCurrent?.id;
    _editingSetId = null;
    _showRest();
  }

  Future<String?> _ensureExerciseExecution() async {
    final plannedExercise = _plannedExercise;
    if (plannedExercise == null) return null;
    final existing = _executionForCurrent;
    if (existing != null) return existing.id;

    final result = await _workoutRepository.selectExercise(
      workoutId: _current.params.workoutId,
      plannedExerciseId: plannedExercise.id,
      actualExerciseId: plannedExercise.exerciseId,
    );
    final failure = result.fold((failure) => failure, (_) => null);
    if (failure != null) {
      _navigator.showError(failure.displayableError());
      return null;
    }
    await _loadWorkout(showFailure: false);
    return _executionForCurrent?.id;
  }

  Future<void> editLoggedSet() async {
    if (_isMutating) return;
    _editingSetId = _lastRecordedSetId ?? _recordedSetForCurrent?.id;
    emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 23));
  }

  Future<void> undoLoggedSet() async {
    final setId = _lastRecordedSetId ?? _recordedSetForCurrent?.id;
    if (_isMutating || setId == null || _current.params.workoutId.isEmpty) {
      emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 23));
      return;
    }
    _isMutating = true;
    final result = await _workoutRepository.deleteSet(
      workoutId: _current.params.workoutId,
      setId: setId,
    );
    _isMutating = false;
    if (isClosed) return;
    result.fold(
      (failure) => _navigator.showError(failure.displayableError()),
      (_) {
        _lastRecordedSetId = null;
        _editingSetId = null;
        unawaited(_loadWorkout(showFailure: false));
        emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 23));
      },
    );
  }

  void addRestTime() => emit(_current.copyWith(seconds: _current.seconds + 30));

  Future<void> startNextSet() async {
    if (_current.isLastSet) {
      await finishExercise();
      return;
    }
    _lastRecordedSetId = null;
    _editingSetId = null;
    emit(
      _current.copyWith(
        setIndex: _current.setIndex + 1,
        seconds: 0,
        phase: WorkoutPhase.set,
        isCollapsed: false,
      ),
    );
  }

  Future<void> finishExercise() async {
    final nextIndex = _current.exerciseIndex + 1;
    if (nextIndex >= _current.params.exercises.length) {
      await _finishWorkout();
      return;
    }
    final sets = _current.params.exercises[nextIndex].planned.workingSets;
    final nextSet = sets.isEmpty ? null : sets.first;
    _lastRecordedSetId = null;
    _editingSetId = null;
    emit(
      _current.copyWith(
        exerciseIndex: nextIndex,
        setIndex: 0,
        seconds: 0,
        weightKg: nextSet?.targetWeightKg?.round() ?? 80,
        repetitions: nextSet?.minReps ?? 7,
        phase: WorkoutPhase.set,
        isCollapsed: false,
      ),
    );
  }

  Future<void> _finishWorkout() async {
    if (_current.params.workoutId.isEmpty) {
      _navigator.closeWorkout();
      return;
    }
    if (_isMutating) return;
    _isMutating = true;
    final result = await _workoutRepository.finish(
      workoutId: _current.params.workoutId,
      skippedPlannedExerciseIds: const [],
      skippedPlannedSetIds: _unrecordedPlannedSetIds,
    );
    _isMutating = false;
    if (isClosed) return;
    result.fold(
      (failure) => _navigator.showError(failure.displayableError()),
      (_) => _navigator.closeWorkout(),
    );
  }

  void _showRest() => emit(
    _current.copyWith(
      phase: WorkoutPhase.rest,
      seconds: 72,
      isCollapsed: false,
    ),
  );

  void _restoreProgress(Workout workout) {
    for (
      var exerciseIndex = 0;
      exerciseIndex < _current.params.exercises.length;
      exerciseIndex++
    ) {
      final plannedExercise = _current.params.exercises[exerciseIndex].planned;
      final sets = plannedExercise.workingSets;
      final execution = _executionFor(plannedExercise.id, workout);
      if (execution?.outcome == 'skipped') continue;

      for (var setIndex = 0; setIndex < sets.length; setIndex++) {
        final plannedSet = sets[setIndex];
        if (_recordedSet(execution, plannedSet.id) != null) continue;

        final previousSet = _lastPerformedSetBefore(execution, sets, setIndex);
        emit(
          _current.copyWith(
            exerciseIndex: exerciseIndex,
            setIndex: setIndex,
            seconds: 0,
            weightKg:
                previousSet?.weightKg?.round() ??
                plannedSet.targetWeightKg?.round() ??
                80,
            repetitions: previousSet?.repetitions ?? plannedSet.minReps ?? 7,
            phase: WorkoutPhase.set,
            isCollapsed: false,
          ),
        );
        return;
      }
    }
  }

  PlannedExercise? get _plannedExercise => _current.params.exercises.isEmpty
      ? null
      : _current.params.exercises[_current.exerciseIndex].planned;

  PlannedSet? get _plannedSet {
    final sets = _plannedExercise?.workingSets;
    if (sets == null || sets.isEmpty) return null;
    return sets[_current.setIndex.clamp(0, sets.length - 1).toInt()];
  }

  WorkoutExerciseExecution? get _executionForCurrent {
    final plannedExerciseId = _plannedExercise?.id;
    return plannedExerciseId == null ? null : _executionFor(plannedExerciseId);
  }

  WorkoutSetExecution? get _recordedSetForCurrent {
    final plannedSetId = _plannedSet?.id;
    if (plannedSetId == null) return null;
    return _recordedSet(_executionForCurrent, plannedSetId);
  }

  WorkoutExerciseExecution? _executionFor(
    String plannedExerciseId, [
    Workout? workout,
  ]) {
    for (final execution in (workout ?? _workout)?.executions ?? const []) {
      if (execution.plannedExerciseId == plannedExerciseId) return execution;
    }
    return null;
  }

  WorkoutSetExecution? _recordedSet(
    WorkoutExerciseExecution? execution,
    String plannedSetId,
  ) {
    if (execution == null) return null;
    for (final set in execution.sets.reversed) {
      if (set.plannedSetId == plannedSetId) return set;
    }
    return null;
  }

  WorkoutSetExecution? _lastPerformedSetBefore(
    WorkoutExerciseExecution? execution,
    List<PlannedSet> sets,
    int beforeIndex,
  ) {
    for (var index = beforeIndex - 1; index >= 0; index--) {
      final set = _recordedSet(execution, sets[index].id);
      if (set?.outcome == WorkoutSetOutcome.performed) return set;
    }
    return null;
  }

  List<String> get _unrecordedPlannedSetIds {
    final recordedIds = {
      for (final execution in _workout?.executions ?? const [])
        for (final set in execution.sets) set.plannedSetId,
    };
    return [
      for (final exercise in _workout?.plan ?? const [])
        for (final set in exercise.workingSets)
          if (!recordedIds.contains(set.id)) set.id,
    ];
  }

  void navigateBack() => _navigator.closeWorkout();

  @override
  Future<void> close() async {
    _ticker?.cancel();
    await super.close();
  }
}
