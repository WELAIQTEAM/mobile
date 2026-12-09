import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercises_use_case.dart';
import 'package:fitai/features/catalog/presentation/catalog_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/presentation/add_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/remove_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/reorder_workout_exercises_failure_displayable_error.dart';
import 'dart:async';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_navigator.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/presentation/load_workout_overview_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/start_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:fitai/features/workouts/domain/use_cases/remove_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';

import 'package:fitai/features/workouts/domain/model/workout_template.dart';

class WorkoutOverviewViewModel extends AppCubit<WorkoutOverviewViewState> {
  WorkoutOverviewViewModel(
    super.initialState,
    this._params,
    this._navigator,
    this._loadOverview,
    this._startWorkout,
    this._watchSync,
    this._videoWarmup,
    this._reorderExercises,
    this._removePlannedExerciseUseCase,
    this._getCatalogExercisesUseCase,
    this._addPlannedExerciseUseCase, [
    this._home,
  ]);

  final HomeReads? _home;
  final WorkoutOverviewInitialParams _params;
  final WorkoutOverviewNavigator _navigator;
  final LoadWorkoutOverviewUseCase _loadOverview;
  final StartWorkoutUseCase _startWorkout;
  final WatchSync _watchSync;
  final ExerciseVideoWarmup _videoWarmup;
  final ReorderWorkoutExercisesUseCase _reorderExercises;
  final RemovePlannedExerciseUseCase _removePlannedExerciseUseCase;
  final GetCatalogExercisesUseCase _getCatalogExercisesUseCase;
  final AddPlannedExerciseUseCase _addPlannedExerciseUseCase;
  bool _openingCompleted = false;
  bool _pickerOpen = false;
  Timer? _orderDebounce;
  Future<Either<ReorderWorkoutExercisesFailure, Workout>>? _orderRequest;
  WorkoutOverviewContent? _confirmedOrder;
  bool _orderPending = false;
  bool _orderReady = false;
  bool _orderFailed = false;
  bool _handingOffVideos = false;
  bool _isExerciseActionsOpen = false;

  WorkoutOverviewPresentationViewState get _current => state as WorkoutOverviewPresentationViewState;

  @override
  void onInit() {
    final workout = _params.workout;
    if (workout != null) {
      if (workout.status == 'finished') {
        scheduleMicrotask(() {
          if (!isClosed) _openIfCompleted(workout);
        });
        return;
      }
      final result = _loadOverview.contentFor(workout);
      final content = result.getSuccess();
      if (content != null) {
        emit(_current.copyWith(loadResult: FutureResult.success(result)));
        _warmVideos(workout, content.exercises);
        return;
      }
    }
    unawaited(load());
  }

  bool _openIfCompleted(Workout workout) {
    if (_openingCompleted) return true;
    if (workout.status != 'finished') return false;
    _openingCompleted = true;
    _orderDebounce?.cancel();
    _orderPending = false;
    _navigator.openCompletedWorkout(workout);
    return true;
  }

  Future<void> load({bool force = true, bool discardEdits = false}) async {
    if (_current.isStarting || !await _flushOrder()) return;
    final draft = _current.workout;
    if (!discardEdits && draft is WorkoutTemplate && (draft.replacements.isNotEmpty || draft.exerciseOrder != null)) {
      return;
    }
    final id = _params.templateId;
    final request = id == null
        ? _loadOverview.execute(_params.workoutId)
        : _loadOverview.preview(_params.programId!, id, _params.date ?? DateTime.now().toUtc(), force: force);
    await request
        .doOn(
          success: (content) {
            if (!isClosed && !_openIfCompleted(content.workout)) _warmVideos(content.workout, content.exercises);
          },
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed && !_openingCompleted) emit(_current.copyWith(loadResult: result));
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

  Future<void> addExercise() async {
    if (_pickerOpen || state.isAdding || state.isStarting || state.workout?.status == 'finished') return;
    _pickerOpen = true;
    try {
      if (!await _flushOrder() || isClosed) return;
      final id = await _navigator.pickExercise(_catalogPage);
      if (id == null || isClosed) return;
      final result = await _addPlannedExerciseUseCase
          .execute(workoutId: _params.workoutId, exerciseId: id)
          .doOn(
            fail: (failure) {
              if (!isClosed) _navigator.showError(failure.displayableError());
            },
          )
          .observeStatusChanges((status) {
            if (!isClosed) emit(_current.copyWith(addResult: status.mapResult<void>((_) {})));
          });
      if (!isClosed && result.isSuccess) await load();
    } finally {
      _pickerOpen = false;
    }
  }

  Future<void> reorderExercises() async {
    if (!await _flushOrder()) return;
    final workout = _current.workout;
    if (workout == null) return;
    final updated = await _navigator.reorder(workout, _current.exercises);
    if (updated == null || isClosed || _openIfCompleted(updated)) return;
    _loadOverview.contentFor(updated).fold(
      (failure) => _navigator.showError(failure.displayableError()),
      (content) {
        _warmVideos(content.workout, content.exercises);
        emit(_current.copyWith(loadResult: FutureResult.success(success(content)), clearStartResult: true));
      },
    );
  }

  Future<void> showExerciseActions(WorkoutExercise exercise, {int? supersetNumber}) async {
    if (_isExerciseActionsOpen || _current.isStarting) return;
    _isExerciseActionsOpen = true;
    try {
      final action = await _navigator.showExerciseActions(
        exercise,
        supersetNumber: supersetNumber,
        allowDelete: _params.templateId == null,
      );
      if (isClosed) return;
      if (action == WorkoutExerciseAction.reorder) {
        await reorderExercises();
      } else if (action == WorkoutExerciseAction.replace) {
        await replaceExercise(exercise.planned.id);
      } else if (action == WorkoutExerciseAction.delete) {
        await _removeExercise(exercise.planned.id);
      }
    } finally {
      _isExerciseActionsOpen = false;
    }
  }

  Future<void> replaceExercise(String plannedExerciseId) async {
    if (!await _flushOrder() || isClosed) return;
    final workout = _current.workout;
    final item = _current.exercises.where((entry) => entry.planned.id == plannedExerciseId).firstOrNull;
    if (item == null || workout == null) return;
    final updated = await _navigator.replaceExercise(
      WorkoutReplaceExerciseInitialParams(
        workoutId: workout.id,
        exercise: item,
        template: workout is WorkoutTemplate ? workout : null,
      ),
    );
    if (updated == null || isClosed || _openIfCompleted(updated)) return;
    _loadOverview.contentFor(updated).fold(
      (failure) => _navigator.showError(failure.displayableError()),
      (content) {
        _warmVideos(content.workout, content.exercises);
        emit(_current.copyWith(loadResult: FutureResult.success(success(content)), clearStartResult: true));
      },
    );
  }

  Future<void> _removeExercise(String plannedExerciseId) async {
    if (!await _flushOrder() || isClosed) return;
    final workout = _current.workout;
    if (workout == null) return;
    final result = await _removePlannedExerciseUseCase
        .execute(
          workoutId: workout.id,
          plannedExerciseId: plannedExerciseId,
        )
        .doOn(
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        );
    if (!isClosed && result.isSuccess) await load();
  }

  void swapSupersetExercises(String supersetId, int index) {
    final workout = _current.workout;
    final content = _current.loadResult.result?.getSuccess();
    if (workout == null || content == null || workout.status == 'finished' || _current.isStarting) return;
    final first = _current.exercises.indexWhere((item) => item.planned.supersetId == supersetId);
    final position = first + index;
    if (first < 0 ||
        index < 0 ||
        position + 1 >= _current.exercises.length ||
        _current.exercises[position].planned.supersetId != supersetId ||
        _current.exercises[position + 1].planned.supersetId != supersetId) {
      return;
    }
    final exercises = [..._current.exercises];
    final item = exercises[position];
    exercises[position] = exercises[position + 1];
    exercises[position + 1] = item;
    if (workout is WorkoutTemplate) {
      final updated = workout.withRows(exercises.map((e) => e.planned.id).toList());
      emit(_current.copyWith(loadResult: FutureResult.success(_loadOverview.contentFor(updated))));
      return;
    }
    _confirmedOrder ??= content;
    _orderPending = true;
    _orderReady = false;
    _orderFailed = false;
    emit(
      _current.copyWith(
        loadResult: FutureResult.success(
          success(WorkoutOverviewContent(workout: workout, exercises: List.unmodifiable(exercises))),
        ),
        isSavingOrder: true,
      ),
    );
    _orderDebounce?.cancel();
    _orderDebounce = Timer(const Duration(milliseconds: 300), () {
      _orderReady = true;
      unawaited(_saveOrder());
    });
  }

  Future<void> _saveOrder() async {
    if (_orderRequest != null || !_orderPending) return;
    final workout = _current.workout;
    if (workout == null) return;
    final ids = _current.exercises.map((item) => item.planned.id).toList(growable: false);
    _orderPending = false;
    _orderReady = false;
    final request = _reorderExercises.execute(workoutId: workout.id, plannedExerciseIds: ids);
    _orderRequest = request;
    final result = await request;
    _orderRequest = null;
    if (isClosed) return;
    result.fold(
      (failure) {
        _orderDebounce?.cancel();
        _orderPending = false;
        _orderFailed = true;
        final confirmed = _confirmedOrder;
        if (confirmed != null) {
          emit(_current.copyWith(loadResult: FutureResult.success(success(confirmed)), isSavingOrder: false));
        }
        _confirmedOrder = null;
        _navigator.showError(failure.displayableError());
      },
      (updated) {
        if (_openIfCompleted(updated)) return;
        _loadOverview
            .contentFor(updated)
            .fold(
              (failure) {
                _orderDebounce?.cancel();
                _orderPending = false;
                _orderFailed = true;
                final confirmed = _confirmedOrder;
                emit(
                  _current.copyWith(
                    loadResult: confirmed == null ? null : FutureResult.success(success(confirmed)),
                    isSavingOrder: false,
                  ),
                );
                _confirmedOrder = null;
                _navigator.showError(failure.displayableError());
              },
              (content) {
                _confirmedOrder = content;
                final displayed = _orderPending
                    ? WorkoutOverviewContent(workout: updated, exercises: _current.exercises)
                    : content;
                emit(
                  _current.copyWith(loadResult: FutureResult.success(success(displayed)), isSavingOrder: _orderPending),
                );
                if (!_orderPending) {
                  _confirmedOrder = null;
                  _warmVideos(content.workout, content.exercises);
                }
              },
            );
      },
    );
    if (_orderPending && _orderReady) unawaited(_saveOrder());
  }

  Future<bool> _flushOrder() async {
    _orderDebounce?.cancel();
    _orderReady = true;
    if (!_orderPending && _orderRequest == null) {
      _orderFailed = false;
      return true;
    }
    while (_orderPending || _orderRequest != null) {
      final request = _orderRequest;
      if (request != null) {
        await request;
      } else {
        await _saveOrder();
      }
      if (isClosed) return false;
      if (_orderFailed) {
        _orderFailed = false;
        return false;
      }
    }
    if (_orderFailed) {
      _orderFailed = false;
      return false;
    }
    return true;
  }

  Future<void> start() async {
    final workout = _current.workout;
    if (workout == null || _pickerOpen || _current.isStarting || _current.isSavingOrder) {
      return;
    }
    _warmVideos(workout, _current.exercises);
    await _startWorkout
        .execute(workout)
        .doOn(
          success: (startedWorkout) {
            if (startedWorkout.status == 'finished') {
              _home?.finished(startedWorkout);
            } else {
              _home?.started(startedWorkout);
            }
            if (!isClosed && !_openIfCompleted(startedWorkout)) {
              _loadOverview
                  .contentFor(startedWorkout)
                  .fold(
                    (failure) {
                      _videoWarmup.clear();
                      _navigator.showError(failure.displayableError());
                    },
                    (content) {
                      _handingOffVideos = true;
                      unawaited(_openWorkout(startedWorkout, content.exercises));
                    },
                  );
            }
          },
          fail: (failure) {
            _videoWarmup.clear();
            if (!isClosed) {
              final refresh = {
                StartWorkoutFailureType.invalidEdits,
                StartWorkoutFailureType.keyConflict,
                StartWorkoutFailureType.missingTemplate,
                StartWorkoutFailureType.programDate,
                StartWorkoutFailureType.programState,
              }.contains(failure.type);
              if (refresh) {
                _home?.invalidateTemplates(_params.programId);
                unawaited(_home?.load(DateTime.now(), force: true));
                _navigator.close();
              }
              _navigator.showError(failure.displayableError());
            }
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed && !_openingCompleted) emit(_current.copyWith(startResult: result));
        });
  }

  void openActiveWorkout() {
    final workout = _current.workout;
    if (workout != null && !_current.isSavingOrder) {
      _warmVideos(workout, _current.exercises);
      unawaited(_watchSync.startWorkout(workout));
      _handingOffVideos = true;
      unawaited(_openWorkout(workout, _current.exercises));
    }
  }

  Future<void> _openWorkout(Workout workout, List<WorkoutExercise> exercises) async {
    await _navigator.openWorkout(workout, exercises);
    if (isClosed) return;
    _handingOffVideos = false;
    emit(_current.copyWith(clearStartResult: true));
    await load(force: false, discardEdits: true);
  }

  void _warmVideos(Workout workout, List<WorkoutExercise> exercises) {
    if (workout.status == 'in_progress') {
      final resume = const ResolveWorkoutProgressUseCase()
          .execute(
            exercises: exercises,
            workout: workout,
            exerciseIndex: 0,
            setIndex: 0,
          )
          .resume;
      _videoWarmup.warm([if (resume != null) exercises[resume.exerciseIndex].exercise.videoUrl]);
      return;
    }
    _videoWarmup.warm(exercises.take(2).map((item) => item.exercise.videoUrl).toList());
  }

  Future<void> navigateBack() async {
    if (!await _flushOrder() || isClosed) return;
    _videoWarmup.clear();
    _navigator.close();
  }

  @override
  FutureOr<void> onClose() async {
    await _flushOrder();
    if (!_handingOffVideos) _videoWarmup.clear();
    await super.onClose();
  }
}
