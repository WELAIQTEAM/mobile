import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'dart:async';

import 'package:fitai/core/data/cached_read.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_navigator.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_selection.dart';

class ProgressViewModel extends AppCubit<ProgressViewState>
    with SubscriptionsMixin<ProgressViewState>, ProgressWeekSelection<ProgressViewState> {
  ProgressViewModel(super.initialState, this._navigator, this._reads, [this.home]);
  @override
  final HomeReads? home;
  @override
  ProgressReads get reads => _reads;
  @override
  ProgressWeek? get visibleWeek => state.week;
  @override
  void displayWeek(ProgressWeek week) => emit(_current.copyWith(week: week));
  @override
  void showWeekError(DisplayableError error) => _navigator.showError(error);
  void openMetric(ProgressMeasure m) => _navigator.openMetric(MetricDetailInitialParams(m, week: state.week));
  void openAllWorkouts() => _navigator.openAllWorkouts(state.week?.month);
  void openHistory() => _navigator.openHistory(state.week?.month);
  final ProgressNavigator _navigator;
  final ProgressReads _reads;
  int _generation = 0;
  ProgressPresentationViewState get _current => state as ProgressPresentationViewState;
  bool _valid(int generation) => safeCall(_generation) == generation && !_reads.closed;

  @override
  void onInit() {
    this <<
        _reads.invalidations.listen(
          (_) {
            _load(state.selectedPeriod);
            loadWeek(selectedWeek);
          },
          onDone: () => safeEmit(const ProgressPresentationViewState(period: ProgressPeriod.month)),
        );
    final home = this.home;
    if (home != null) {
      void syncProgram() {
        final items = safeCall(home)?.programs?.data;
        if (items == null) return;
        final program = items.selectedOrCurrent(home.selectedProgramId);
        if (!identical(program, state.program)) emit(_current.copyWith(program: () => program));
      }

      this << home.changes.listen((_) => syncProgram());
      syncProgram();
      unawaited(home.programs?.read());
    }
    unawaited(_load(state.period));
    unawaited(loadWeek(selectedWeek));
  }

  void prefetchOtherPeriods() => unawaited(_reads.prefetchOtherPeriods(state.selectedPeriod));

  Future<void> refresh() async {
    await Future.wait([_load(state.selectedPeriod, force: true), loadWeek(selectedWeek, force: true)]);
  }

  Future<void> loadSummary() => _load(state.selectedPeriod);
  void selectPeriod(ProgressPeriod period) {
    if (period != state.selectedPeriod) unawaited(_load(period));
  }

  Future<void> _load(ProgressPeriod period, {bool force = false}) async {
    if (_reads.closed) return;
    final generation = ++_generation;
    final summary = _reads.summary(period), page = _reads.firstPage(period);
    final source = _reads.source;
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
      emit(
        ProgressPresentationViewState(
          period: period,
          week: state.week,
          program: state.program,
          summary: data,
          statistics: _statistics(data, source.data),
          exercises: items?.items ?? const [],
          hasMore: items?.nextCursor != null,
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
          summaryError: summary.failure?.error.type != ApiErrorType.cancelled,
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
          emit(
            _current.copyWith(
              statistics: _statistics(data, source.data),
              statisticsError: _failed(source.failure?.error),
            ),
          );
        }
      }),
    ]);
  }

  bool _failed(ApiError? error) => error != null && error.type != ApiErrorType.cancelled;
  ProgressStatistics? _statistics(ProgressSummary summary, StatisticsSource? source) =>
      source == null ? null : ProgressStatistics.fromHistory(source.history, source.muscles, summary);

  void _applyPage(CachedRead<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>> read) {
    final page = read.data;
    emit(
      _current.copyWith(
        exercises: page?.items,
        hasMore: page?.nextCursor != null,
        listError: _failed(read.failure?.error),
        listStatus: const FutureResult.success(null),
      ),
    );
  }

  Future<void> loadStatistics() async {
    final generation = _generation, summary = state.summary;
    if (summary == null || state.period != state.selectedPeriod) return;
    await _reads.source.read(force: true);
    if (!_valid(generation)) return;
    emit(
      _current.copyWith(
        statistics: _statistics(summary, _reads.source.data),
        statisticsError: _failed(_reads.source.failure?.error),
      ),
    );
  }

  Future<void> retryExercises() async {
    if (!state.listError || state.listStatus.isPending) return;
    final generation = _generation;
    final page = _reads.firstPage(state.period);
    emit(_current.copyWith(listStatus: const FutureResult.pending()));
    await page.read(force: true);
    if (_valid(generation)) _applyPage(page);
  }

  void showAllExercises() => _navigator.openAllExercises(
    AllExercisesInitialParams(period: state.period, recordExerciseIds: state.statistics?.recordExerciseIds ?? const {}),
  );

  void openExercise(String id, String name) =>
      _navigator.openExercise(ExerciseProgressInitialParams(exerciseId: id, exerciseName: name));
}
