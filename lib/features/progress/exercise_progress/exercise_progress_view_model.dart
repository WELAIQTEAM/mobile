import 'dart:async';

import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/list_exercise_progress_sets_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_navigator.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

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
  String? _cursor;
  bool _retryFirstPage = true;
  Future<Map<int, String>>? _muscleNames;
  ExerciseProgressPresentationViewState get _current => state as ExerciseProgressPresentationViewState;

  @override
  void onInit() => refresh();

  Future<void> refresh() async {
    _generation++;
    await Future.wait([loadDetails(), _loadSets(replace: true)]);
  }

  Future<void> loadDetails() async {
    if (_exerciseId.isEmpty) {
      emit(_current.copyWith(detailsError: true, detailsStatus: const FutureResult.success(null)));
      return;
    }
    final generation = _generation;
    final version = ++_detailsVersion;
    bool valid() => safeCall(_generation) == generation && version == _detailsVersion;
    emit(_current.copyWith(detailsError: false));
    try {
      await _loadExerciseProgressUseCase
          .execute(_exerciseId, ProgressPeriod.allTime)
          .doOn(
            success: (data) {
              if (valid()) emit(_current.copyWith(details: data));
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(detailsError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(detailsStatus: status.statusOnly));
          });
    } catch (_) {
      if (valid()) emit(_current.copyWith(detailsError: true));
    }
  }

  Future<Map<int, String>> _names() async {
    final result = await _musclesUseCase.execute();
    return result.fold((_) => {}, (muscles) => {for (final muscle in muscles) muscle.id: muscle.name});
  }

  Future<void> _loadHistoryContext(List<ProgressSet> page, int generation) async {
    if (page.isEmpty) return;
    final dates = page.map((s) => s.workoutStartedAtMs).toList()..sort();
    try {
      final (history, names) = await (
        _historyUseCase.execute(
          fromDate: DateTime.fromMillisecondsSinceEpoch(dates.first),
          toDate: DateTime.fromMillisecondsSinceEpoch(dates.last),
        ),
        _muscleNames ??= _names(),
      ).wait;
      if (safeCall(_generation) != generation) return;
      final ids = page.map((s) => s.workoutId).toSet();
      final skipped = {...state.skippedByWorkout};
      final muscleIds = <int>{};
      for (final w in history.getSuccess() ?? const <WorkoutHistory>[]) {
        if (!ids.contains(w.id)) continue;
        var count = 0;
        for (final e in w.exercises.where((e) => e.exerciseId == _exerciseId)) {
          muscleIds.addAll(e.muscles.map((m) => m.muscleId));
          count += e.sets.where((s) => s.outcome == WorkoutSetOutcome.skipped).length;
        }
        skipped[w.id] = count;
      }
      final label = muscleIds.map((id) => names[id]).whereType<String>().take(2).join(' · ');
      emit(
        _current.copyWith(
          skippedByWorkout: Map.unmodifiable(skipped),
          muscleLabel: state.muscleLabel.isEmpty ? label : state.muscleLabel,
        ),
      );
    } catch (_) {
      // Skipped counts and muscle names are optional metadata.
    }
  }

  Future<void> loadSets() async {
    if (!state.setsStatus.isPending) await _loadSets(replace: _retryFirstPage);
  }

  Future<void> _loadSets({required bool replace}) async {
    if (_exerciseId.isEmpty) {
      emit(_current.copyWith(setsError: true, setsStatus: const FutureResult.success(null)));
      return;
    }
    final generation = _generation;
    final cursor = replace ? null : _cursor;
    if (!replace && cursor == null) return;
    bool valid() => safeCall(_generation) == generation;
    _retryFirstPage = replace;
    emit(_current.copyWith(setsError: false));
    try {
      await _listExerciseProgressSetsUseCase
          .execute(_exerciseId, ProgressPeriod.allTime, cursor: cursor)
          .doOn(
            success: (page) {
              if (valid()) _applySetPage(page, cursor);
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(setsError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(setsStatus: status.statusOnly));
          });
    } catch (_) {
      if (valid()) emit(_current.copyWith(setsError: true));
    }
  }

  void _applySetPage(ProgressPageData<ProgressSet> page, String? requestedCursor) {
    final generation = _generation;
    final firstPage = requestedCursor == null;
    final previous = firstPage ? const <ProgressSet>[] : state.sets;
    final ids = previous.map((s) => s.id).toSet();
    final items = [...previous, ...page.items.where((s) => ids.add(s.id))];
    _cursor = page.nextCursor == requestedCursor ? null : page.nextCursor;
    _retryFirstPage = false;
    emit(
      _current.copyWith(
        sets: List.unmodifiable(items),
        hasMore: _cursor != null,
        skippedByWorkout: firstPage ? const {} : state.skippedByWorkout,
      ),
    );
    unawaited(_loadHistoryContext(page.items, generation));
  }

  Future<void> loadMore() async {
    if (state.hasMore && !state.setsError && !state.setsStatus.isPending) await _loadSets(replace: false);
  }

  void navigateBack() => _navigator.close();
}
