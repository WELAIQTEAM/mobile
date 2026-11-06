import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_weight_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_repetitions_use_case.dart';
import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/finish_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/log_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_next_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/presentation/workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout/workout_navigator.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

class WorkoutViewModel extends AppCubit<WorkoutViewState> {
  WorkoutViewModel(
    super.initialState,
    this._navigator,
    this._getWorkout,
    this._logSet,
    this._deleteSet,
    this._finishWorkoutUseCase,
    this._resolveProgress,
    this._resolveNextExercise,
    this._changeWeight,
    this._changeRepetitions,
  );

  final WorkoutNavigator _navigator;
  final GetWorkoutByIdUseCase _getWorkout;
  final LogWorkoutSetUseCase _logSet;
  final DeleteWorkoutSetUseCase _deleteSet;
  final FinishWorkoutUseCase _finishWorkoutUseCase;
  final ResolveWorkoutProgressUseCase _resolveProgress;
  final ResolveNextWorkoutExerciseUseCase _resolveNextExercise;
  final ChangeWorkoutSetWeightUseCase _changeWeight;
  final ChangeWorkoutSetRepetitionsUseCase _changeRepetitions;
  Timer? _ticker;
  Workout? _workout;
  String? _lastRecordedSetId;
  String? _editingSetId;
  var _isMutating = false;

  WorkoutPresentationViewState get _current => state as WorkoutPresentationViewState;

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
    final result = await _getWorkout.execute(_current.params.workoutId);
    if (isClosed) return;
    result.fold(
      (failure) {
        if (showFailure) _showFailure(failure.cause, failure.displayableError());
      },
      (workout) {
        _workout = workout;
        emit(_current.copyWith(workout: workout));
        if (restoreProgress) {
          final resume = _progress.resume;
          if (resume != null) {
            emit(
              _current.copyWith(
                exerciseIndex: resume.exerciseIndex,
                setIndex: resume.setIndex,
                seconds: 0,
                weightKg: resume.weightKg,
                repetitions: resume.repetitions,
                phase: WorkoutPhase.set,
                isCollapsed: false,
              ),
            );
          }
        }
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
      weightKg: _changeWeight.execute(
        currentWeightKg: _current.weightKg,
        delta: delta,
      ),
    ),
  );

  void changeRepetitions(int delta) => emit(
    _current.copyWith(
      repetitions: _changeRepetitions.execute(
        currentRepetitions: _current.repetitions,
        delta: delta,
      ),
    ),
  );

  void collapseSheet() => emit(_current.copyWith(isCollapsed: true));

  void expandSheet() => emit(_current.copyWith(isCollapsed: false));

  void openExerciseList() => emit(_current.copyWith(isExerciseListOpen: true));

  void closeExerciseList() => emit(_current.copyWith(isExerciseListOpen: false));

  void selectExercise(int index) {
    if (_isMutating || (_workout == null && _current.params.workoutId.isNotEmpty) ||
        index < 0 || index >= _current.params.exercises.length) return;
    if (index == _current.exerciseIndex) {
      closeExerciseList();
      return;
    }
    final resume = _resumeExercise(index);
    if (resume == null) return;
    _openExercise(index, resume);
  }

  WorkoutResumeProgress? _resumeExercise(int index) => _resolveProgress.execute(
    exercises: [_current.params.exercises[index]],
    workout: _workout,
    exerciseIndex: 0,
    setIndex: 0,
  ).resume;

  void _openExercise(int index, WorkoutResumeProgress resume) {
    _lastRecordedSetId = null;
    _editingSetId = null;
    emit(_current.copyWith(
      exerciseIndex: index,
      setIndex: resume.setIndex,
      seconds: 0,
      weightKg: resume.weightKg,
      repetitions: resume.repetitions,
      phase: WorkoutPhase.set,
      isCollapsed: false,
      isExerciseListOpen: false,
    ));
  }

  Future<void> logSet() async {
    if (_current.phase != WorkoutPhase.set || _isMutating) return;
    if (_current.params.workoutId.isEmpty) {
      _showRest();
      return;
    }

    _isMutating = true;
    final progress = _progress;
    final plannedSet = progress.set;
    final exercise = progress.exercise;
    if (plannedSet == null || exercise == null) {
      _isMutating = false;
      return;
    }
    final result = await _logSet.execute(
      workoutId: _current.params.workoutId,
      exercise: exercise,
      set: plannedSet,
      executionId: progress.execution?.id,
      editingSetId: _editingSetId,
      repetitions: _current.repetitions,
      weightKg: _current.weightKg,
    );
    if (isClosed) {
      _isMutating = false;
      return;
    }
    final failure = result.fold((failure) => failure, (_) => null);
    if (failure != null) {
      if (progress.execution == null) {
        await _loadWorkout(showFailure: false);
      }
      _isMutating = false;
      if (!isClosed) _navigator.showError(failure.cause.displayableError());
      return;
    }
    await _loadWorkout(showFailure: false);
    _isMutating = false;
    if (isClosed) return;
    _lastRecordedSetId = _progress.recordedSet?.id;
    _editingSetId = null;
    _showRest();
  }

  Future<void> editLoggedSet() async {
    if (_isMutating) return;
    _editingSetId = _lastRecordedSetId ?? _progress.recordedSet?.id;
    emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 23));
  }

  Future<void> undoLoggedSet() async {
    final setId = _lastRecordedSetId ?? _progress.recordedSet?.id;
    if (_isMutating || setId == null || _current.params.workoutId.isEmpty) {
      emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 23));
      return;
    }
    _isMutating = true;
    final result = await _deleteSet.execute(
      workoutId: _current.params.workoutId,
      setId: setId,
    );
    _isMutating = false;
    if (isClosed) return;
    result.fold(
      (failure) => _showFailure(failure.cause, failure.displayableError()),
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
    if (_isMutating) return;
    if (_workout != null) {
      final count = _current.params.exercises.length;
      for (var offset = 1; offset < count; offset++) {
        final index = (_current.exerciseIndex + offset) % count;
        final resume = _resumeExercise(index);
        if (resume != null) {
          _openExercise(index, resume);
          return;
        }
      }
      await _finishWorkout();
      return;
    }
    final next = _resolveNextExercise.execute(
      exercises: _current.params.exercises,
      currentExerciseIndex: _current.exerciseIndex,
    );
    if (next == null) {
      await _finishWorkout();
      return;
    }
    _lastRecordedSetId = null;
    _editingSetId = null;
    emit(
      _current.copyWith(
        exerciseIndex: next.exerciseIndex,
        setIndex: 0,
        seconds: 0,
        weightKg: next.weightKg,
        repetitions: next.repetitions,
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
    final workoutResult = await _getWorkout.execute(_current.params.workoutId);
    if (isClosed) {
      _isMutating = false;
      return;
    }
    final workout = workoutResult.fold((failure) {
      _showFailure(failure.cause, failure.displayableError());
      return null;
    }, (workout) => workout);
    if (workout == null) {
      _isMutating = false;
      return;
    }
    _workout = workout;
    final result = await _finishWorkoutUseCase.execute(
      workout: workout,
    );
    _isMutating = false;
    if (isClosed) return;
    result.fold(
      (failure) => _showFailure(failure.cause, failure.displayableError()),
      (workout) => _navigator.openCompletedWorkout(workout.id),
    );
  }

  void _showRest() => emit(
    _current.copyWith(
      phase: WorkoutPhase.rest,
      seconds: 72,
      isCollapsed: false,
    ),
  );

  WorkoutProgress get _progress => _resolveProgress.execute(
    exercises: _current.params.exercises,
    workout: _workout,
    exerciseIndex: _current.exerciseIndex,
    setIndex: _current.setIndex,
  );

  void _showFailure(Object? cause, DisplayableError fallback) =>
      _navigator.showError(cause is WorkoutFailure ? cause.displayableError() : fallback);

  void navigateBack() => _navigator.closeWorkout();

  @override
  Future<void> close() async {
    _ticker?.cancel();
    await super.close();
  }
}
