import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'dart:async';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/list_exercise_progress_sets_use_case.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_navigator.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';

class ExerciseProgressViewModel extends AppCubit<ExerciseProgressViewState> {
  ExerciseProgressViewModel(
    super.initialState,
    ExerciseProgressInitialParams params,
    this._navigator,
    this._loadExerciseProgressUseCase,
    this._listExerciseProgressSetsUseCase,
    this._historyUseCase,
    this._musclesUseCase,
  ) : _exerciseId = params.exerciseId;
  final LoadWorkoutHistoryUseCase _historyUseCase;
  final GetCatalogMusclesUseCase _musclesUseCase;
  final String _exerciseId;
  final ExerciseProgressNavigator _navigator;
  final LoadExerciseProgressUseCase _loadExerciseProgressUseCase;
  final ListExerciseProgressSetsUseCase _listExerciseProgressSetsUseCase;
  int _generation = 0;
  int _detailsVersion = 0;
  int _setsVersion = 0;
  String? _cursor;
  ExerciseProgressPresentationViewState get _current => state as ExerciseProgressPresentationViewState;

  @override
  void onInit() => refresh();
  Future<void> refresh() async {
    _generation++;
    _cursor = null;
    emit(
      ExerciseProgressPresentationViewState(
        exerciseName: state.exerciseName,
        period: state.period,
        details: state.details,
      ),
    );
    await Future.wait([loadDetails(), loadSets()]);
  }

  void selectPeriod(ProgressPeriod period) {
    if (state.period == period) return;
    _generation++;
    _cursor = null;
    emit(
      ExerciseProgressPresentationViewState(
        exerciseName: state.exerciseName,
        period: period,
        muscleLabel: state.muscleLabel,
      ),
    );
    unawaited(Future.wait([loadDetails(), loadSets()]));
  }

  Future<void> loadDetails() async {
    if (_exerciseId.isEmpty) {
      emit(_current.copyWith(detailsError: true, detailsStatus: const FutureResult.success(null)));
      return;
    }
    final generation = _generation;
    final version = ++_detailsVersion;
    bool valid() => !isClosed && generation == _generation && version == _detailsVersion;
    emit(_current.copyWith(detailsError: false));
    try {
      await _loadExerciseProgressUseCase
          .execute(_exerciseId, state.period)
          .doOn(
            success: (data) {
              if (valid()) emit(_current.copyWith(details: data));
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(detailsError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(detailsStatus: status.mapResult<void>((_) {})));
          });
      if (valid() && !state.detailsError) await _loadHistoryContext(valid);
    } catch (_) {
      if (valid()) emit(_current.copyWith(detailsError: true));
    }
  }

  Future<void> _loadHistoryContext(bool Function() valid) async {
    final points = state.details?.exercise.chart;
    if (points == null || points.isEmpty) return;
    final dates = points.map((p) => p.atMs).toList()..sort();
    final ids = points.map((p) => p.workoutId).toSet();
    final (history, muscles) = await (
      _historyUseCase.execute(
        fromDate: DateTime.fromMillisecondsSinceEpoch(dates.first),
        toDate: DateTime.fromMillisecondsSinceEpoch(dates.last),
      ),
      _musclesUseCase.execute(),
    ).wait;
    if (!valid()) return;
    final workouts = history.getSuccess();
    if (workouts == null) return;
    final skipped = <String, int>{}, muscleIds = <int>{}, found = <String>{};
    var reps = 0;
    for (final workout in workouts.where((w) => ids.contains(w.id))) {
      for (final e in workout.exercises.where((e) => e.exerciseId == _exerciseId)) {
        found.add(workout.id);
        muscleIds.addAll(e.muscles.map((m) => m.muscleId));
        for (final set in e.sets) {
          if (set.outcome == WorkoutSetOutcome.skipped) skipped.update(workout.id, (n) => n + 1, ifAbsent: () => 1);
          if (set.outcome == WorkoutSetOutcome.performed) reps += set.repetitions ?? 0;
        }
      }
    }
    final names = {for (final m in muscles.getSuccess() ?? []) m.id: m.name};
    emit(
      _current.copyWith(
        skippedByWorkout: Map.unmodifiable(skipped),
        historyReps: found.length == state.details?.workoutCount ? reps : null,
        muscleLabel: muscleIds.map((id) => names[id]).whereType<String>().take(2).join(' · '),
      ),
    );
  }

  Future<void> loadSets() async {
    if (_exerciseId.isEmpty) {
      emit(_current.copyWith(setsError: true, setsStatus: const FutureResult.success(null)));
      return;
    }
    if (state.setsStatus.isPending) return;
    final generation = _generation;
    final version = ++_setsVersion;
    final cursor = _cursor;
    bool valid() => !isClosed && generation == _generation && version == _setsVersion;
    emit(_current.copyWith(setsError: false));
    try {
      await _listExerciseProgressSetsUseCase
          .execute(_exerciseId, state.period, cursor: cursor)
          .doOn(
            success: (page) {
              if (!valid()) return;
              final ids = state.sets.map((item) => item.id).toSet();
              final items = [...state.sets, ...page.items.where((item) => ids.add(item.id))];
              _cursor = page.nextCursor;
              emit(_current.copyWith(sets: List.unmodifiable(items), hasMore: _cursor != null));
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(setsError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(setsStatus: status.mapResult<void>((_) {})));
          });
    } catch (_) {
      if (valid()) emit(_current.copyWith(setsError: true));
    }
  }

  void loadMore() {
    if (state.hasMore && !state.setsError && !state.setsStatus.isPending) unawaited(loadSets());
  }

  void navigateBack() => _navigator.close();
}
