import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/record_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/use_cases/activate_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/can_replace_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_repetitions_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_weight_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/complete_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/finish_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_next_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/restore_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/presentation/workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:fitai/features/workouts/workout/workout_navigator.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

class WorkoutViewModel extends AppCubit<WorkoutViewState> {
  WorkoutViewModel(
    super.initialState,
    this._navigator,
    this._getWorkout,
    this._completeSet,
    this._deleteSet,
    this._finishWorkoutUseCase,
    this._resolveProgress,
    this._resolveNextExercise,
    this._changeWeight,
    this._changeRepetitions,
    this._restoreProgress,
    this._activateWorkoutSet,
    this._videoCache,
    this._loadOverview,
    this._canReplaceExercise,
    this._recordSet,
  );

  final WorkoutNavigator _navigator;
  final GetWorkoutByIdUseCase _getWorkout;
  final CompleteWorkoutSetUseCase _completeSet;
  final DeleteWorkoutSetUseCase _deleteSet;
  final FinishWorkoutUseCase _finishWorkoutUseCase;
  final ResolveWorkoutProgressUseCase _resolveProgress;
  final ResolveNextWorkoutExerciseUseCase _resolveNextExercise;
  final ChangeWorkoutSetWeightUseCase _changeWeight;
  final ChangeWorkoutSetRepetitionsUseCase _changeRepetitions;
  final RestoreWorkoutProgressUseCase _restoreProgress;
  final ActivateWorkoutSetUseCase _activateWorkoutSet;
  final ExerciseVideoCache _videoCache;
  final LoadWorkoutOverviewUseCase _loadOverview;
  final CanReplaceWorkoutExerciseUseCase _canReplaceExercise;
  final RecordWorkoutSetUseCase _recordSet;
  int _nextExtraSetId = 0;
  Timer? _ticker;
  bool _canFinishAfterRestore = false;
  bool _isExitMenuOpen = false;
  bool _finishWithSkipped = false;
  bool _isExerciseActionsOpen = false;

  WorkoutPresentationViewState get _current => state as WorkoutPresentationViewState;

  void _setOperationPending() {
    if (!isClosed) emit(_current.copyWith(operationResult: const FutureResult<void>.pending()));
  }

  void _finishOperation() {
    if (!isClosed) emit(_current.copyWith(operationResult: const FutureResult<void>.success(null)));
  }

  @override
  void onInit() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    if (_current.params.workoutId.isNotEmpty) {
      _setOperationPending();
      unawaited(_initialize());
    } else {
      _prefetchNextVideo();
    }
  }

  Future<void> _initialize() async {
    var finishAfterRestore = false;
    try {
      if (await _loadWorkout(restoreProgress: true)) {
        if (!await _restoreDrafts() || isClosed) return;
        if (_current.workout?.status == 'finished') {
          _navigator.openCompletedWorkout(_current.workout!.id);
          return;
        }
        final hasWorkingSets = _current.exercises.any((exercise) => exercise.planned.workingSets.isNotEmpty);
        if (_canFinishAfterRestore && hasWorkingSets && _progress.resume == null) {
          emit(_current.copyWith(phase: WorkoutPhase.rest, seconds: 0, showsRecordedSet: true));
          finishAfterRestore = true;
        } else {
          await _activateSet();
        }
      }
    } catch (_) {
      _showDraftError();
    } finally {
      _finishOperation();
    }
    if (!isClosed) _prefetchNextVideo();
    if (finishAfterRestore && !isClosed) await _finishWorkout();
  }

  Future<bool> _loadWorkout({
    bool showFailure = true,
    bool restoreProgress = false,
  }) async {
    final result = await _getWorkout
        .execute(_current.params.workoutId)
        .doOn(
          fail: (failure) {
            if (!isClosed && showFailure) _showFailure(failure.cause, failure.displayableError());
          },
          success: (workout) {
            _loadOverview
                .contentFor(workout)
                .fold(
                  (_) => emit(_current.copyWith(workout: workout)),
                  (content) => emit(
                    _current.copyWith(
                      workout: workout,
                      params: WorkoutInitialParams(
                        workoutId: workout.id,
                        workoutTitle: workout.title,
                        exercises: content.exercises,
                      ),
                    ),
                  ),
                );
            if (!restoreProgress) return;
            final resume = _progress.resume;
            if (resume == null) return;
            emit(
              _current.copyWith(
                exerciseIndex: resume.exerciseIndex,
                setIndex: resume.setIndex,
                seconds: 0,
                weightKg: resume.weightKg,
                repetitions: resume.repetitions,
                phase: WorkoutPhase.set,
                isCollapsed: true,
              ),
            );
          },
        );
    return result.isSuccess;
  }

  Future<bool> _restoreDrafts() async {
    final result = await _restoreProgress
        .execute(_current.workout!, _current.params.exercises)
        .doOn(
          fail: (_) => _showDraftError(),
          success: (restored) {
            _canFinishAfterRestore = !restored.hasConflict && restored.resume == null;
            if (restored.hasConflict) {
              _showDraftError('Сет уже есть на сервере, но его данные отличаются от черновика. Проверьте тренировку.');
            }
            final resume = restored.resume;
            if (resume == null) return;
            emit(
              _current.copyWith(
                exerciseIndex: resume.exerciseIndex,
                setIndex: resume.setIndex,
                weightKg: resume.weightKg,
                repetitions: resume.repetitions,
                phase: WorkoutPhase.set,
              ),
            );
          },
        );
    return result.isSuccess;
  }

  Future<void> _activateSet() async {
    emit(_current.copyWith(activeDraft: null));
    if (_current.editingSetId != null) return;
    await _activateWorkoutSet
        .execute(_current.params.workoutId, _progress)
        .doOn(
          fail: (_) => _showDraftError(),
          success: (draft) {
            if (draft == null) return;
            final elapsed =
                (((draft.finishedAtMs ?? DateTime.now().millisecondsSinceEpoch) - draft.startedAtMs) ~/ 1000).clamp(
                  0,
                  9999999,
                );
            emit(
              _current.copyWith(
                activeDraft: draft,
                seconds: elapsed,
                weightKg: draft.weightKg,
                repetitions: draft.repetitions,
              ),
            );
          },
        );
  }

  void _showDraftError([String message = 'Не удалось сохранить или восстановить данные подхода.']) {
    if (!isClosed) _navigator.showError(DisplayableError(message: message));
  }

  void _tick() {
    if (isClosed || _isExitMenuOpen) return;
    if (_current.phase == WorkoutPhase.rest) {
      if (_current.canRetryFinish) return;
      if (_current.seconds <= 1) {
        unawaited(startNextSet());
      } else {
        emit(_current.copyWith(seconds: _current.seconds - 1));
      }
    } else {
      final draft = _current.activeDraft;
      final seconds = draft == null
          ? _current.seconds + 1
          : (((draft.finishedAtMs ?? DateTime.now().millisecondsSinceEpoch) - draft.startedAtMs) ~/ 1000).clamp(
              0,
              9999999,
            );
      emit(
        _current.copyWith(
          seconds: seconds,
        ),
      );
    }
  }

  void changeWeight(int delta) {
    if (_current.isBusy || _current.activeDraft?.finishedAtMs != null) return;
    emit(
      _current.copyWith(
        weightKg: _changeWeight.execute(
          currentWeightKg: _current.weightKg,
          delta: delta,
        ),
      ),
    );
  }

  void changeRepetitions(int delta) {
    if (_current.isBusy || _current.activeDraft?.finishedAtMs != null) return;
    emit(
      _current.copyWith(
        repetitions: _changeRepetitions.execute(
          currentRepetitions: _current.repetitions,
          delta: delta,
        ),
      ),
    );
  }

  void setWeight(int value) {
    if (!_current.isBusy && _current.activeDraft?.finishedAtMs == null) {
      emit(_current.copyWith(weightKg: value.clamp(0, 9999)));
    }
  }

  void setRepetitions(int value) {
    if (!_current.isBusy && _current.activeDraft?.finishedAtMs == null) {
      emit(_current.copyWith(repetitions: value.clamp(0, 9999)));
    }
  }

  void changeSetInput(int exerciseIndex, int setIndex, {int? weight, int? repetitions}) {
    if (_current.isBusy || exerciseIndex < 0 || exerciseIndex >= _current.exercises.length) return;
    final sets = _current.exercises[exerciseIndex].planned.workingSets;
    if (setIndex < 0 || setIndex >= sets.length) return;
    final id = sets[setIndex].id;
    final previous = _current.setInputs[id];
    final inputs = Map<String, ({int? weight, int? repetitions})>.of(_current.setInputs);
    inputs[id] = (
      weight: weight?.clamp(0, 9999) ?? previous?.weight,
      repetitions: repetitions?.clamp(0, 9999) ?? previous?.repetitions,
    );
    final currentSet = exerciseIndex == _current.exerciseIndex && setIndex == _current.setIndex;
    emit(
      _current.copyWith(
        setInputs: Map.unmodifiable(inputs),
        weightKg: currentSet ? weight?.clamp(0, 9999) : null,
        repetitions: currentSet ? repetitions?.clamp(0, 9999) : null,
      ),
    );
  }

  Future<void> logSelectedSet(int exerciseIndex, int setIndex) async {
    if (_current.isBusy || _current.workout == null || _current.workout?.status == 'finished') return;
    if (exerciseIndex < 0 || exerciseIndex >= _current.exercises.length) return;
    final sets = _current.exercises[exerciseIndex].planned.workingSets;
    if (setIndex < 0 || setIndex >= sets.length) return;
    final progress = _resolveProgress.execute(
      exercises: _current.exercises,
      workout: _current.workout,
      exerciseIndex: exerciseIndex,
      setIndex: setIndex,
    );
    if (progress.recordedSet != null) return;
    final isCurrent = exerciseIndex == _current.exerciseIndex && setIndex == _current.setIndex;
    final input = _current.setInputs[sets[setIndex].id];
    final weight = input?.weight ?? (isCurrent ? _current.weightKg : sets[setIndex].targetWeightKg?.round() ?? 0);
    final repetitions = input?.repetitions ?? (isCurrent ? _current.repetitions : sets[setIndex].minReps ?? 0);
    _setOperationPending();
    try {
      final draftResult = isCurrent && _current.activeDraft != null
          ? null
          : await _activateWorkoutSet.execute(_current.params.workoutId, progress);
      if (draftResult != null && draftResult.isLeft()) {
        _showDraftError();
        return;
      }
      final draft = draftResult?.getOrElse(() => null) ?? (isCurrent ? _current.activeDraft : null);
      if (draft == null) {
        _showDraftError();
        return;
      }
      final result = await _completeSet.execute(
        workoutId: _current.params.workoutId,
        progress: progress,
        exercises: _current.exercises,
        exerciseIndex: exerciseIndex,
        setIndex: setIndex,
        activeDraft: draft,
        editingSetId: null,
        repetitions: repetitions,
        weightKg: weight,
      );
      if (isClosed) return;
      final failure = result.fold((failure) => failure, (_) => null);
      if (failure != null) {
        if (isCurrent) emit(_current.copyWith(activeDraft: failure.draft));
        if (failure.conflict) {
          _showDraftError('Сет уже есть на сервере, но его данные отличаются от черновика.');
        } else if (failure.cause is WorkoutFailure) {
          _showFailure(failure.cause, const DisplayableError(message: 'Не удалось записать подход.'));
        } else {
          _showDraftError();
        }
        return;
      }
      if (isCurrent) emit(_current.copyWith(activeDraft: null));
      if (!await _loadWorkout()) return;
      if (isCurrent && !isClosed) {
        _showRest();
      }
      _prefetchNextVideo();
    } catch (_) {
      _showDraftError();
    } finally {
      _finishOperation();
    }
  }

  void addExtraSet(int exerciseIndex) {
    // TODO: Discuss coordinating set changes across exercises in a superset.
    if (_current.isBusy || _current.workout?.status == 'finished' ||
        exerciseIndex < 0 || exerciseIndex >= _current.exercises.length) return;

    final selected = _current.exercises[exerciseIndex].planned;
    final supersetId = selected.supersetId;
    final inputs = Map<String, List<({int id, int weight, int repetitions})>>.of(_current.extraSetInputs);
    for (var index = 0; index < _current.exercises.length; index++) {
      final exercise = _current.exercises[index].planned;
      if (index != exerciseIndex &&
          (supersetId == null || supersetId.isEmpty || exercise.supersetId != supersetId)) {
        continue;
      }
      final last = exercise.workingSets.lastOrNull;
      final existing = inputs[exercise.id] ?? const [];
      final input = (
        id: _nextExtraSetId++,
        weight: existing.lastOrNull?.weight ??
            (index == _current.exerciseIndex ? _current.weightKg : last?.targetWeightKg?.round() ?? 0),
        repetitions: existing.lastOrNull?.repetitions ??
            (index == _current.exerciseIndex ? _current.repetitions : last?.minReps ?? 0),
      );
      inputs[exercise.id] = List.unmodifiable([...existing, input]);
    }
    emit(_current.copyWith(extraSetInputs: Map.unmodifiable(inputs)));
  }

  void changeExtraSetInput(String exerciseId, int id, {int? weight, int? repetitions}) {
    if (_current.isBusy) return;
    final inputs = _current.extraSetInputs[exerciseId];
    if (inputs == null) return;
    emit(_current.copyWith(extraSetInputs: Map.unmodifiable({
      ..._current.extraSetInputs,
      exerciseId: List.unmodifiable([
        for (final input in inputs)
          if (input.id == id)
            (id: input.id, weight: weight?.clamp(0, 9999) ?? input.weight,
              repetitions: repetitions?.clamp(0, 9999) ?? input.repetitions)
          else
            input,
      ]),
    })));
  }

  Future<void> logExtraSet(String exerciseId, int id) async {
    final input = _current.extraSetInputs[exerciseId]?.where((item) => item.id == id).firstOrNull;
    if (_current.isBusy || input == null || _current.workout?.status == 'finished') return;
    if (_current.workout == null) {
      _showDraftError('Не удалось загрузить тренировку. Запись подхода пока недоступна.');
      return;
    }
    _setOperationPending();
    try {
      final result = await _recordSet.execute(
        workoutId: _current.params.workoutId,
        plannedExerciseId: exerciseId,
        outcome: WorkoutSetOutcome.performed,
        kind: 'working',
        repetitions: input.repetitions,
        weightKg: input.weight,
      );
      if (isClosed) return;
      final failure = result.fold((failure) => failure, (_) => null);
      if (failure != null) {
        _showFailure(failure.cause, failure.displayableError());
        return;
      }
      final inputs = Map<String, List<({int id, int weight, int repetitions})>>.of(_current.extraSetInputs);
      final remaining = inputs[exerciseId]!.where((item) => item.id != id).toList(growable: false);
      if (remaining.isEmpty) {
        inputs.remove(exerciseId);
      } else {
        inputs[exerciseId] = List.unmodifiable(remaining);
      }
      emit(_current.copyWith(extraSetInputs: Map.unmodifiable(inputs)));
      await _loadWorkout();
    } catch (_) {
      _showDraftError('Не удалось записать подход.');
    } finally {
      _finishOperation();
    }
  }

  void collapseSheet() => emit(_current.copyWith(isCollapsed: true));

  void expandSheet() => emit(_current.copyWith(isCollapsed: false));

  bool canReplaceExercise(int index) =>
      index >= 0 &&
      index < _current.exercises.length &&
      _canReplaceExercise.execute(workout: _current.workout, exercise: _current.exercises[index]);

  Future<void> showExerciseActions(int index) async {
    if (_isExerciseActionsOpen || _current.isBusy || index < 0 || index >= _current.exercises.length) return;
    final item = _current.exercises[index];
    _isExerciseActionsOpen = true;
    try {
      final action = await _navigator.showExerciseActions(item, canReplace: canReplaceExercise(index));
      if (isClosed) return;
      if (action == WorkoutExerciseAction.reorder) {
        await reorderExercises();
      } else if (action == WorkoutExerciseAction.replace) {
        final currentIndex = _current.exercises.indexWhere((entry) => entry.planned.id == item.planned.id);
        if (currentIndex >= 0) await replaceExercise(currentIndex);
      }
    } finally {
      _isExerciseActionsOpen = false;
    }
  }

  Future<void> replaceExercise(int index) async {
    if (_current.isBusy || _current.workout == null || index < 0 || index >= _current.exercises.length) return;
    if (!canReplaceExercise(index)) return;
    final item = _current.exercises[index];
    final execution = _current.workout!.executions
        .where((entry) => entry.plannedExerciseId == item.planned.id)
        .firstOrNull;
    final replacement = await _navigator.replaceExercise(
      WorkoutReplaceExerciseInitialParams(
        workoutId: _current.params.workoutId,
        exercise: item,
        execution: execution,
      ),
    );
    if (isClosed || replacement == null) return;
    final exercises = [..._current.exercises];
    exercises[index] = WorkoutExercise(item.planned, replacement);
    emit(
      _current.copyWith(
        params: WorkoutInitialParams(
          workoutId: _current.params.workoutId,
          workoutTitle: _current.params.workoutTitle,
          exercises: exercises,
        ),
      ),
    );
    _setOperationPending();
    try {
      await _loadWorkout();
    } finally {
      _finishOperation();
    }
    if (!isClosed) _prefetchNextVideo();
  }

  Future<void> reorderExercises() async {
    if (_current.isBusy || _current.params.workoutId.isEmpty) return;
    final workout = await _navigator.reorderExercises(_current.params.workoutId, _current.exercises);
    if (isClosed || workout == null) return;
    _loadOverview.contentFor(workout).fold(
      (failure) => _navigator.showError(failure.displayableError()),
      (content) {
        final currentId = _current.exercises.isEmpty ? null : _current.exercises[_current.exerciseIndex].planned.id;
        final index = content.exercises.indexWhere((item) => item.planned.id == currentId);
        emit(
          _current.copyWith(
            workout: workout,
            params: WorkoutInitialParams(
              workoutId: workout.id,
              workoutTitle: workout.title,
              exercises: content.exercises,
            ),
            exerciseIndex: index < 0 ? 0 : index,
          ),
        );
        _prefetchNextVideo();
      },
    );
  }

  void openExerciseList() => emit(_current.copyWith(isExerciseListOpen: true));

  void closeExerciseList() => emit(_current.copyWith(isExerciseListOpen: false));

  Future<void> selectExercise(int index) async {
    if (_current.isBusy ||
        (_current.workout == null && _current.params.workoutId.isNotEmpty) ||
        index < 0 ||
        index >= _current.params.exercises.length) {
      return;
    }
    if (index == _current.exerciseIndex) {
      closeExerciseList();
      return;
    }
    final resume =
        _resumeExercise(index) ??
        WorkoutResumeProgress(
          exerciseIndex: index,
          setIndex: 0,
          weightKg: _current.params.exercises[index].planned.workingSets.firstOrNull?.targetWeightKg?.round() ?? 0,
          repetitions: _current.params.exercises[index].planned.workingSets.firstOrNull?.minReps ?? 0,
        );
    final resting = _current.phase == WorkoutPhase.rest;
    _openExercise(index, resume, preserveRest: resting);
    if (!resting && _resumeExercise(index) != null) await _activateSafely();
  }

  WorkoutResumeProgress? _resumeExercise(int index) => _resolveProgress
      .execute(
        exercises: [_current.params.exercises[index]],
        workout: _current.workout,
        exerciseIndex: 0,
        setIndex: 0,
      )
      .resume;

  void _openExercise(int index, WorkoutResumeProgress resume, {bool preserveRest = false}) {
    emit(
      _current.copyWith(
        activeDraft: null,
        lastRecordedSetId: null,
        editingSetId: null,
        lastStartedAtMs: null,
        lastFinishedAtMs: null,
        exerciseIndex: index,
        setIndex: resume.setIndex,
        seconds: preserveRest ? _current.seconds : 0,
        weightKg: resume.weightKg,
        repetitions: resume.repetitions,
        phase: preserveRest ? WorkoutPhase.rest : WorkoutPhase.set,
        showsRecordedSet: false,
        canRetryFinish: false,
        isCollapsed: true,
        isExerciseListOpen: false,
      ),
    );
    _prefetchNextVideo();
  }

  void _prefetchNextVideo() {
    final exercises = _current.params.exercises;
    final current = _current.exerciseIndex;
    int? nextIndex;
    if (_current.workout != null) {
      for (var offset = 1; offset < exercises.length; offset++) {
        final index = (current + offset) % exercises.length;
        if (_resumeExercise(index) != null) {
          nextIndex = index;
          break;
        }
      }
    } else {
      nextIndex = _resolveNextExercise.execute(exercises: exercises, currentExerciseIndex: current)?.exerciseIndex;
    }
    final url = nextIndex == null ? null : exercises[nextIndex].exercise.videoUrl;
    final uri = Uri.tryParse(url ?? '');
    _videoCache.prefetch(
      url != (exercises.isEmpty ? null : exercises[current].exercise.videoUrl) &&
              uri != null &&
              uri.hasAuthority &&
              ['http', 'https'].contains(uri.scheme)
          ? url
          : null,
    );
  }

  Future<void> _activateSafely() async {
    if (_current.isBusy) return;
    _setOperationPending();
    try {
      await _activateSet();
    } catch (_) {
      _showDraftError();
    } finally {
      _finishOperation();
    }
  }

  Future<void> logSet() async {
    if (_current.phase != WorkoutPhase.set || _current.isBusy) return;
    if (_current.params.workoutId.isEmpty) {
      _showRest();
      return;
    }

    _setOperationPending();
    try {
      if (_current.workout == null) {
        if (!await _loadWorkout(restoreProgress: true)) return;
        if (!await _restoreDrafts()) return;
      }
      if (_current.workout?.status == 'finished') {
        _showDraftError('Тренировка уже завершена.');
        return;
      }
      if (_current.editingSetId == null && _current.activeDraft == null) await _activateSet();
      if (isClosed) return;
      final progress = _progress;
      if (progress.set == null || progress.exercise == null) return;
      final result = await _completeSet
          .execute(
            workoutId: _current.params.workoutId,
            progress: progress,
            exercises: _current.params.exercises,
            exerciseIndex: _current.exerciseIndex,
            setIndex: _current.setIndex,
            activeDraft: _current.activeDraft,
            editingSetId: _current.editingSetId,
            repetitions: _current.repetitions,
            weightKg: _current.weightKg,
            lastStartedAtMs: _current.lastStartedAtMs,
            lastFinishedAtMs: _current.lastFinishedAtMs,
          )
          .doOn(
            fail: (failure) {
              emit(_current.copyWith(activeDraft: failure.draft));
              if (failure.conflict) {
                _showDraftError('Сет уже есть на сервере, но его данные отличаются от черновика.');
              } else if (failure.cause is WorkoutFailure) {
                _showFailure(failure.cause, const DisplayableError(message: 'Не удалось записать подход.'));
              } else {
                _showDraftError();
              }
            },
            success: (completed) {
              emit(
                _current.copyWith(
                  activeDraft: null,
                  lastStartedAtMs: completed.startedAtMs,
                  lastFinishedAtMs: completed.finishedAtMs,
                  lastRecordedSetId: completed.id,
                  editingSetId: null,
                  workout: completed.workout,
                ),
              );
            },
          );
      if (result.isFailure) return;
      if (result.getSuccess()?.workout == null) await _loadWorkout(showFailure: false);
      if (!isClosed) _prefetchNextVideo();
      if (!isClosed) _showRest();
    } catch (_) {
      _showDraftError();
    } finally {
      _finishOperation();
    }
  }

  Future<void> editLoggedSet() async {
    if (_current.isBusy) return;
    emit(
      _current.copyWith(
        editingSetId: _current.lastRecordedSetId ?? _progress.recordedSet?.id,
        activeDraft: null,
        phase: WorkoutPhase.set,
        seconds: 23,
      ),
    );
  }

  Future<void> undoLoggedSet() async {
    final setId = _current.lastRecordedSetId ?? _progress.recordedSet?.id;
    if (_current.isBusy) return;
    if (setId == null || _current.params.workoutId.isEmpty) {
      emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 23));
      return;
    }
    _setOperationPending();
    try {
      final result = await _deleteSet
          .execute(
            workoutId: _current.params.workoutId,
            setId: setId,
          )
          .doOn(
            fail: (failure) => _showFailure(failure.cause, failure.displayableError()),
            success: (_) => emit(
              _current.copyWith(
                lastRecordedSetId: null,
                editingSetId: null,
                phase: WorkoutPhase.set,
                seconds: 0,
              ),
            ),
          );
      if (result.isFailure) return;
      if (await _loadWorkout(showFailure: false) && !isClosed) await _activateSet();
    } catch (_) {
      _showDraftError();
    } finally {
      _finishOperation();
    }
  }

  void startRest() {
    if (_current.isBusy || _current.phase == WorkoutPhase.rest) return;
    emit(_current.copyWith(phase: WorkoutPhase.rest, seconds: 72, restDuration: 72, showsRecordedSet: false));
  }

  void addRestTime() => emit(_current.copyWith(seconds: _current.seconds + 30, restDuration: _current.restDuration + 30));

  Future<void> startNextSet() async {
    if (_current.isBusy) return;
    if (!_current.showsRecordedSet) {
      emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 0));
      await _activateSafely();
      return;
    }
    if (_current.workout != null || _current.isLastSet) {
      await finishExercise(preserveRest: false);
      return;
    }
    emit(
      _current.copyWith(
        lastRecordedSetId: null,
        editingSetId: null,
        lastStartedAtMs: null,
        lastFinishedAtMs: null,
        setIndex: _current.setIndex + 1,
        seconds: 0,
        phase: WorkoutPhase.set,
        showsRecordedSet: false,
        isCollapsed: false,
      ),
    );
    await _activateSafely();
  }

  Future<void> finishExercise({bool preserveRest = true}) async {
    if (_current.isBusy) return;
    if (_current.workout != null) {
      final currentResume = _resumeExercise(_current.exerciseIndex);
      if (currentResume != null) {
        _openExercise(_current.exerciseIndex, currentResume);
        await _activateSafely();
        return;
      }
      final count = _current.params.exercises.length;
      for (var offset = 1; offset < count; offset++) {
        final index = (_current.exerciseIndex + offset) % count;
        final resume = _resumeExercise(index);
        if (resume != null) {
          final resting = preserveRest && _current.phase == WorkoutPhase.rest;
          _openExercise(index, resume, preserveRest: resting);
          if (!resting) await _activateSafely();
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
    emit(
      _current.copyWith(
        lastRecordedSetId: null,
        editingSetId: null,
        lastStartedAtMs: null,
        lastFinishedAtMs: null,
        exerciseIndex: next.exerciseIndex,
        setIndex: 0,
        seconds: preserveRest && _current.phase == WorkoutPhase.rest ? _current.seconds : 0,
        weightKg: next.weightKg,
        repetitions: next.repetitions,
        phase: preserveRest && _current.phase == WorkoutPhase.rest ? WorkoutPhase.rest : WorkoutPhase.set,
        showsRecordedSet: false,
        isCollapsed: false,
      ),
    );
    _prefetchNextVideo();
  }

  Future<void> _finishWorkout({bool allowIncomplete = false}) async {
    // TODO: Discuss finishing a workout while a set operation is in flight.
    if (_current.params.workoutId.isEmpty) {
      _navigator.closeWorkout();
      return;
    }
    if (_current.isBusy) return;
    _finishWithSkipped = allowIncomplete;
    emit(_current.copyWith(canRetryFinish: false));
    _setOperationPending();
    var completed = false;
    WorkoutResumeProgress? resumeAfterCheck;
    try {
      final workoutResult = await _getWorkout
          .execute(_current.params.workoutId)
          .doOn(
            fail: (failure) => _showFailure(failure.cause, failure.displayableError()),
            success: (workout) => emit(_current.copyWith(workout: workout)),
          );
      final workout = workoutResult.getSuccess();
      if (workout == null) return;
      if (workout.status == 'finished') {
        completed = true;
        _navigator.openCompletedWorkout(workout.id);
        return;
      }
      final resume = _progress.resume;
      if (resume != null && !allowIncomplete) {
        completed = true;
        resumeAfterCheck = resume;
        _openExercise(resume.exerciseIndex, resume);
        return;
      }
      await _finishWorkoutUseCase
          .execute(workout: workout)
          .doOn(
            fail: (failure) => _showFailure(failure.cause, failure.displayableError()),
            success: (workout) {
              completed = true;
              _navigator.openCompletedWorkout(workout.id);
            },
          );
    } catch (_) {
      _showDraftError('Не удалось завершить тренировку.');
    } finally {
      if (!completed && !isClosed) emit(_current.copyWith(canRetryFinish: true));
      _finishOperation();
      if (resumeAfterCheck != null && !isClosed) await _activateSafely();
    }
  }

  Future<void> retryFinish() => _finishWorkout(allowIncomplete: _finishWithSkipped);

  void _showRest() => emit(
    _current.copyWith(
      phase: WorkoutPhase.rest,
      showsRecordedSet: true,
      seconds: 72,
      restDuration: 72,
      isCollapsed: true,
    ),
  );

  WorkoutProgress get _progress => _resolveProgress.execute(
    exercises: _current.params.exercises,
    workout: _current.workout,
    exerciseIndex: _current.exerciseIndex,
    setIndex: _current.setIndex,
  );

  void _showFailure(Object? cause, DisplayableError fallback) =>
      _navigator.showError(cause is WorkoutFailure ? cause.displayableError() : fallback);

  void openExitMenu() => _isExitMenuOpen = true;

  void dismissExitMenu() => _isExitMenuOpen = false;

  Future<void> finishFromMenu() async {
    _isExitMenuOpen = false;
    if (!_current.isBusy) await _finishWorkout(allowIncomplete: true);
  }

  void returnToWorkoutDetails() {
    _isExitMenuOpen = false;
    if (!_current.isBusy) _navigator.openWorkoutDetails(_current.params.workoutId);
  }

  @override
  FutureOr<void> onClose() {
    _ticker?.cancel();
    _videoCache.prefetch(null);
    return super.onClose();
  }
}
