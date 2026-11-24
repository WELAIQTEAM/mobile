import 'dart:async';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/list_progress_exercises_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_summary_use_case.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_navigator.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';

class ProgressViewModel extends AppCubit<ProgressViewState> {
  ProgressViewModel(
    super.initialState,
    this._navigator,
    this._loadProgressSummaryUseCase,
    this._listProgressExercisesUseCase,
    this._historyUseCase,
    this._musclesUseCase,
  );
  final ProgressNavigator _navigator;
  final LoadProgressSummaryUseCase _loadProgressSummaryUseCase;
  final ListProgressExercisesUseCase _listProgressExercisesUseCase;
  final LoadWorkoutHistoryUseCase _historyUseCase;
  final GetCatalogMusclesUseCase _musclesUseCase;
  Future<({List<WorkoutHistory> history, List<CatalogMuscle> muscles})>? _source;
  Future<({List<WorkoutHistory> history, List<CatalogMuscle> muscles})> _loadSource() async {
    final (history, muscles) = await (
      _historyUseCase.loadRange(0, DateTime.now().millisecondsSinceEpoch),
      _musclesUseCase.execute(),
    ).wait;
    return (
      history: history.fold((f) => throw f.error, (v) => v),
      muscles: muscles.fold((f) => throw f.error, (v) => v),
    );
  }

  Future<void> loadStatistics() async {
    final summary = state.summary, generation = _generation;
    if (summary == null) return;
    if (state.statisticsError) emit(_current.copyWith(statisticsError: false));
    try {
      final source = await (_source ??= _loadSource());
      if (!isClosed && generation == _generation && identical(summary, state.summary)) {
        emit(
          _current.copyWith(
            statistics: ProgressStatistics.fromHistory(source.history, source.muscles, summary),
            statisticsError: false,
          ),
        );
      }
    } catch (error) {
      if (!isClosed && generation == _generation) {
        _source = null;
        if (error is! ApiError || error.type != ApiErrorType.cancelled) emit(_current.copyWith(statisticsError: true));
      }
    }
  }

  void toggleExercises() => emit(_current.copyWith(expanded: !state.expanded));
  int _generation = 0;
  int _summaryVersion = 0;
  int _listVersion = 0;
  String? _cursor;
  ProgressPresentationViewState get _current => state as ProgressPresentationViewState;

  @override
  void onInit() => refresh();

  Future<void> refresh() async {
    _source = null;
    _generation++;
    _cursor = null;
    emit(ProgressPresentationViewState(period: state.period, summary: state.summary));
    await Future.wait([loadSummary(), loadExercises()]);
  }

  void selectPeriod(ProgressPeriod period) {
    if (state.period == period) return;
    _generation++;
    _cursor = null;
    emit(ProgressPresentationViewState(period: period));
    unawaited(Future.wait([loadSummary(), loadExercises()]));
  }

  Future<void> loadSummary() async {
    final generation = _generation;
    final version = ++_summaryVersion;
    bool valid() => !isClosed && generation == _generation && version == _summaryVersion;
    emit(_current.copyWith(summaryError: false));
    try {
      await _loadProgressSummaryUseCase
          .execute(state.period)
          .doOn(
            success: (data) {
              if (valid()) emit(_current.copyWith(summary: data));
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(summaryError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(summaryStatus: status.mapResult<void>((_) {})));
          });
      if (valid() && !state.summaryError) await loadStatistics();
    } catch (_) {
      if (valid()) emit(_current.copyWith(summaryError: true));
    }
  }

  Future<void> loadExercises() async {
    if (state.listStatus.isPending) return;
    final generation = _generation;
    final version = ++_listVersion;
    final cursor = _cursor;
    bool valid() => !isClosed && generation == _generation && version == _listVersion;
    emit(_current.copyWith(listError: false));
    try {
      Future<void> readPages() async {
        var next = cursor;
        final seen = <String?>{};
        final items = <String, ExerciseProgress>{for (final e in state.exercises) e.id: e};
        while (valid() && seen.add(next)) {
          final result = await _listProgressExercisesUseCase
              .execute(state.period, cursor: next)
              .doOn(
                fail: (failure) {
                  if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(listError: true));
                },
              );
          final page = result.getSuccess();
          if (!valid() || page == null) return;
          for (final item in page.items) {
            items[item.id] = item;
          }
          next = page.nextCursor;
          _cursor = next;
          emit(_current.copyWith(exercises: List.unmodifiable(items.values), hasMore: next != null));
          if (next == null) return;
        }
      }

      await readPages().observeStatusChanges((status) {
        if (valid()) emit(_current.copyWith(listStatus: status.mapResult<void>((_) {})));
      });
    } catch (_) {
      if (valid()) emit(_current.copyWith(listError: true));
    }
  }

  void loadMore() {
    if (state.hasMore && !state.listError && !state.listStatus.isPending) unawaited(loadExercises());
  }

  void openExercise(String id, String name) =>
      _navigator.openExercise(ExerciseProgressInitialParams(exerciseId: id, exerciseName: name));
}
