import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercises_use_case.dart';
import 'package:fitai/features/catalog/presentation/catalog_failure_displayable_error.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_history.dart';
import 'package:fitai/features/workouts/domain/model/workout_finish_decision.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/model/workout_transition.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/finish_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_previous_exercise_note_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_exercise_history_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/prepare_workout_finish_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/remove_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_transition_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/skip_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_rest_seconds_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_execution_notes_use_case.dart';
import 'package:fitai/features/workouts/presentation/add_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/delete_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/delete_workout_set_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/finish_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/get_workout_by_id_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/load_workout_overview_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/remove_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/skip_workout_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/update_rest_seconds_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/update_workout_execution_notes_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_history_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_sheet.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_next.dart';
import 'package:fitai/features/workouts/workout/video/workout_settings_sheet.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_navigator.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';

class WorkoutViewModel extends AppCubit<WorkoutViewState> {
  WorkoutViewModel(
    super.initialState,
    this._navigator,
    this._getWorkoutUseCase,
    this._resolveProgressUseCase,
    this._resolveTransitionUseCase,
    this._videoCache,
    this._loadOverviewUseCase,
    this._removePlannedExerciseUseCase,
    this._updateRestSecondsUseCase,
    this._getCatalogExercisesUseCase,
    this._addPlannedExerciseUseCase,
    this._loadExerciseHistoryUseCase,
    this._loadPreviousNoteUseCase,
    this._skipExerciseUseCase,
    this._updateNotesUseCase,
    this._deleteSetUseCase,
    this._deleteWorkoutUseCase,
    this._prepareWorkoutFinishUseCase,
    this._finishWorkoutUseCase, [
    this._onLeaveActiveWorkout,
  ]);

  final WorkoutNavigator _navigator;
  final GetWorkoutByIdUseCase _getWorkoutUseCase;
  final ResolveWorkoutProgressUseCase _resolveProgressUseCase;
  final ResolveWorkoutTransitionUseCase _resolveTransitionUseCase;
  final ExerciseVideoCache _videoCache;
  final LoadWorkoutOverviewUseCase _loadOverviewUseCase;
  final RemovePlannedExerciseUseCase _removePlannedExerciseUseCase;
  final UpdateRestSecondsUseCase _updateRestSecondsUseCase;
  final GetCatalogExercisesUseCase _getCatalogExercisesUseCase;
  final AddPlannedExerciseUseCase _addPlannedExerciseUseCase;
  final LoadWorkoutExerciseHistoryUseCase _loadExerciseHistoryUseCase;
  final LoadPreviousExerciseNoteUseCase _loadPreviousNoteUseCase;
  final SkipWorkoutExerciseUseCase _skipExerciseUseCase;
  final UpdateWorkoutExecutionNotesUseCase _updateNotesUseCase;
  final DeleteWorkoutSetUseCase _deleteSetUseCase;
  final DeleteWorkoutUseCase _deleteWorkoutUseCase;
  final PrepareWorkoutFinishUseCase _prepareWorkoutFinishUseCase;
  final FinishWorkoutUseCase _finishWorkoutUseCase;
  final void Function(Workout)? _onLeaveActiveWorkout;

  final _historyRequests = <String, Future<JournalHistory>>{};
  final _prefetched = <String>{};
  final _pendingSetWrites = <Future<void>>{};
  DateTime? _historyBefore;
  bool _leavePromptOpen = false;
  Future<bool>? _zeroRestRefresh;
  Timer? _ticker;
  WorkoutFinishMode _finishMode = WorkoutFinishMode.requireComplete;
  bool _isExerciseActionsOpen = false;
  int _workoutLoadVersion = 0;

  WorkoutPresentationViewState get _current => state as WorkoutPresentationViewState;

  // Exercise set models read and update the shared session state.
  WorkoutPresentationViewState get sessionState => _current;

  bool get _canInteract => safeCall(state)?.isBusy == false;
  bool get _canAdvanceRest =>
      _canInteract && _current.phase == WorkoutPhase.rest && !_current.canRetryFinish && _zeroRestRefresh == null;

  Future<void> trackSetWrite(Future<void> write) async {
    _pendingSetWrites.add(write);
    try {
      await write;
    } finally {
      _pendingSetWrites.remove(write);
    }
  }

  Future<JournalHistory> _loadHistory(String id) => _historyRequests.putIfAbsent(id, () async {
    try {
      final result = await _loadExerciseHistoryUseCase
          .execute(
            id,
            _current.params.workoutId,
            _historyBefore ??= _current.workout?.startedAt ?? _current.now(),
          )
          .doOn(
            // An optional read must not block logging or poison the next explicit request.
            fail: (_) => _historyRequests.remove(id),
            success: (history) => safeEmit(
              _current.copyWith(exerciseHistory: Map.unmodifiable({..._current.exerciseHistory, id: history})),
            ),
          );
      return result.getSuccess() ?? (sessions: const <ExerciseSession>[], bestWorkoutId: null);
    } catch (_) {
      _historyRequests.remove(id);
      rethrow;
    }
  });

  void _prefetchHistory() {
    for (final item in _current.exercises) {
      if (_prefetched.add(item.exercise.id)) {
        _loadHistory(item.exercise.id).ignore();
      }
    }
  }

  Future<void> chooseRestDuration(int exerciseIndex) async {
    if (_current.isBusy || exerciseIndex < 0 || exerciseIndex >= _current.exercises.length) return;
    final exercise = _current.exercises[exerciseIndex];
    final exerciseId = exercise.planned.id;
    final duration = await _navigator.chooseRestDuration(
      RestDurationInitialParams(
        exerciseName: exercise.exercise.name,
        initialDuration: Duration(seconds: exercise.planned.restSeconds),
      ),
    );
    if (duration == null || !_canInteract || duration.inSeconds == exercise.planned.restSeconds) return;
    try {
      await _updateRestSecondsUseCase
          .execute(
            workoutId: _current.params.workoutId,
            plannedExerciseId: exerciseId,
            restSeconds: duration.inSeconds,
          )
          .doOn(
            fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
            success: (workout) => safeCall(this)?._applyUpdatedWorkout(workout),
          )
          .observeStatusChanges(_updateOperationStatus);
    } catch (_) {
      safeCall(_navigator)?.showError(const DisplayableError(message: 'Не удалось сохранить длительность отдыха.'));
    }
  }

  void updateDrafts(WorkoutSetDrafts drafts) {
    if (!identical(_current.drafts, drafts)) safeEmit(_current.copyWith(drafts: drafts));
  }

  void applyHistorySet(String setId, WorkoutSetDraft draft) {
    // Replace both editors when the user explicitly recalls a previous set.
    safeEmit(
      _current.copyWith(
        drafts: _current.drafts.withPlanned(setId, draft),
        recallVersions: Map.unmodifiable({
          ..._current.recallVersions,
          setId: (_current.recallVersions[setId] ?? 0) + 1,
        }),
      ),
    );
  }

  void onSetRecorded(WorkoutSetInputTarget target, WorkoutSetDraft? submitted) {
    if (safeCall(this) == null) return;
    updateDrafts(_current.drafts.recorded(target, submitted));
    if (_current.isRunning(target)) _showRest();
    unawaited(_refreshAfterSet(target));
  }

  bool get _recordedRestHasEnded =>
      _current.phase == WorkoutPhase.rest && _current.showsRecordedSet && _current.seconds == 0;

  WorkoutSessionMode get _sessionMode => _current.showsList ? WorkoutSessionMode.list : WorkoutSessionMode.video;

  Future<void> _refreshAfterSet(WorkoutSetInputTarget target) async {
    // Concurrent writes may refresh the same zero-length rest. Only its latest read can advance it.
    final refresh = _loadWorkout();
    _zeroRestRefresh = _recordedRestHasEnded ? refresh : null;
    var reachedCompletion = false;
    try {
      if (safeCall(await refresh) != true) return;
      final end = _resolveTransitionUseCase.afterRecording(
        exercises: _current.exercises,
        workout: _current.workout!,
        mode: _sessionMode,
        target: target,
        restingAfterSet: _current.phase == WorkoutPhase.rest && _current.showsRecordedSet,
      );
      if (end != null) {
        reachedCompletion = true;
        await _onPlanEnd(end);
      } else {
        _prefetchNextVideo();
      }
    } catch (_) {
      safeCall(_navigator)?.showError(const DisplayableError(message: 'Не удалось обновить тренировку.'));
    } finally {
      if (identical(_zeroRestRefresh, refresh)) {
        _zeroRestRefresh = null;
        if (!reachedCompletion && _recordedRestHasEnded) await safeCall(this)?.startNextSet();
      }
    }
  }

  Future<bool> removeSetExecution(String setId, {String? plannedSetId}) async {
    final workout = _current.workout;
    if (!_canInteract || workout == null || workout.status != 'in_progress') return false;
    return _deleteSet(workout.id, setId, plannedSetId).observeStatusChanges(_updateOperationStatus);
  }

  Future<bool> _deleteSet(String workoutId, String setId, String? plannedSetId) async {
    final result = await _deleteSetUseCase
        .execute(workoutId: workoutId, setId: setId)
        .doOn(
          success: (_) => safeCall(this)?._onSetRemoved(setId, plannedSetId),
          fail: (failure) {
            final error = failure.displayableError();
            if (!error.cancelled) safeCall(_navigator)?.showError(error);
          },
        );
    final activeResult = safeCall(result);
    if (activeResult == null) return false;
    final failure = activeResult.getFailure();
    if (failure == null) {
      await _loadWorkout();
      return true;
    }
    if (failure.type != DeleteWorkoutSetFailureType.unknown) {
      final loaded = await _loadWorkout(showFailure: false);
      if (!loaded || _current.workout?.status != 'in_progress') safeCall(_navigator)?.closeWorkout();
    }
    return false;
  }

  void _onSetRemoved(String executionId, String? plannedSetId) {
    _workoutLoadVersion++;
    final workout = _current.workout!.withoutSetExecution(executionId);
    final resume = _resolveTransitionUseCase.afterRemoval(
      exercises: _current.exercises,
      workout: workout,
      plannedSetId: plannedSetId,
      exerciseIndex: _current.exerciseIndex,
      setIndex: _current.setIndex,
      resting: _current.phase == WorkoutPhase.rest,
      recorded: _current.showsRecordedSet,
    );
    if (resume == null) {
      safeEmit(_current.copyWith(workout: workout));
      return;
    }
    _zeroRestRefresh = null;
    safeEmit(
      _current.copyWith(
        workout: workout,
        exerciseIndex: resume.exerciseIndex,
        setIndex: resume.setIndex,
        drafts: _current.drafts.withProgress(_current.exercises, resume),
        showsRecordedSet: false,
        canRetryFinish: false,
        phase: WorkoutPhase.set,
        seconds: 0,
        restDuration: 0,
      ),
    );
  }

  void showSetFailure(DisplayableError error) {
    if (!error.cancelled) safeCall(_navigator)?.showError(error);
  }

  void _updateOperationStatus<T>(FutureResult<T> status) =>
      safeEmit(_current.copyWith(operationResult: status.statusOnly));

  void _setOperationPending() {
    safeEmit(_current.copyWith(operationResult: const FutureResult<void>.pending()));
  }

  void _finishOperation() {
    safeEmit(_current.copyWith(operationResult: const FutureResult<void>.success(null)));
  }

  @override
  void onInit() {
    if (_current.params.prefetchedWorkout == null) _prefetchHistory();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    if (_current.params.workoutId.isNotEmpty) {
      _setOperationPending();
      unawaited(_initialize());
    } else {
      _prefetchNextVideo();
    }
  }

  Future<void> _initialize() async {
    WorkoutTransition? transition;
    try {
      final prefetched = _current.params.prefetchedWorkout;
      if (prefetched != null) {
        _applyWorkout(prefetched);
      } else if (safeCall(await _loadWorkout()) != true) {
        return;
      }
      if (_current.workout?.status == 'finished') {
        _navigator.openCompletedWorkout(_current.workout!);
        return;
      }
      transition = _resolveTransitionUseCase.fromSnapshot(
        exercises: _current.exercises,
        workout: _current.workout!,
        mode: _sessionMode,
      );
    } catch (_) {
      safeCall(_navigator)?.showError(const DisplayableError(message: 'Не удалось загрузить тренировку.'));
    } finally {
      _finishOperation();
    }
    if (transition != null) await safeCall(this)?._applyTransition(transition);
  }

  Future<bool> _loadWorkout({
    bool showFailure = true,
  }) async {
    final loadVersion = ++_workoutLoadVersion;
    bool current() => safeCall(_workoutLoadVersion) == loadVersion;
    final result = await _getWorkoutUseCase
        .execute(_current.params.workoutId)
        .doOn(
          fail: (failure) {
            if (showFailure && current()) {
              _navigator.showError(failure.displayableError());
            }
          },
          success: (workout) {
            if (current()) _applyWorkout(workout);
          },
        );
    return result.isSuccess && current();
  }

  void _applyUpdatedWorkout(Workout workout) {
    _workoutLoadVersion++;
    _applyWorkout(workout);
  }

  void _applyWorkout(Workout workout) {
    final content = _loadOverviewUseCase.contentFor(workout).getSuccess();
    emit(
      _current.copyWith(
        workout: workout,
        params: content == null
            ? null
            : WorkoutInitialParams(workoutId: workout.id, workoutTitle: workout.title, exercises: content.exercises),
      ),
    );
    _prefetchHistory();
  }

  void _applySessionContent(WorkoutOverviewContent content) {
    final workout = content.workout;
    if (workout.status == 'finished') {
      emit(_current.copyWith(workout: workout));
      return;
    }
    final selected = _current.exercises.elementAtOrNull(_current.exerciseIndex)?.planned;
    final index = content.exercises.indexWhere((item) => item.planned.id == selected?.id);
    final setId = selected?.sessionSets.elementAtOrNull(_current.setIndex)?.id;
    final setIndex = index < 0 ? -1 : content.exercises[index].planned.sessionSets.indexWhere((set) => set.id == setId);
    final keepSet = setIndex >= 0;
    emit(
      _current.copyWith(
        workout: workout,
        params: WorkoutInitialParams(workoutId: workout.id, workoutTitle: workout.title, exercises: content.exercises),
        exerciseIndex: index < 0 ? 0 : index,
        setIndex: keepSet ? setIndex : 0,
        phase: keepSet ? _current.phase : WorkoutPhase.set,
        seconds: keepSet ? _current.seconds : 0,
        showsRecordedSet: keepSet && _current.showsRecordedSet,
      ),
    );
  }

  void _tick() {
    if (!_canInteract) return;
    if (_current.phase == WorkoutPhase.rest) {
      if (!_canAdvanceRest) return;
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
        ),
      );
    }
  }

  Future<void> openExerciseVideo(int index) async {
    if (_current.isBusy ||
        (_current.workout == null && _current.params.workoutId.isNotEmpty) ||
        index < 0 ||
        index >= _current.exercises.length) {
      return;
    }
    await selectExercise(index);
    safeEmit(_current.copyWith(showsList: false, isCollapsed: false));
  }

  void showWorkoutList() => emit(_current.copyWith(showsList: true));

  void collapseSheet() => emit(_current.copyWith(isCollapsed: true));

  void expandSheet() => emit(_current.copyWith(isCollapsed: false));

  Future<void> showWorkoutSettings() async {
    final item = state.exercises.elementAtOrNull(state.exerciseIndex);
    if (item == null || _isExerciseActionsOpen || state.isBusy) return;
    _isExerciseActionsOpen = true;
    try {
      final action = await _navigator.showSettings(item.planned.restSeconds, state.soundEnabled, (enabled) {
        safeEmit(_current.copyWith(soundEnabled: enabled));
      });
      if (!_canInteract) return;
      switch (action) {
        case WorkoutSettingsAction.rest:
          await chooseRestDuration(state.exercises.indexWhere((e) => e.planned.id == item.planned.id));
        case WorkoutSettingsAction.addExercise:
          await _addExercise();
        case WorkoutSettingsAction.leave:
          await returnToWorkoutDetails();
          return;
        case null:
          return;
      }
    } finally {
      _isExerciseActionsOpen = false;
    }
  }

  Future<void> _addExercise() async {
    final exerciseId = safeCall(await _navigator.pickExercise(_catalogPage));
    if (exerciseId == null || state.isBusy) return;
    await _addPlannedExerciseUseCase
        .execute(workoutId: _current.params.workoutId, exerciseId: exerciseId)
        .doOn(
          fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
        )
        .doOnSuccessWait((_) async {
          await safeCall(this)?._loadWorkout();
        })
        .observeStatusChanges(_updateOperationStatus);
  }

  Future<List<CatalogExerciseSummary>?> _catalogPage(String query, int offset, int limit) async {
    final result = await _getCatalogExercisesUseCase
        .execute(query: query.isEmpty ? null : query, offset: offset, limit: limit)
        .doOn(
          fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
        );
    return result.getSuccess();
  }

  Future<void> showJournalExerciseActions(int index, String? label) => _journalAction(index, label);

  Future<void> editJournalExerciseNote(int index, String? label) => _journalAction(index, label, directNote: true);

  Future<void> _journalAction(int index, String? label, {bool directNote = false, bool includeHistory = false}) async {
    final item = state.exercises.elementAtOrNull(index);
    if (item == null || _isExerciseActionsOpen || state.isBusy) return;
    _isExerciseActionsOpen = true;
    final workoutId = _current.params.workoutId;
    final note = item.noteIn(state.workout);
    try {
      final action = directNote
          ? JournalExerciseAction.note
          : await _navigator.showJournalActions(
              item,
              label,
              hasNote: note.text?.isNotEmpty == true,
              history: includeHistory ? state.exerciseHistory[item.exercise.id] : null,
              pendingHistory: includeHistory && !state.exerciseHistory.containsKey(item.exercise.id)
                  ? _loadHistory(item.exercise.id)
                  : null,
            );
      if (!_canInteract || action == null) return;
      if (!state.exercises.any((entry) => entry.planned.id == item.planned.id)) return;
      switch (action) {
        case JournalExerciseAction.progress:
          await _navigator.openExerciseProgress(item);
        case JournalExerciseAction.delete:
          await _removeExercise(item.planned.id);
        case JournalExerciseAction.skip:
          await _skipExercise(workoutId, item.planned.id);
        case JournalExerciseAction.note:
          await _editExerciseNote(item, label, note.executionId, note.text);
      }
    } finally {
      _isExerciseActionsOpen = false;
    }
  }

  Future<void> _skipExercise(String workoutId, String plannedExerciseId) async {
    await _skipExerciseUseCase
        .execute(workoutId: workoutId, plannedExerciseId: plannedExerciseId)
        .doOn(fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()))
        .doOnSuccessWait((_) async {
          await safeCall(this)?._loadWorkout();
        })
        .observeStatusChanges(_updateOperationStatus);
  }

  Future<void> _editExerciseNote(
    WorkoutExercise item,
    String? label,
    String? executionId,
    String? note,
  ) async {
    if (executionId == null) {
      _navigator.showError(const DisplayableError(message: 'Record a set before editing the exercise note.'));
      return;
    }
    final initial = note ?? await _previousNote(item.exercise.id);
    if (initial == null) return;
    final text = await safeCall(_navigator)?.editExerciseNote(initial, item, label);
    if (text != null && text != initial) await safeCall(this)?._saveJournalNote(executionId, text);
  }

  Future<String?> _previousNote(String exerciseId) async {
    final history = await _loadHistory(exerciseId);
    final result = await safeCall(_loadPreviousNoteUseCase)
        ?.execute(exerciseId, history)
        .doOn(
          fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
        );
    return result?.getSuccess();
  }

  Future<void> _saveJournalNote(String executionId, String note) async {
    await _updateNotesUseCase
        .execute(workoutId: _current.params.workoutId, executionId: executionId, notes: note.trim())
        .doOn(fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()))
        .then((_) async {
          await safeCall(this)?._loadWorkout();
        })
        .observeStatusChanges(_updateOperationStatus);
  }

  Future<void> showExerciseActions(int index, {String? label}) => _journalAction(index, label, includeHistory: true);

  Future<void> replaceExercise(int index) async {
    if (_current.isBusy || _current.workout == null || index < 0 || index >= _current.exercises.length) return;
    final item = _current.exercises[index];
    final updated = safeCall(
      await _navigator.replaceExercise(
        WorkoutReplaceExerciseInitialParams(
          workoutId: _current.params.workoutId,
          exercise: item,
        ),
      ),
    );
    if (updated == null) return;
    _applyUpdatedWorkout(updated);
    _prefetchNextVideo();
  }

  Future<void> _removeExercise(String plannedExerciseId) async {
    if (_current.isBusy || _current.params.workoutId.isEmpty) return;
    await _removePlannedExerciseUseCase
        .execute(workoutId: _current.params.workoutId, plannedExerciseId: plannedExerciseId)
        .doOn(fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()))
        .doOnSuccessWait((_) async {
          await safeCall(this)?._onExerciseRemoved(plannedExerciseId);
        })
        .observeStatusChanges(_updateOperationStatus);
  }

  Future<void> _onExerciseRemoved(String plannedExerciseId) async {
    final exercises = _current.exercises.where((item) => item.planned.id != plannedExerciseId).toList();
    if (exercises.isEmpty) {
      _navigator.openWorkoutDetails(_current.params.workoutId);
      return;
    }
    final currentId = _current.exercises.elementAtOrNull(_current.exerciseIndex)?.planned.id;
    final index = exercises.indexWhere((item) => item.planned.id == currentId);
    final keepCurrent = index >= 0;
    emit(
      _current.copyWith(
        params: WorkoutInitialParams(
          workoutId: _current.params.workoutId,
          workoutTitle: _current.params.workoutTitle,
          exercises: exercises,
        ),
        exerciseIndex: keepCurrent ? index : 0,
        setIndex: keepCurrent ? _current.setIndex : 0,
        phase: keepCurrent ? _current.phase : WorkoutPhase.set,
        seconds: keepCurrent ? _current.seconds : 0,
        showsRecordedSet: keepCurrent && _current.showsRecordedSet,
      ),
    );
    await _loadWorkout();
    safeCall(this)?._prefetchNextVideo();
  }

  Future<void> reorderExercises() async {
    if (_current.isBusy || _current.params.workoutId.isEmpty) return;
    final workout = safeCall(
      await _navigator.reorderExercises(
        _current.params.workoutId,
        _current.exercises,
        workoutTitle: _current.params.workoutTitle,
      ),
    );
    if (workout == null) return;
    _loadOverviewUseCase.contentFor(workout).fold(
      (failure) => _navigator.showError(failure.displayableError()),
      (content) {
        _applySessionContent(content);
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
    final resume = _resolveProgressUseCase.selectExercise(
      exercises: _current.exercises,
      workout: _current.workout,
      exerciseIndex: index,
    );
    _openExercise(resume, preserveRest: _current.phase == WorkoutPhase.rest);
  }

  void _openExercise(WorkoutResumeProgress resume, {bool preserveRest = false}) {
    emit(
      _current.copyWith(
        exerciseIndex: resume.exerciseIndex,
        setIndex: resume.setIndex,
        seconds: preserveRest ? _current.seconds : 0,
        drafts: _current.drafts.withProgress(_current.exercises, resume),
        phase: preserveRest ? WorkoutPhase.rest : WorkoutPhase.set,
        isCollapsed: false,
        showsRecordedSet: false,
        canRetryFinish: false,
        isExerciseListOpen: false,
      ),
    );
    _prefetchNextVideo();
  }

  void _prefetchNextVideo() {
    final exercises = _current.params.exercises;
    final current = _current.exerciseIndex;
    final nextIndex = _resolveProgressUseCase.nextExerciseIndex(
      exercises: exercises,
      workout: _current.workout,
      exerciseIndex: current,
    );
    final url = nextIndex == null ? null : exercises[nextIndex].exercise.videoUrl;
    final uri = Uri.tryParse(url ?? '');
    _videoCache.prefetch(
      url != exercises.elementAtOrNull(current)?.exercise.videoUrl &&
              uri != null &&
              uri.hasAuthority &&
              ['http', 'https'].contains(uri.scheme)
          ? url
          : null,
    );
  }

  void adjustRestTime(int delta) {
    if (!_canAdvanceRest) return;
    final requested = _current.seconds + delta;
    final remaining = requested < 0 ? 0 : requested;
    emit(_current.copyWith(seconds: remaining, restDuration: _current.restDuration + remaining - _current.seconds));
    if (remaining == 0) unawaited(startNextSet());
  }

  WorkoutTransition get _afterRest => _resolveTransitionUseCase.afterRest(
    exercises: _current.exercises,
    workout: _current.workout,
    exerciseIndex: _current.exerciseIndex,
    setIndex: _current.setIndex,
    recorded: _current.showsRecordedSet,
    mode: _sessionMode,
  );

  WorkoutRestNext? get restNext => WorkoutRestNext.from(_current, nextAfterRest);

  WorkoutResumeProgress? get nextAfterRest => _afterRest.next;

  Future<void> startNextSet() async {
    if (!_canAdvanceRest) return;
    await _applyTransition(_afterRest);
  }

  Future<void> _applyTransition(WorkoutTransition transition) async {
    switch (transition) {
      case WorkoutContinueSelection():
        safeEmit(_current.copyWith(phase: WorkoutPhase.set, seconds: 0));
      case WorkoutAdvanceToSet(:final next):
        _openExercise(next);
      case WorkoutPlanEnd():
        await _onPlanEnd(transition);
    }
  }

  Future<void> _onPlanEnd(WorkoutPlanEnd end) async {
    switch (end) {
      case WorkoutPlanEnd.waitForFinish:
        safeEmit(_current.copyWith(phase: WorkoutPhase.set, seconds: 0, restDuration: 0, showsRecordedSet: true));
      case WorkoutPlanEnd.finishAutomatically:
        await _finishWorkout();
    }
  }

  Future<void> _finishWorkout({WorkoutFinishMode mode = WorkoutFinishMode.requireComplete}) async {
    if (_current.params.workoutId.isEmpty) {
      _navigator.closeWorkout();
      return;
    }
    if (!_canInteract) return;
    _finishMode = mode;
    _workoutLoadVersion++;
    emit(_current.copyWith(canRetryFinish: false));
    try {
      await _tryFinish(mode, DateTime.now()).observeStatusChanges(_updateOperationStatus);
    } catch (_) {
      _finishFailed(const DisplayableError(message: 'Не удалось завершить тренировку.'));
    }
  }

  Future<void> _tryFinish(WorkoutFinishMode mode, DateTime endedAt) async {
    await Future.wait(_pendingSetWrites.toList());
    // Pending writes can start background refreshes. Only the final read may update the session.
    _workoutLoadVersion++;
    final result = await safeCall(_loadOverviewUseCase)
        ?.execute(_current.params.workoutId)
        .doOn(
          fail: (failure) => _finishFailed(failure.displayableError()),
        );
    final content = safeCall(result)?.getSuccess();
    if (content == null) return;

    final decision = _prepareWorkoutFinishUseCase.execute(content: content, mode: mode);
    _applySessionContent(content);
    final WorkoutReadyToFinish ready;
    switch (decision) {
      case WorkoutHasRemainingSets(:final resume):
        _openExercise(resume);
        return;
      case WorkoutNeedsConfirmation(:final unloggedSetCount, :final plan):
        final choice = await _navigator.confirmFinish(unloggedSetCount);
        if (choice == WorkoutPromptChoice.discard) await safeCall(this)?._deleteWorkout();
        if (choice != WorkoutPromptChoice.confirm) return;
        ready = plan;
      case WorkoutReadyToFinish():
        ready = decision;
    }

    await safeCall(_finishWorkoutUseCase)
        ?.execute(ready)
        .doOn(
          fail: (failure) => _finishFailed(failure.displayableError()),
          success: (workout) => safeCall(_navigator)?.openCompletion(
            WorkoutCompletionInitialParams(workout: workout, endedAt: workout.finishedAt ?? endedAt),
          ),
        );
  }

  void _finishFailed(DisplayableError error) {
    safeEmit(_current.copyWith(canRetryFinish: true));
    safeCall(_navigator)?.showError(error);
  }

  Future<void> _deleteWorkout() async {
    await _deleteWorkoutUseCase
        .execute(workoutId: _current.params.workoutId)
        .doOn(
          success: (_) => safeCall(_navigator)?.openHome(),
          fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
        );
  }

  Future<void> retryFinish() => _finishWorkout(mode: _finishMode);

  void _showRest() => emit(
    _current.copyWith(
      phase: WorkoutPhase.rest,
      showsRecordedSet: true,
      seconds: _current.exercises[_current.exerciseIndex].planned.restSeconds,
      restDuration: _current.exercises[_current.exerciseIndex].planned.restSeconds,
    ),
  );

  Future<void> finishLoggedWorkout() => _finishWorkout();

  Future<void> finishFromMenu() => _finishWorkout(mode: WorkoutFinishMode.allowIncomplete);

  Future<void> returnToWorkoutDetails() async {
    if (_current.isBusy || _leavePromptOpen) return;
    _leavePromptOpen = true;
    try {
      final leave = await _navigator.confirmLeave(
        _current.elapsedLabel(),
        stream.map((state) => state.elapsedLabel()).distinct(),
      );
      if (!_canInteract) return;
      if (leave == WorkoutPromptChoice.confirm) {
        if (_current.workout case final workout? when workout.status == 'in_progress') {
          _onLeaveActiveWorkout?.call(workout);
        }
        _navigator.openWorkoutDetails(_current.params.workoutId);
      }
      if (leave == WorkoutPromptChoice.discard) {
        _setOperationPending();
        try {
          await Future.wait(_pendingSetWrites.toList());
          await safeCall(this)?._deleteWorkout();
        } finally {
          _finishOperation();
        }
      }
    } finally {
      _leavePromptOpen = false;
    }
  }

  @override
  FutureOr<void> onClose() {
    _ticker?.cancel();
    _videoCache.prefetch(null);
    return super.onClose();
  }
}
