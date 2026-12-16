import 'dart:async';

import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_summary_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_week_use_case.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_navigator.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_selection.dart';

class ProgressViewModel extends AppCubit<ProgressViewState>
    with SubscriptionsMixin<ProgressViewState>, ProgressWeekSelection<ProgressViewState> {
  ProgressViewModel(
    super.initialState,
    this._navigator,
    this.reads,
    this._loadSummaryUseCase,
    this.loadWeekUseCase, [
    this.home,
  ]);
  final LoadProgressSummaryUseCase _loadSummaryUseCase;
  @override
  final LoadProgressWeekUseCase loadWeekUseCase;
  final HomeReads? home;
  @override
  final ProgressReadStore reads;
  @override
  ProgressWeek? get visibleWeek => state.week;
  @override
  void displayWeek(ProgressWeek week) => safeEmit(_current.copyWith(week: week));
  @override
  void showWeekError(DisplayableError error) => _navigator.showError(error);
  void openMetric(ProgressMeasure m) => _navigator.openMetric(MetricDetailInitialParams(m, week: state.week));
  void openAllWorkouts() => _navigator.openAllWorkouts(state.week?.month);
  void openHistory() => _navigator.openHistory(state.week?.month);
  final ProgressNavigator _navigator;
  int _generation = 0;
  ProgressPresentationViewState get _current => state as ProgressPresentationViewState;
  bool _valid(int generation) => safeCall(_generation) == generation && !reads.closed;

  @override
  void onInit() {
    this <<
        reads.invalidations.listen(
          (_) {
            unawaited(_reload());
          },
          onDone: () => safeEmit(const ProgressPresentationViewState(period: ProgressPeriod.month)),
        );
    final home = this.home;
    if (home != null) {
      void syncProgram() {
        final items = safeCall(home)?.programs?.data;
        if (items == null) return;
        final program = items.selectedOrCurrent(home.selectedProgramId);
        if (!identical(program, state.program) && !reads.closed) safeEmit(_current.copyWith(program: () => program));
      }

      this << home.changes.listen((_) => syncProgram());
      syncProgram();
      unawaited(home.programs?.read());
    }
    unawaited(_reload());
  }

  void prefetchOtherPeriods() => unawaited(reads.prefetchOtherPeriods(state.selectedPeriod));

  Future<void> refresh() => _reload(force: true);

  Future<void> _reload({bool force = false}) async {
    await Future.wait([_load(state.selectedPeriod, force: force), loadWeek(selectedWeek, force: force)]);
  }

  void selectPeriod(ProgressPeriod period) {
    if (period != state.selectedPeriod) unawaited(_load(period));
  }

  Future<void> _load(ProgressPeriod period, {bool force = false}) async {
    if (reads.closed) return;
    final generation = ++_generation;
    bool current() => _valid(generation);
    safeEmit(
      _current.copyWith(
        selectedPeriod: period,
        summaryStatus: const FutureResult.pending(),
        summaryError: false,
        listStatus: period == state.period ? const FutureResult.pending() : null,
      ),
    );
    await _loadSummaryUseCase.execute(
      period,
      force: force,
      isCurrent: current,
      onSummary: (result) => result.doOn(
        success: (data) => _display(period, data),
        fail: (failure) => safeEmit(
          _current.copyWith(
            summaryError: _failed(failure.error),
            summaryStatus: const FutureResult.success(null),
          ),
        ),
      ),
      onExercises: (result) {
        if (state.period != period) return;
        result.doOn(
          success: (page) => _applyPage(page, null),
          fail: (failure) => _applyPage(null, failure.error),
        );
      },
      onStatistics: (result) => result.doOn(
        success: (data) => safeEmit(
          _current.copyWith(statistics: ProgressStatistics.fromData(data), statisticsError: false),
        ),
        fail: (failure) => safeEmit(_current.copyWith(statisticsError: _failed(failure.error))),
      ),
    );
  }

  void _display(ProgressPeriod period, ProgressOverview data) {
    final samePeriod = state.period == period;
    final page = data.exercises;
    final stats = data.statistics;
    safeEmit(
      ProgressPresentationViewState(
        period: period,
        week: state.week,
        program: state.program,
        summary: data.summary,
        statistics: stats != null ? ProgressStatistics.fromData(stats) : (samePeriod ? state.statistics : null),
        exercises: page?.items ?? (samePeriod ? state.exercises : const []),
        hasMore: page == null ? samePeriod && state.hasMore : page.nextCursor != null,
        summaryStatus: const FutureResult.success(null),
        listStatus: const FutureResult.pending(),
      ),
    );
  }

  bool _failed(ApiError? error) => error != null && error.type != ApiErrorType.cancelled;

  void _applyPage(ProgressExercisePage? page, ApiError? error) {
    safeEmit(
      _current.copyWith(
        exercises: page?.items,
        hasMore: page == null ? null : page.nextCursor != null,
        listError: _failed(error),
        listStatus: const FutureResult.success(null),
      ),
    );
  }

  Future<void> retryExercises() async {
    if (!state.listError || state.listStatus.isPending || reads.closed) return;
    final generation = _generation;
    final period = state.period;
    bool current() => _valid(generation) && state.period == period;
    safeEmit(_current.copyWith(listStatus: const FutureResult.pending()));
    await reads
        .readExercises(period, policy: ProgressReadPolicy.refresh)
        .doOn(
          success: (page) {
            if (current()) _applyPage(page, null);
          },
          fail: (failure) {
            if (current()) _applyPage(null, failure.error);
          },
        );
  }

  void showAllExercises() => _navigator.openAllExercises(
    AllExercisesInitialParams(period: state.period, recordExerciseIds: state.statistics?.recordExerciseIds ?? const {}),
  );

  void openExercise(String id, String name) =>
      _navigator.openExercise(ExerciseProgressInitialParams(exerciseId: id, exerciseName: name));
}
