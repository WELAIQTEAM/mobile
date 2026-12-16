import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercises_use_case.dart';
import 'package:fitai/features/catalog/presentation/catalog_failure_displayable_error.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/swap_superset_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/remove_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/swap_superset_exercises_use_case.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';
import 'package:fitai/features/workouts/presentation/add_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/features/workouts/presentation/load_workout_overview_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/remove_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/start_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/swap_superset_exercises_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_navigator.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';

class WorkoutOverviewViewModel extends AppCubit<WorkoutOverviewViewState> {
  WorkoutOverviewViewModel(
    super.initialState,
    this._params,
    this._navigator,
    this._loadOverviewUseCase,
    this._startWorkoutUseCase,
    this._watchSync,
    this._videoWarmup,
    this._swapSupersetExercisesUseCase,
    this._removePlannedExerciseUseCase,
    this._getCatalogExercisesUseCase,
    this._addPlannedExerciseUseCase, [
    this._home,
  ]);

  final HomeReads? _home;
  final WorkoutOverviewInitialParams _params;
  final WorkoutOverviewNavigator _navigator;
  final LoadWorkoutOverviewUseCase _loadOverviewUseCase;
  final StartWorkoutUseCase _startWorkoutUseCase;
  final WatchSync _watchSync;
  final ExerciseVideoWarmup _videoWarmup;
  final SwapSupersetExercisesUseCase _swapSupersetExercisesUseCase;
  final RemovePlannedExerciseUseCase _removePlannedExerciseUseCase;
  final GetCatalogExercisesUseCase _getCatalogExercisesUseCase;
  final AddPlannedExerciseUseCase _addPlannedExerciseUseCase;
  bool _openingCompleted = false;
  bool _pickerOpen = false;
  Timer? _orderDebounce;
  Future<bool>? _orderRequest;
  bool _closing = false;
  bool _leaving = false;
  bool _handingOffVideos = false;
  bool _isExerciseActionsOpen = false;

  WorkoutOverviewPresentationViewState get _current => state as WorkoutOverviewPresentationViewState;

  @override
  void onInit() {
    final workout = _params.workout;
    if (workout != null) {
      if (workout.status == 'finished') {
        scheduleMicrotask(() {
          safeCall(this)?._openIfCompleted(workout);
        });
        return;
      }
      final result = _loadOverviewUseCase.contentFor(workout);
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
    _navigator.openCompletedWorkout(workout);
    return true;
  }

  Future<void> load({bool force = true, bool discardEdits = false}) async {
    if (_current.isStarting || safeCall(await _flushOrder()) != true) return;
    final draft = _current.workout;
    if (!discardEdits && draft is WorkoutTemplate && draft.hasLocalEdits) {
      return;
    }
    final id = _params.templateId;
    final request = id == null
        ? _loadOverviewUseCase.execute(_params.workoutId)
        : _loadOverviewUseCase.preview(_params.programId!, id, _params.date ?? DateTime.now().toUtc(), force: force);
    await request
        .doOn(
          success: (content) => safeCall(this)?._previewLoaded(content),
          fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
        )
        .observeStatusChanges((result) {
          if (!_openingCompleted) safeEmit(_current.copyWith(loadResult: result));
        });
  }

  void _previewLoaded(WorkoutOverviewContent content) {
    if (!_openIfCompleted(content.workout)) _warmVideos(content.workout, content.exercises);
  }

  Future<List<CatalogExerciseSummary>?> _catalogPage(String query, int offset, int limit) async {
    final result = await _getCatalogExercisesUseCase
        .execute(query: query.isEmpty ? null : query, offset: offset, limit: limit)
        .doOn(
          fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
        );
    return result.getSuccess();
  }

  Future<void> addExercise() async {
    if (_pickerOpen || state.isAdding || state.isStarting || state.workout?.status == 'finished') return;
    _pickerOpen = true;
    try {
      if (safeCall(await _flushOrder()) != true) return;
      final id = safeCall(await _navigator.pickExercise(_catalogPage));
      if (id == null) return;
      await _addPlannedExerciseUseCase
          .execute(workoutId: _params.workoutId, exerciseId: id)
          .doOn(
            fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
          )
          .doOnSuccessWait((_) async {
            await safeCall(this)?.load();
          })
          .observeStatusChanges((status) => safeEmit(_current.copyWith(addResult: status.statusOnly)));
    } finally {
      _pickerOpen = false;
    }
  }

  Future<void> reorderExercises() async {
    if (!await _flushOrder()) return;
    final workout = safeCall(_current)?.workout;
    if (workout == null) return;
    final updated = await _navigator.reorder(workout, _current.exercises);
    if (updated != null) safeCall(this)?._applyEditedPlan(updated);
  }

  Future<void> openExercise(WorkoutExercise exercise, WorkoutExerciseGroup group) {
    final progress = const ResolveWorkoutProgressUseCase().execute(
      exercises: [exercise],
      workout: _current.workout,
      exerciseIndex: 0,
      setIndex: 0,
    );
    final setIndex =
        progress.resume?.setIndex ??
        (progress.execution?.sets.isNotEmpty == true ? exercise.planned.sessionSets.length - 1 : 0);
    return _exerciseAction(
      exercise,
      () => _navigator.openExercise(
        ExerciseViewerInitialParams(
          item: exercise,
          group: group,
          setIndex: setIndex,
          allowDelete: _params.templateId == null,
        ),
      ),
    );
  }

  Future<void> showExerciseActions(WorkoutExercise exercise, {int? supersetNumber}) => _exerciseAction(
    exercise,
    () => _navigator.showExerciseActions(
      exercise,
      supersetNumber: supersetNumber,
      allowDelete: _params.templateId == null,
    ),
  );

  Future<void> _exerciseAction(WorkoutExercise exercise, Future<WorkoutExerciseAction?> Function() select) async {
    if (_isExerciseActionsOpen || _current.isStarting) return;
    _isExerciseActionsOpen = true;
    try {
      final action = await select();
      switch (safeCall(action)) {
        case WorkoutExerciseAction.reorder:
          await reorderExercises();
        case WorkoutExerciseAction.replace:
          await replaceExercise(exercise.planned.id);
        case WorkoutExerciseAction.delete:
          await _removeExercise(exercise.planned.id);
        case null:
          return;
      }
    } finally {
      _isExerciseActionsOpen = false;
    }
  }

  Future<void> replaceExercise(String plannedExerciseId) async {
    if (safeCall(await _flushOrder()) != true) return;
    final workout = _current.workout;
    final item = _current.exercises.where((entry) => entry.planned.id == plannedExerciseId).firstOrNull;
    if (item == null || workout == null) return;
    final group = groupWorkoutExercises(_current.exercises).firstWhere((group) => group.exercises.contains(item));
    final number = group.number;
    final updated = await _navigator.replaceExercise(
      WorkoutReplaceExerciseInitialParams(
        workoutId: workout.id,
        exercise: item,
        groupLabel: number == null
            ? null
            : 'Superset $number · ${supersetLetter(number)}${group.exercises.indexOf(item) + 1}',
        template: workout is WorkoutTemplate ? workout : null,
      ),
    );
    if (updated == null) return;
    if (updated is! WorkoutTemplate) {
      _home?.invalidateTemplates(updated.programId ?? workout.programId);
      if (updated.status == 'in_progress') _home?.recordActiveWorkout(updated);
    }
    safeCall(this)?._applyEditedPlan(updated);
  }

  void _applyEditedPlan(Workout workout) {
    if (_openIfCompleted(workout)) return;
    final result = _loadOverviewUseCase.contentFor(workout);
    result.doOn(
      fail: (failure) => _navigator.showError(failure.displayableError()),
      success: (content) {
        _warmVideos(workout, content.exercises);
        emit(_current.copyWith(loadResult: FutureResult.success(result), clearStartResult: true));
      },
    );
  }

  Future<void> _removeExercise(String plannedExerciseId) async {
    if (safeCall(await _flushOrder()) != true) return;
    final workout = _current.workout;
    if (workout == null) return;
    final result = await _removePlannedExerciseUseCase
        .execute(
          workoutId: workout.id,
          plannedExerciseId: plannedExerciseId,
        )
        .doOn(
          fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
        );
    if (result.isSuccess) await safeCall(this)?.load();
  }

  void swapSupersetExercises(String supersetId, int index) {
    final content = _current.loadResult.result?.getSuccess();
    if (content == null || _current.isStarting || _openingCompleted || _closing) return;
    _swapSupersetExercisesUseCase
        .swap(content, supersetId: supersetId, index: index)
        .doOn(
          fail: _orderFailed,
          success: (preview) {
            if (preview == null) return;
            final pending = _swapSupersetExercisesUseCase.hasPending;
            _showOrder(preview, saving: pending);
            if (!pending) return;
            _orderDebounce?.cancel();
            _orderDebounce = Timer(const Duration(milliseconds: 300), () => unawaited(_flushOrder(immediate: false)));
          },
        );
  }

  void _showOrder(WorkoutOverviewContent content, {required bool saving}) {
    safeEmit(
      _current.copyWith(
        loadResult: FutureResult.success(success(content)),
        isSavingOrder: saving,
      ),
    );
  }

  void _orderFailed(SwapSupersetExercisesFailure failure) {
    _orderDebounce?.cancel();
    if (_closing || _openingCompleted) return;
    _showOrder(failure.confirmed, saving: false);
    final error = failure.displayableError();
    if (!error.cancelled) safeCall(_navigator)?.showError(error);
  }

  Future<bool> _saveOrder() async {
    final result = await _swapSupersetExercisesUseCase.save().doOn(
      fail: _orderFailed,
      success: (saved) {
        if (saved == null || _closing || _openIfCompleted(saved.workout)) return;
        final pending = _swapSupersetExercisesUseCase.hasPending;
        _showOrder(saved, saving: pending);
        if (!pending) _warmVideos(saved.workout, saved.exercises);
      },
    );
    return result.isSuccess;
  }

  Future<bool> _flushOrder({bool immediate = true}) async {
    if (immediate) _orderDebounce?.cancel();
    while (_orderRequest != null || _swapSupersetExercisesUseCase.hasPending) {
      final write = _orderRequest ??= _saveOrder().whenComplete(() {
        _orderRequest = null;
      });
      if (!await write || _openingCompleted) return false;
      if (_orderDebounce?.isActive == true) {
        if (!immediate) break;
        _orderDebounce?.cancel();
      }
    }
    return !_openingCompleted && !_closing;
  }

  Future<void> start() async {
    final workout = _current.workout;
    if (workout == null || _pickerOpen || _current.isStarting || _current.isSavingOrder) {
      return;
    }
    _warmVideos(workout, _current.exercises);
    await _startWorkoutUseCase
        .execute(workout)
        .doOn(
          success: _onWorkoutStarted,
          fail: _onStartFailure,
        )
        .observeStatusChanges((result) {
          if (!_openingCompleted) safeEmit(_current.copyWith(startResult: result));
        });
  }

  void _onWorkoutStarted(Workout workout) {
    if (_current.workout case WorkoutTemplate(:final futureRows) when futureRows.isNotEmpty) {
      _home?.invalidateTemplates(workout.programId ?? _params.programId);
    }
    if (workout.status == 'finished') {
      _home?.finished(workout);
    } else {
      _home?.started(workout);
    }
    safeCall(this)?._showStartedWorkout(workout);
  }

  void _showStartedWorkout(Workout workout) {
    if (_openIfCompleted(workout)) return;
    _loadOverviewUseCase
        .contentFor(workout)
        .doOn(
          fail: (failure) {
            _videoWarmup.clear();
            _navigator.showError(failure.displayableError());
          },
          success: (content) => unawaited(_openWorkout(workout, content.exercises)),
        );
  }

  void _onStartFailure(StartWorkoutFailure failure) {
    _videoWarmup.clear();
    final navigator = safeCall(_navigator);
    if (navigator == null) return;
    const refresh = {
      StartWorkoutFailureType.invalidEdits,
      StartWorkoutFailureType.keyConflict,
      StartWorkoutFailureType.missingTemplate,
      StartWorkoutFailureType.programState,
    };
    if (refresh.contains(failure.type)) {
      _home?.invalidateTemplates(_params.programId);
      unawaited(_home?.load(DateTime.now(), force: true));
      navigator.close();
    }
    navigator.showError(failure.displayableError());
  }

  void openActiveWorkout() {
    final workout = _current.workout;
    if (workout != null && !_current.isSavingOrder) {
      _warmVideos(workout, _current.exercises);
      unawaited(_watchSync.startWorkout(workout));
      unawaited(_openWorkout(workout, _current.exercises));
    }
  }

  Future<void> _openWorkout(Workout workout, List<WorkoutExercise> exercises) async {
    _handingOffVideos = true;
    await _navigator.openWorkout(workout, exercises);
    _handingOffVideos = false;
    safeEmit(_current.copyWith(clearStartResult: true));
    await safeCall(this)?.load(force: false, discardEdits: true);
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
    if (_leaving || _closing || _openingCompleted) return;
    _leaving = true;
    try {
      if (safeCall(await _flushOrder()) != true) return;
      _videoWarmup.clear();
      _navigator.close();
    } finally {
      _leaving = false;
    }
  }

  @override
  FutureOr<void> onClose() async {
    _closing = true;
    await _flushOrder();
    if (!_handingOffVideos) _videoWarmup.clear();
    await super.onClose();
  }
}
