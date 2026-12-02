import 'dart:async';
import 'package:fitai/core/utils/mvp_extensions.dart';

import 'package:fitai/core/data/cached_read.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_navigator.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';

class ProgressViewModel extends AppCubit<ProgressViewState> with SubscriptionsMixin<ProgressViewState> {
  ProgressViewModel(super.initialState, this._navigator, this._reads);
  final ProgressNavigator _navigator;
  final ProgressReads _reads;
  int _generation = 0;
  String? _cursor;
  ProgressPresentationViewState get _current => state as ProgressPresentationViewState;
  bool _valid(int generation) => !isClosed && !_reads.closed && generation == _generation;

  @override
  void onInit() {
    this <<
        _reads.invalidations.listen(
          (_) => _load(state.selectedPeriod),
          onDone: () => safeEmit(const ProgressPresentationViewState(period: ProgressPeriod.month)),
        );
    unawaited(_load(state.period));
  }

  void prefetchOtherPeriods() => unawaited(_reads.prefetchOtherPeriods(state.selectedPeriod));

  Future<void> refresh() => _load(state.selectedPeriod, force: true);
  Future<void> loadSummary() => _load(state.selectedPeriod);
  void selectPeriod(ProgressPeriod period) {
    if (period != state.selectedPeriod) unawaited(_load(period));
  }

  Future<void> _load(ProgressPeriod period, {bool force = false}) async {
    if (_reads.closed) return;
    final generation = ++_generation;
    final summary = _reads.summary(period), page = _reads.firstPage(period);
    final source = _reads.source;
    _cursor = null;
    emit(
      _current.copyWith(
        selectedPeriod: period,
        summaryStatus: const FutureResult.pending(),
        summaryError: false,
        listStatus: period == state.period ? const FutureResult.pending() : null,
      ),
    );
    final pageRequest = page.read(force: force);
    final sourceRequest = source.read(force: force);
    final summaryRequest = summary.read(force: force);

    StatisticsSource? displayedSource;
    void display(ProgressSummary data) {
      displayedSource = source.data;
      final items = page.data;
      _cursor = items?.nextCursor;
      emit(
        ProgressPresentationViewState(
          period: period,
          summary: data,
          statistics: _statistics(data, source.data),
          exercises: items?.items ?? const [],
          hasMore: _cursor != null,
          expanded: state.expanded,
          summaryStatus: const FutureResult.success(null),
          listStatus: const FutureResult.pending(),
        ),
      );
    }

    final cached = summary.data;
    if (cached != null && !identical(state.summary, cached)) display(cached);
    await summaryRequest;
    if (!_valid(generation)) return;
    final data = summary.data;
    if (data != null && (state.period != period || !identical(data, state.summary))) display(data);
    if (data != null && state.summaryStatus.isPending) {
      emit(_current.copyWith(summaryStatus: const FutureResult.success(null)));
    }
    if (summary.failure != null || data == null) {
      emit(
        _current.copyWith(
          summaryError: summary.failure?.type != ApiErrorType.cancelled,
          summaryStatus: const FutureResult.success(null),
        ),
      );
    }
    if (state.period != period) return;
    await Future.wait([
      pageRequest.then((_) {
        if (_valid(generation)) _applyPage(page);
      }),
      sourceRequest.then((_) {
        if (_valid(generation) &&
            data != null &&
            (!identical(displayedSource, source.data) || source.failure != null)) {
          emit(_current.copyWith(statistics: _statistics(data, source.data), statisticsError: _failed(source.failure)));
        }
      }),
    ]);
  }

  bool _failed(ApiError? error) => error != null && error.type != ApiErrorType.cancelled;
  ProgressStatistics? _statistics(ProgressSummary summary, StatisticsSource? source) =>
      source == null ? null : ProgressStatistics.fromHistory(source.history, source.muscles, summary);

  void _applyPage(CachedRead<ApiError, ProgressPageData<ExerciseProgress>> read) {
    final page = read.data;
    _cursor = read.failure == null ? page?.nextCursor : null;
    emit(
      _current.copyWith(
        exercises: page?.items,
        hasMore: _cursor != null,
        listError: _failed(read.failure),
        listStatus: const FutureResult.success(null),
      ),
    );
    if (state.expanded && state.hasMore && read.failure == null) unawaited(_loadExercises());
  }

  Future<void> loadStatistics() async {
    final generation = _generation, summary = state.summary;
    if (summary == null || state.period != state.selectedPeriod) return;
    await _reads.source.read(force: true);
    if (!_valid(generation)) return;
    emit(
      _current.copyWith(
        statistics: _statistics(summary, _reads.source.data),
        statisticsError: _failed(_reads.source.failure),
      ),
    );
  }

  Future<void> retryExercises() async {
    if (!state.listError) return;
    await _loadExercises();
  }

  Future<void> _loadExercises() async {
    if (_reads.closed || state.listStatus.isPending || state.period != state.selectedPeriod) return;
    final generation = _generation, cursor = _cursor;
    emit(_current.copyWith(listStatus: const FutureResult.pending(), listError: false));
    if (cursor == null) {
      final page = _reads.firstPage(state.period);
      await page.read(force: true);
      if (_valid(generation)) _applyPage(page);
      return;
    }
    await _loadRemainingPages(state.period, cursor, generation);
  }

  Future<void> _loadRemainingPages(ProgressPeriod period, String cursor, int generation) async {
    final visited = <String>{};
    final items = {for (final exercise in state.exercises) exercise.id: exercise};
    String? next = cursor;
    try {
      while (next != null) {
        visited.add(next);
        final result = await _reads.loadPage(period, cursor: next);
        if (!_valid(generation)) return;
        final page = result.fold((failure) {
          emit(_current.copyWith(listError: _failed(failure), listStatus: const FutureResult.success(null)));
          return null;
        }, (page) => page);
        if (page == null) return;
        for (final exercise in page.items) {
          items[exercise.id] = exercise;
        }
        next = visited.contains(page.nextCursor) ? null : page.nextCursor;
        _cursor = next;
        emit(
          _current.copyWith(
            exercises: List.unmodifiable(items.values),
            hasMore: next != null,
            listStatus: next == null ? const FutureResult.success(null) : const FutureResult.pending(),
          ),
        );
      }
    } catch (_) {
      if (_valid(generation)) emit(_current.copyWith(listError: true, listStatus: const FutureResult.success(null)));
    }
  }

  void showAllExercises() {
    if (state.expanded) return;
    emit(_current.copyWith(expanded: true));
    if (state.hasMore && !state.listError) unawaited(_loadExercises());
  }

  void openExercise(String id, String name) =>
      _navigator.openExercise(ExerciseProgressInitialParams(exerciseId: id, exerciseName: name));
}
