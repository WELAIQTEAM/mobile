import 'package:fitai/features/workouts/presentation/delete_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_use_case.dart';
import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_set_use_case.dart';
import 'package:fitai/features/workouts/presentation/delete_workout_set_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_sheet.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/features/workouts/domain/use_cases/skip_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_execution_notes_use_case.dart';
import 'package:fitai/features/workouts/presentation/skip_workout_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/update_workout_execution_notes_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout/video/workout_settings_sheet.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercises_use_case.dart';
import 'package:fitai/features/catalog/presentation/catalog_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/presentation/add_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_next.dart';
import 'package:fitai/features/workouts/presentation/remove_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/update_rest_seconds_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'dart:async';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_rest_seconds_use_case.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/domain/use_cases/remove_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_next_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/presentation/get_workout_by_id_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/load_workout_overview_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout/workout_navigator.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';

class WorkoutViewModel extends AppCubit<WorkoutViewState> {
  WorkoutViewModel(
    super.initialState,
    this._navigator,
    this._getWorkout,
    this._resolveProgress,
    this._resolveNextExercise,
    this._videoCache,
    this._loadOverview,
    this._removePlannedExerciseUseCase,
    this._updateRestSecondsUseCase,
    this._getCatalogExercisesUseCase,
    this._addPlannedExerciseUseCase,
    this._journalHistory,
    this._skipExerciseUseCase,
    this._updateNotesUseCase,
    this._deleteSetUseCase,
    this._deleteWorkoutUseCase,
  );

  final _historyRequests = <String, Future<JournalHistory>>{};
  final _prefetched = <String>{};
  DateTime? _historyBefore;

  Future<JournalHistory> _loadHistory(String id) => _historyRequests.putIfAbsent(id, () async {
    try {
      final history = await _journalHistory.load(
        id,
        _current.params.workoutId,
        _historyBefore ??= _current.workout?.startedAt ?? DateTime.now(),
      );
      if (!isClosed) {
        emit(_current.copyWith(exerciseHistory: Map.unmodifiable({..._current.exerciseHistory, id: history})));
      }
      return history;
    } catch (_) {
      _historyRequests.remove(id);
      rethrow;
    }
  });

  void _prefetchHistory() {
    for (final item in _current.exercises) {
      if (_prefetched.add(item.exercise.id)) {
        // An optional history failure must not block logging. An explicit request can retry.
        _loadHistory(item.exercise.id).ignore();
      }
    }
  }

  final DeleteWorkoutUseCase _deleteWorkoutUseCase;
  final DeleteWorkoutSetUseCase _deleteSetUseCase;
  final JournalExerciseHistory _journalHistory;
  final SkipWorkoutExerciseUseCase _skipExerciseUseCase;
  final UpdateWorkoutExecutionNotesUseCase _updateNotesUseCase;
  final GetCatalogExercisesUseCase _getCatalogExercisesUseCase;
  final AddPlannedExerciseUseCase _addPlannedExerciseUseCase;
  final WorkoutNavigator _navigator;
  final GetWorkoutByIdUseCase _getWorkout;
  final ResolveWorkoutProgressUseCase _resolveProgress;
  final ResolveNextWorkoutExerciseUseCase _resolveNextExercise;
  final ExerciseVideoCache _videoCache;
  final LoadWorkoutOverviewUseCase _loadOverview;
  final RemovePlannedExerciseUseCase _removePlannedExerciseUseCase;
  final UpdateRestSecondsUseCase _updateRestSecondsUseCase;
  final _pendingSetWrites = <Future<void>>{};
  Future<void> trackSetWrite(Future<void> write) async {
    _pendingSetWrites.add(write);
    try {
      await write;
    } finally {
      _pendingSetWrites.remove(write);
    }
  }

  bool _leavePromptOpen = false;
  bool _waitingForZeroRestRefresh = false;
  Timer? _ticker;
  bool _finishWithSkipped = false;
  bool _isExerciseActionsOpen = false;
  int _workoutLoadVersion = 0;

  WorkoutPresentationViewState get _current => state as WorkoutPresentationViewState;

  // Exercise set models read and update the shared session state.
  WorkoutPresentationViewState get sessionState => _current;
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
    if (duration == null || isClosed || _current.isBusy || duration.inSeconds == exercise.planned.restSeconds) return;
    try {
      await _updateRestSecondsUseCase
          .execute(
            workoutId: _current.params.workoutId,
            plannedExerciseId: exerciseId,
            restSeconds: duration.inSeconds,
          )
          .doOn(
            fail: (failure) {
              if (!isClosed) _navigator.showError(failure.displayableError());
            },
            success: (workout) {
              if (isClosed) return;
              _workoutLoadVersion++;
              _applyWorkout(workout);
            },
          )
          .observeStatusChanges((result) {
            if (!isClosed) {
              emit(_current.copyWith(operationResult: result.mapResult<void>((_) {})));
            }
          });
    } catch (_) {
      if (!isClosed) _navigator.showError(const DisplayableError(message: 'Не удалось сохранить длительность отдыха.'));
    }
  }

  void updateSetInputs(Map<String, ({int? weight, int? repetitions})> inputs, {String? editedWeightId}) {
    if (isClosed) return;
    final old = _current.recalledMetrics[editedWeightId];
    emit(
      _current.copyWith(
        setInputs: Map.unmodifiable(inputs),
        recalledMetrics: old == null
            ? null
            : Map.unmodifiable({
                ..._current.recalledMetrics,
                editedWeightId!: (
                  weightKg: null,
                  durationSec: old.durationSec,
                  distanceM: old.distanceM,
                  revision: old.revision,
                ),
              }),
      ),
    );
  }

  void applyHistorySet(String setId, WorkoutHistorySet value) {
    if (isClosed) return;
    emit(
      _current.copyWith(
        setInputs: Map.unmodifiable({
          ..._current.setInputs,
          setId: (weight: value.weightKg?.round() ?? 0, repetitions: value.repetitions ?? 0),
        }),
        recalledMetrics: Map.unmodifiable({
          ..._current.recalledMetrics,
          setId: (
            weightKg: value.weightKg,
            durationSec: value.durationSec,
            distanceM: value.distanceM,
            revision: (_current.recalledMetrics[setId]?.revision ?? 0) + 1,
          ),
        }),
      ),
    );
  }

  Map<String, ({int? weight, int? repetitions})> _withSetDefaults(
    int exerciseIndex,
    int setIndex, {
    int? weight,
    int? repetitions,
  }) {
    if (exerciseIndex < 0 || exerciseIndex >= _current.exercises.length) return _current.setInputs;
    final sets = _current.exercises[exerciseIndex].planned.sessionSets;
    if (setIndex < 0 || setIndex >= sets.length) return _current.setInputs;
    final id = sets[setIndex].id;
    final existing = _current.setInputs[id];
    return Map.unmodifiable({
      ..._current.setInputs,
      id: (
        weight: existing?.weight ?? weight,
        repetitions: existing?.repetitions ?? repetitions,
      ),
    });
  }

  void updateExtraSetInputs(Map<String, List<({int id, int weight, int repetitions})>> inputs) {
    if (!isClosed) emit(_current.copyWith(extraSetInputs: Map.unmodifiable(inputs)));
  }

  void onSetRecorded(
    WorkoutSetInputTarget target, {
    required Map<String, ({int? weight, int? repetitions})> plannedInputs,
    required Map<String, List<({int id, int weight, int repetitions})>> extraInputs,
  }) {
    if (isClosed) return;
    switch (target) {
      case PlannedWorkoutSetInputTarget():
        if (_current.setInputs[target.setId] == plannedInputs[target.setId]) {
          final inputs = Map<String, ({int? weight, int? repetitions})>.of(_current.setInputs)..remove(target.setId);
          updateSetInputs(inputs);
        }
        final index = _current.exerciseIndex;
        if (index >= 0 && index < _current.exercises.length) {
          final exercise = _current.exercises[index].planned;
          final sets = exercise.sessionSets;
          if (exercise.id == target.exerciseId &&
              _current.setIndex >= 0 &&
              _current.setIndex < sets.length &&
              sets[_current.setIndex].id == target.setId &&
              _current.phase == WorkoutPhase.set) {
            _showRest();
          }
        }
      case ExtraWorkoutSetInputTarget():
        final original = extraInputs[target.exerciseId]?.where((set) => set.id == target.setId).firstOrNull;
        final current = _current.extraSetInputs[target.exerciseId];
        if (original != null && current != null && current.any((set) => set == original)) {
          final inputs = Map<String, List<({int id, int weight, int repetitions})>>.of(_current.extraSetInputs);
          final remaining = current.where((set) => set.id != target.setId).toList(growable: false);
          if (remaining.isEmpty) {
            inputs.remove(target.exerciseId);
          } else {
            inputs[target.exerciseId] = List.unmodifiable(remaining);
          }
          updateExtraSetInputs(inputs);
        }
    }
    unawaited(_refreshAfterSet());
  }

  Future<void> _refreshAfterSet() async {
    final skipRest = _current.phase == WorkoutPhase.rest && _current.showsRecordedSet && _current.seconds == 0;
    var reachedCompletion = false;
    if (skipRest) _waitingForZeroRestRefresh = true;
    try {
      if (await _loadWorkout() && !isClosed) {
        if ((_current.showsList || (_current.phase == WorkoutPhase.rest && _current.showsRecordedSet)) &&
            _current.exercises.isNotEmpty &&
            _progress.resume == null) {
          reachedCompletion = true;
          await _onAllSetsLogged();
        } else {
          _prefetchNextVideo();
        }
      }
    } catch (_) {
      if (!isClosed) {
        _navigator.showError(const DisplayableError(message: 'Не удалось обновить тренировку.'));
      }
    } finally {
      if (skipRest) {
        _waitingForZeroRestRefresh = false;
        if (!reachedCompletion &&
            !isClosed &&
            _current.phase == WorkoutPhase.rest &&
            _current.showsRecordedSet &&
            _current.seconds == 0) {
          await startNextSet();
        }
      }
    }
  }

  Future<bool> removeSetExecution(String setId, {String? plannedSetId}) async {
    final workout = _current.workout;
    if (isClosed || _current.isBusy || workout == null || workout.status != 'in_progress') return false;
    return _deleteSetUseCase
        .execute(workoutId: workout.id, setId: setId)
        .doOn(
          success: (_) {
            if (!isClosed) _onSetRemoved(setId, plannedSetId);
          },
          fail: (failure) {
            final error = failure.displayableError();
            if (!isClosed && !error.cancelled) _navigator.showError(error);
          },
        )
        .then((result) async {
          if (isClosed) return false;
          final failure = result.getFailure();
          if (failure == null) {
            await _loadWorkout();
            return true;
          }
          if (failure.type != DeleteWorkoutSetFailureType.unknown) {
            final loaded = await _loadWorkout(showFailure: false);
            if (!isClosed && (!loaded || _current.workout?.status != 'in_progress')) {
              _navigator.closeWorkout();
            }
          }
          return false;
        })
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(operationResult: result.mapResult<void>((_) {})));
        });
  }

  void _onSetRemoved(String executionId, String? plannedSetId) {
    _workoutLoadVersion++;
    emit(_current.copyWith(workout: _current.workout!.withoutSetExecution(executionId)));
    final selected = _current.exercises
        .elementAtOrNull(_current.exerciseIndex)
        ?.planned
        .sessionSets
        .elementAtOrNull(_current.setIndex);
    if (plannedSetId == null ||
        !_current.showsRecordedSet ||
        (selected?.id != plannedSetId && _current.phase != WorkoutPhase.set))
      return;
    emit(
      _current.copyWith(
        showsRecordedSet: false,
        canRetryFinish: false,
        phase: WorkoutPhase.set,
        seconds: 0,
        restDuration: 0,
      ),
    );
    _restoreProgress();
  }

  void showSetFailure(DisplayableError error) {
    if (!isClosed) _navigator.showError(error);
  }

  void _setOperationPending() {
    if (!isClosed) emit(_current.copyWith(operationResult: const FutureResult<void>.pending()));
  }

  void _finishOperation() {
    if (!isClosed) emit(_current.copyWith(operationResult: const FutureResult<void>.success(null)));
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
    var finishAfterLoad = false;
    try {
      final prefetched = _current.params.prefetchedWorkout;
      if (prefetched != null) {
        _applyWorkout(prefetched);
      }
      if ((prefetched != null || await _loadWorkout()) && !isClosed) {
        _restoreProgress();
        if (_current.workout?.status == 'finished') {
          _navigator.openCompletedWorkout(_current.workout!);
          return;
        }
        final hasSessionSets = _current.exercises.any((exercise) => exercise.planned.sessionSets.isNotEmpty);
        if (hasSessionSets && _progress.resume == null) {
          emit(_current.copyWith(phase: WorkoutPhase.rest, seconds: 0, showsRecordedSet: true));
          finishAfterLoad = true;
        }
      }
    } catch (_) {
      if (!isClosed) {
        _navigator.showError(const DisplayableError(message: 'Не удалось загрузить тренировку.'));
      }
    } finally {
      _finishOperation();
    }
    if (!isClosed) _prefetchNextVideo();
    if (finishAfterLoad && !isClosed) await _onAllSetsLogged();
  }

  Future<bool> _loadWorkout({
    bool showFailure = true,
  }) async {
    final loadVersion = ++_workoutLoadVersion;
    final result = await _getWorkout
        .execute(_current.params.workoutId)
        .doOn(
          fail: (failure) {
            if (!isClosed && loadVersion == _workoutLoadVersion && showFailure) {
              _navigator.showError(failure.displayableError());
            }
          },
          success: (workout) {
            if (isClosed || loadVersion != _workoutLoadVersion) return;
            _applyWorkout(workout);
          },
        );
    return result.isSuccess && loadVersion == _workoutLoadVersion && !isClosed;
  }

  void _restoreProgress() {
    final resume = _progress.resume;
    if (resume == null) return;
    emit(
      _current.copyWith(
        exerciseIndex: resume.exerciseIndex,
        setIndex: resume.setIndex,
        seconds: 0,
        setInputs: _withSetDefaults(
          resume.exerciseIndex,
          resume.setIndex,
          weight: resume.weightKg,
          repetitions: resume.repetitions,
        ),
        phase: WorkoutPhase.set,
      ),
    );
  }

  void _applyWorkout(Workout workout) {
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
    _prefetchHistory();
  }

  void _tick() {
    if (isClosed || _current.isBusy) return;
    if (_current.phase == WorkoutPhase.rest) {
      if (_current.canRetryFinish || _waitingForZeroRestRefresh) return;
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
    if (!isClosed) emit(_current.copyWith(showsList: false, isCollapsed: false));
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
        if (!isClosed) emit(_current.copyWith(soundEnabled: enabled));
      });
      if (isClosed || state.isBusy) return;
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
    final exerciseId = await _navigator.pickExercise(_catalogPage);
    if (exerciseId == null || isClosed || state.isBusy) return;
    await _addPlannedExerciseUseCase
        .execute(workoutId: _current.params.workoutId, exerciseId: exerciseId)
        .doOn(
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .doOnSuccessWait((_) async {
          if (!isClosed) await _loadWorkout();
        })
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(operationResult: result.mapResult<void>((_) {})));
        });
  }

  Future<List<CatalogExerciseSummary>?> _catalogPage(String query, int offset, int limit) async {
    final result = await _getCatalogExercisesUseCase
        .execute(query: query.isEmpty ? null : query, offset: offset, limit: limit)
        .doOn(
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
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
    final execution = state.workout?.executions.where((e) => e.plannedExerciseId == item.planned.id).firstOrNull;
    final note = execution?.notes ?? item.planned.notes ?? '';
    try {
      final action = directNote
          ? JournalExerciseAction.note
          : await _navigator.showJournalActions(
              item,
              label,
              hasNote: note.isNotEmpty,
              history: includeHistory ? state.exerciseHistory[item.exercise.id] : null,
              pendingHistory: includeHistory && !state.exerciseHistory.containsKey(item.exercise.id)
                  ? _loadHistory(item.exercise.id)
                  : null,
            );
      if (isClosed || state.isBusy || action == null) return;
      final currentIndex = state.exercises.indexWhere((e) => e.planned.id == item.planned.id);
      if (currentIndex < 0) return;
      switch (action) {
        case JournalExerciseAction.progress:
          await _navigator.openExerciseProgress(item);
        case JournalExerciseAction.delete:
          await _removeExercise(item.planned.id);
        case JournalExerciseAction.skip:
          await _skipExerciseUseCase
              .execute(workoutId: workoutId, plannedExerciseId: item.planned.id)
              .doOn(
                fail: (e) {
                  if (!isClosed) _navigator.showError(e.displayableError());
                },
              )
              .doOnSuccessWait((_) async {
                if (!isClosed) await _loadWorkout();
              })
              .observeStatusChanges((r) {
                if (!isClosed) emit(_current.copyWith(operationResult: r.mapResult<void>((_) {})));
              });
        case JournalExerciseAction.note:
          if (execution == null) {
            _navigator.showError(const DisplayableError(message: 'Record a set before editing the exercise note.'));
            return;
          }
          var initial = note;
          ExerciseSession? previous;
          if (execution.notes == null && initial.isEmpty) {
            try {
              final priorSessions = _loadHistory(item.exercise.id);
              previous = (await priorSessions).sessions.firstOrNull;
            } on DisplayableError {
              // A previous note is optional when the history request fails.
            }
            if (isClosed) return;
          }
          if (execution.notes == null && initial.isEmpty && previous != null) {
            final prior = await _getWorkout
                .execute(previous.id)
                .doOn(
                  fail: (e) {
                    if (!isClosed) _navigator.showError(e.displayableError());
                  },
                );
            if (isClosed || !prior.isSuccess) return;
            initial =
                prior
                    .getSuccess()
                    ?.executions
                    .where((e) => e.actualExerciseId == item.exercise.id)
                    .firstOrNull
                    ?.notes ??
                '';
          }
          final text = await _navigator.editExerciseNote(initial, item, label);
          if (isClosed || text == null || text == initial) return;
          await _saveJournalNote(execution.id, text);
      }
    } finally {
      _isExerciseActionsOpen = false;
    }
  }

  Future<void> _saveJournalNote(String executionId, String note) async {
    final workoutId = _current.params.workoutId;
    _setOperationPending();
    try {
      await _updateNotesUseCase
          .execute(workoutId: workoutId, executionId: executionId, notes: note.trim())
          .doOn(
            fail: (e) {
              if (!isClosed) _navigator.showError(e.displayableError());
            },
          );
      if (!isClosed) await _loadWorkout();
    } finally {
      _finishOperation();
    }
  }

  Future<void> showExerciseActions(int index, {String? label}) => _journalAction(index, label, includeHistory: true);

  Future<void> replaceExercise(int index) async {
    if (_current.isBusy || _current.workout == null || index < 0 || index >= _current.exercises.length) return;
    final item = _current.exercises[index];
    final updated = await _navigator.replaceExercise(
      WorkoutReplaceExerciseInitialParams(
        workoutId: _current.params.workoutId,
        exercise: item,
      ),
    );
    if (isClosed || updated == null) return;
    _workoutLoadVersion++;
    _applyWorkout(updated);
    _prefetchNextVideo();
  }

  Future<void> _removeExercise(String plannedExerciseId) async {
    if (_current.isBusy || _current.params.workoutId.isEmpty) return;
    _setOperationPending();
    try {
      final result = await _removePlannedExerciseUseCase
          .execute(
            workoutId: _current.params.workoutId,
            plannedExerciseId: plannedExerciseId,
          )
          .doOn(
            fail: (failure) {
              if (!isClosed) _navigator.showError(failure.displayableError());
            },
          );
      if (isClosed || !result.isSuccess) return;
      final currentId = _current.exercises[_current.exerciseIndex].planned.id;
      final exercises = _current.exercises.where((item) => item.planned.id != plannedExerciseId).toList();
      if (exercises.isEmpty) {
        _navigator.openWorkoutDetails(_current.params.workoutId);
        return;
      }
      final index = exercises.indexWhere((item) => item.planned.id == currentId);
      final nextIndex = index < 0 ? 0 : index;
      emit(
        _current.copyWith(
          params: WorkoutInitialParams(
            workoutId: _current.params.workoutId,
            workoutTitle: _current.params.workoutTitle,
            exercises: exercises,
          ),
          exerciseIndex: nextIndex,
          setIndex: index < 0 ? 0 : _current.setIndex,
          phase: index < 0 ? WorkoutPhase.set : _current.phase,
          seconds: index < 0 ? 0 : _current.seconds,
          showsRecordedSet: index < 0 ? false : _current.showsRecordedSet,
        ),
      );
      await _loadWorkout();
      if (!isClosed) _prefetchNextVideo();
    } finally {
      _finishOperation();
    }
  }

  Future<void> reorderExercises() async {
    if (_current.isBusy || _current.params.workoutId.isEmpty) return;
    final workout = await _navigator.reorderExercises(
      _current.params.workoutId,
      _current.exercises,
      workoutTitle: _current.params.workoutTitle,
    );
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
          weightKg: _current.params.exercises[index].planned.sessionSets.firstOrNull?.targetWeightKg?.round() ?? 0,
          repetitions: _current.params.exercises[index].planned.sessionSets.firstOrNull?.minReps ?? 0,
        );
    final resting = _current.phase == WorkoutPhase.rest;
    _openExercise(index, resume, preserveRest: resting);
  }

  WorkoutResumeProgress? _resumeExercise(int index, {String? justRecordedSetId}) => _resolveProgress
      .execute(
        exercises: [_current.params.exercises[index]],
        justRecordedSetId: justRecordedSetId,
        workout: _current.workout,
        exerciseIndex: 0,
        setIndex: 0,
      )
      .resume;

  void _openExercise(int index, WorkoutResumeProgress resume, {bool preserveRest = false}) {
    emit(
      _current.copyWith(
        exerciseIndex: index,
        setIndex: resume.setIndex,
        seconds: preserveRest ? _current.seconds : 0,
        setInputs: _withSetDefaults(index, resume.setIndex, weight: resume.weightKg, repetitions: resume.repetitions),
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

  void startRest() {
    if (_current.isBusy || _current.phase == WorkoutPhase.rest) return;
    emit(_current.copyWith(phase: WorkoutPhase.rest, seconds: 72, restDuration: 72, showsRecordedSet: false));
  }

  void addRestTime() => adjustRestTime(30);

  void adjustRestTime(int delta) {
    if (_current.phase != WorkoutPhase.rest ||
        _current.isBusy ||
        _current.canRetryFinish ||
        _waitingForZeroRestRefresh) {
      return;
    }
    final requested = _current.seconds + delta;
    final remaining = requested < 0 ? 0 : requested;
    emit(_current.copyWith(seconds: remaining, restDuration: _current.restDuration + remaining - _current.seconds));
    if (remaining == 0) unawaited(startNextSet());
  }

  WorkoutResumeProgress? _remainingSet() {
    final state = _current;
    final recordedId = state.showsRecordedSet
        ? state.exercises.elementAtOrNull(state.exerciseIndex)?.planned.sessionSets.elementAtOrNull(state.setIndex)?.id
        : null;
    final group = groupWorkoutExercises(state.exercises)
        .where(
          (g) =>
              g.number != null && state.exerciseIndex >= g.start && state.exerciseIndex < g.start + g.exercises.length,
        )
        .firstOrNull;
    if (recordedId != null && group != null) {
      WorkoutResumeProgress? earliest;
      for (var i = group.start; i < group.start + group.exercises.length; i++) {
        final resume = _resumeExercise(i, justRecordedSetId: recordedId);
        if (resume != null && (earliest == null || resume.setIndex < earliest.setIndex)) {
          earliest = WorkoutResumeProgress(
            exerciseIndex: i,
            setIndex: resume.setIndex,
            weightKg: resume.weightKg,
            repetitions: resume.repetitions,
          );
        }
      }
      if (earliest != null) return earliest;
    }
    for (var offset = 0; offset < state.exercises.length; offset++) {
      final i = (state.exerciseIndex + offset) % state.exercises.length;
      final resume = _resumeExercise(i, justRecordedSetId: recordedId);
      if (resume != null) {
        return WorkoutResumeProgress(
          exerciseIndex: i,
          setIndex: resume.setIndex,
          weightKg: resume.weightKg,
          repetitions: resume.repetitions,
        );
      }
    }
    return null;
  }

  WorkoutRestNext? get restNext => WorkoutRestNext.from(_current, nextAfterRest);

  WorkoutResumeProgress? get nextAfterRest {
    final state = _current;
    WorkoutResumeProgress? next;
    if (state.showsRecordedSet && state.workout != null) {
      next = _remainingSet();
    } else if (state.showsRecordedSet && state.isLastSet) {
      next = _resolveNextExercise.execute(exercises: state.exercises, currentExerciseIndex: state.exerciseIndex);
    } else {
      final setIndex = state.setIndex + (state.showsRecordedSet ? 1 : 0);
      final set = state.exercises.elementAtOrNull(state.exerciseIndex)?.planned.sessionSets.elementAtOrNull(setIndex);
      if (set != null) {
        next = WorkoutResumeProgress(
          exerciseIndex: state.exerciseIndex,
          setIndex: setIndex,
          weightKg: set.targetWeightKg?.round() ?? 0,
          repetitions: set.minReps ?? set.maxReps ?? 0,
        );
      }
    }
    return next;
  }

  Future<void> startNextSet() async {
    if (_current.isBusy || _waitingForZeroRestRefresh) return;
    if (!_current.showsRecordedSet) {
      emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 0));
      return;
    }
    if (_current.workout != null || _current.isLastSet) {
      await finishExercise(preserveRest: false);
      return;
    }
    emit(
      _current.copyWith(
        setIndex: _current.setIndex + 1,
        seconds: 0,
        phase: WorkoutPhase.set,
        showsRecordedSet: false,
      ),
    );
  }

  Future<void> finishExercise({bool preserveRest = true}) async {
    if (_current.isBusy) return;
    if (_current.workout != null) {
      final next = _remainingSet();
      if (next == null) {
        await _onAllSetsLogged();
        return;
      }
      _openExercise(
        next.exerciseIndex,
        next,
        preserveRest:
            next.exerciseIndex != _current.exerciseIndex && preserveRest && _current.phase == WorkoutPhase.rest,
      );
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
        exerciseIndex: next.exerciseIndex,
        setIndex: 0,
        seconds: preserveRest && _current.phase == WorkoutPhase.rest ? _current.seconds : 0,
        setInputs: _withSetDefaults(next.exerciseIndex, 0, weight: next.weightKg, repetitions: next.repetitions),
        phase: preserveRest && _current.phase == WorkoutPhase.rest ? WorkoutPhase.rest : WorkoutPhase.set,
        showsRecordedSet: false,
      ),
    );
    _prefetchNextVideo();
  }

  Future<void> _onAllSetsLogged() async {
    if (_current.showsList) {
      emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 0, restDuration: 0, showsRecordedSet: true));
      return;
    }
    await _finishWorkout();
  }

  Future<void> _finishWorkout({bool allowIncomplete = false}) async {
    if (_current.params.workoutId.isEmpty) {
      _navigator.closeWorkout();
      return;
    }
    if (_current.isBusy) return;
    _workoutLoadVersion++;
    final endedAt = DateTime.now();
    _finishWithSkipped = allowIncomplete;
    emit(_current.copyWith(canRetryFinish: false));
    _setOperationPending();
    var completed = false;
    try {
      await Future.wait(_pendingSetWrites.toList());
      if (isClosed) return;
      final workoutResult = await _getWorkout
          .execute(_current.params.workoutId)
          .doOn(
            fail: (failure) {
              if (!isClosed) _navigator.showError(failure.displayableError());
            },
            success: (workout) {
              if (!isClosed) emit(_current.copyWith(workout: workout));
            },
          );
      final workout = workoutResult.getSuccess();
      if (isClosed || workout == null) return;
      if (workout.status == 'finished') {
        completed = true;
        _navigator.openCompletedWorkout(workout);
        return;
      }
      final resume = _progress.resume;
      if (resume != null && !allowIncomplete) {
        completed = true;
        _openExercise(resume.exerciseIndex, resume);
        return;
      }
      if (allowIncomplete) {
        final skippedExercises = {
          for (final exercise in workout.executions)
            if (exercise.outcome == 'skipped') exercise.plannedExerciseId,
        };
        final logged = {
          for (final exercise in workout.executions)
            for (final set in exercise.sets) set.plannedSetId,
        };
        final remaining = workout.plan
            .where((exercise) => !skippedExercises.contains(exercise.id))
            .expand((exercise) => exercise.sets)
            .where((set) => !logged.contains(set.id))
            .length;
        if (remaining > 0) {
          final choice = await _navigator.confirmFinish(remaining);
          if (isClosed) return;
          if (choice != WorkoutPromptChoice.confirm) {
            completed = true;
            if (choice == WorkoutPromptChoice.discard) await _deleteWorkout();
            return;
          }
        }
        if (isClosed) return;
      }
      final result = await _navigator.openCompletion(
        WorkoutCompletionInitialParams(workout: workout, endedAt: endedAt),
      );
      if (isClosed) return;
      completed = true;
      if (result != null) {
        _navigator.openCompletedWorkout(
          result.workout,
          mode: result.destination == WorkoutCompletionDestination.review
              ? JournalDetailsMode.review
              : JournalDetailsMode.share,
        );
      } else {
        emit(
          _current.copyWith(
            phase: resume == null ? WorkoutPhase.set : _current.phase,
            seconds: resume == null ? 0 : _current.seconds,
            canRetryFinish: false,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) _navigator.showError(const DisplayableError(message: 'Не удалось завершить тренировку.'));
    } finally {
      if (!completed && !isClosed) emit(_current.copyWith(canRetryFinish: true));
      _finishOperation();
    }
  }

  Future<void> _deleteWorkout() async {
    await _deleteWorkoutUseCase
        .execute(workoutId: _current.params.workoutId)
        .doOn(
          success: (_) {
            if (!isClosed) _navigator.openHome();
          },
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        );
  }

  Future<void> retryFinish() => _finishWorkout(allowIncomplete: _finishWithSkipped);

  void _showRest() => emit(
    _current.copyWith(
      phase: WorkoutPhase.rest,
      showsRecordedSet: true,
      seconds: _current.exercises[_current.exerciseIndex].planned.restSeconds,
      restDuration: _current.exercises[_current.exerciseIndex].planned.restSeconds,
    ),
  );

  WorkoutProgress get _progress => _resolveProgress.execute(
    exercises: _current.params.exercises,
    workout: _current.workout,
    exerciseIndex: _current.exerciseIndex,
    setIndex: _current.setIndex,
  );

  Future<void> finishLoggedWorkout() => _finishWorkout();

  Future<void> finishFromMenu() async {
    if (!_current.isBusy) await _finishWorkout(allowIncomplete: true);
  }

  Future<void> returnToWorkoutDetails() async {
    if (_current.isBusy || _leavePromptOpen) return;
    _leavePromptOpen = true;
    try {
      final leave = await _navigator.confirmLeave(
        _current.elapsedLabel(),
        stream.map((state) => state.elapsedLabel()).distinct(),
      );
      if (isClosed || _current.isBusy) return;
      if (leave == WorkoutPromptChoice.confirm) _navigator.openWorkoutDetails(_current.params.workoutId);
      if (leave == WorkoutPromptChoice.discard) {
        _setOperationPending();
        try {
          await Future.wait(_pendingSetWrites.toList());
          if (!isClosed) await _deleteWorkout();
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
