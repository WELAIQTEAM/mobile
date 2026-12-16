import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_muscles_failure.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_navigator.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_presentation_view_state.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_view_model.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';
import 'package:fitai/features/progress/domain/use_cases/calculate_progress_statistics_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/calculate_progress_week_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/list_progress_exercises_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_summary_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_week_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_statistics_use_case.dart';
import 'package:fitai/features/progress/progress/progress_navigator.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_view_model.dart';
import 'package:fitai/features/progress/progress/progress_volume_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends Fake implements ProgressRepository {
  final summaryRequests = <ProgressPeriod>[];
  final month = Completer<Either<LoadProgressSummaryFailure, ProgressSummary>>();
  @override
  Future<Either<LoadProgressSummaryFailure, ProgressSummary>> summary(ProgressPeriod period) async {
    summaryRequests.add(period);
    return period == ProgressPeriod.month ? month.future : right(snapshot(7));
  }

  @override
  Future<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>> exercises(
    ProgressPeriod period, {
    String? cursor,
  }) async => right(const ProgressPageData(items: []));
  ProgressSummary snapshot(double kg) => ProgressSummary(
    range: const ProgressRange(fromMs: 0, toMs: 1),
    totalLiftedKg: kg,
    chart: const [],
    best: const [],
  );
}

class _PagedRepo extends _Repo {
  final requests = <String?>[];
  var failOnce = true;
  var failFirstPage = false;

  @override
  Future<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>> exercises(
    ProgressPeriod period, {
    String? cursor,
  }) async {
    requests.add(cursor);
    if (cursor == null && failFirstPage) throw StateError('offline');
    if (cursor == 'last' && failOnce) {
      failOnce = false;
      throw StateError('offline');
    }
    final item = ExerciseProgress(
      id: cursor ?? 'first',
      name: 'Exercise',
      metric: const ProgressMetric(type: 'weight', unit: 'kg'),
      chart: const [],
    );
    return right(
      ProgressPageData(
        items: [item],
        nextCursor: switch (cursor) {
          null => 'middle',
          'middle' => 'last',
          _ => null,
        },
      ),
    );
  }
}

class _DelayedRetryRepo extends _Repo {
  final retry = Completer<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>>();
  var failWeek = true;

  @override
  Future<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>> exercises(
    ProgressPeriod period, {
    String? cursor,
  }) async {
    if (period == ProgressPeriod.week) {
      if (failWeek) {
        failWeek = false;
        throw StateError('offline');
      }
      return retry.future;
    }
    return right(const ProgressPageData(items: [], nextCursor: 'more'));
  }
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> loadRange(int start, int end) async => right([]);
}

class _Muscles extends Fake implements GetCatalogMusclesUseCase {
  @override
  Future<Either<GetCatalogMusclesFailure, List<CatalogMuscle>>> execute() async => right([]);
}

class _Navigator extends Fake implements ProgressNavigator {
  AllExercisesInitialParams? opened;
  @override
  void openAllExercises(AllExercisesInitialParams p) {
    opened = p;
  }
}

class _DetailNavigator extends Fake implements AllExercisesNavigator {
  @override
  void showError(DisplayableError error) {}
}

ProgressReads _reads(ProgressRepository repo) => ProgressReads(
  repo,
  LoadStatisticsUseCase(_History(), _Muscles()),
);

ProgressViewModel _model(ProgressPeriod period, ProgressNavigator navigator, ProgressReads reads) => ProgressViewModel(
  ProgressPresentationViewState(period: period),
  navigator,
  reads,
  LoadProgressSummaryUseCase(reads, const CalculateProgressStatisticsUseCase()),
  LoadProgressWeekUseCase(
    reads,
    (_) async => right(const HomeContent(workouts: [])),
    const CalculateProgressWeekUseCase(),
  ),
);

void main() {
  test('Invalidation cancels an outstanding cursor even if the repository returns success', () async {
    final repo = _DelayedRetryRepo()..failWeek = false;
    final reads = _reads(repo);
    addTearDown(reads.close);
    final pending = reads.readExercises(ProgressPeriod.week, cursor: 'old');
    reads.invalidate();
    repo.retry.complete(right(const ProgressPageData(items: [])));
    expect((await pending).getFailure()?.error.type, ApiErrorType.cancelled);
  });

  test('Drill-down retries a failed refresh instead of following a stale cursor', () async {
    final repo = _PagedRepo();
    final reads = _reads(repo);
    addTearDown(reads.close);
    const period = ProgressPeriod.week;
    await reads.readExercises(period);
    repo.failFirstPage = true;
    final failed = await reads.readExercises(period, policy: ProgressReadPolicy.refresh);
    expect(failed.isFailure, isTrue);
    repo.failFirstPage = false;
    final retry = await reads.readExercises(period, policy: ProgressReadPolicy.preferCache);
    expect(retry.getSuccess()?.nextCursor, 'middle');
    expect(repo.requests, [null, null, null]);
  });

  test('All exercises drains pages once and retries from the failed cursor', () async {
    final repo = _PagedRepo();
    final reads = _reads(repo);
    addTearDown(reads.close);
    final navigator = _Navigator();
    final vm = _model(ProgressPeriod.week, navigator, reads);
    addTearDown(vm.close);
    await vm.refresh();
    vm.showAllExercises();
    expect(repo.requests, [null]);
    final params = navigator.opened!;
    final detail = AllExercisesViewModel(
      AllExercisesPresentationViewState.initial(params),
      params,
      _DetailNavigator(),
      reads,
      ListProgressExercisesUseCase(reads),
    );
    addTearDown(detail.close);
    await detail.load();
    expect(detail.state.failed, isTrue);
    expect(detail.state.items.map((e) => e.id), ['first', 'middle']);
    await detail.load();
    expect(repo.requests, [null, 'middle', 'last', 'last']);
    expect(detail.state.items.map((e) => e.id), ['first', 'last', 'middle']);
    expect(detail.state.loaded, isTrue);
    expect(detail.state.failed, isFalse);
  });

  test('Sort uses percentage across units and keeps A–Z independent', () {
    ExerciseProgress item(String name, double percent, String unit) => ExerciseProgress(
      id: name,
      name: name,
      metric: ProgressMetric(type: unit, unit: unit),
      chart: const [],
      change: ProgressChange(absolute: 1, percent: percent),
    );
    const initial = AllExercisesPresentationViewState(recordExerciseIds: {});
    final ranked = initial.copyWith(items: [item('Alpha', 5, 'kg'), item('Zulu', 10, 's')]);
    expect(ranked.items.first.name, 'Zulu');
    expect(ranked.copyWith(sort: ExerciseSort.alphabetical).items.first.name, 'Alpha');
    expect(ranked.items.first.name, 'Zulu');
  });

  test('Retry after a failed refresh reloads the first page even when a cached cursor exists', () async {
    final repo = _PagedRepo();
    final reads = _reads(repo);
    addTearDown(reads.close);
    final vm = _model(ProgressPeriod.week, _Navigator(), reads);
    addTearDown(vm.close);
    await vm.refresh();
    repo.failFirstPage = true;
    await vm.refresh();
    expect(vm.state.listError, isTrue);
    repo.failFirstPage = false;
    await vm.retryExercises();
    expect(repo.requests, [null, null, null]);
    expect(vm.state.hasMore, isTrue);
    expect(vm.state.listError, isFalse);
  });

  testWidgets('Volume bars move from the displayed height to the next period', (tester) async {
    Widget chart(double kg) => MaterialApp(
      home: Scaffold(
        body: ProgressVolumeCard(
          averages: null,
          summary: ProgressSummary(
            range: const ProgressRange(fromMs: 0, toMs: 2),
            totalLiftedKg: kg + 100,
            best: const [],
            chart: [
              ProgressInterval(fromMs: 0, toMs: 1, valueKg: kg),
              const ProgressInterval(fromMs: 1, toMs: 2, valueKg: 100),
            ],
          ),
        ),
      ),
    );
    final bar = find.byType(TweenAnimationBuilder<double>).first;
    await tester.pumpWidget(chart(20));
    await tester.pumpAndSettle();
    final before = tester.getSize(bar).height;
    await tester.pumpWidget(chart(80));
    expect(tester.getSize(bar).height, before);
    await tester.pump(const Duration(milliseconds: 170));
    final during = tester.getSize(bar).height;
    await tester.pumpAndSettle();
    expect(during, greaterThan(before));
    expect(during, lessThan(tester.getSize(bar).height));
  });

  test('Home prefetch is shared and the visible week stays on screen until the month arrives', () async {
    final repo = _Repo();
    final reads = _reads(repo);
    addTearDown(reads.close);
    reads.prefetch();
    final vm = _model(ProgressPeriod.week, _Navigator(), reads);
    addTearDown(vm.close);
    await vm.refresh();
    final week = vm.state.summary;
    expect(week?.totalLiftedKg, 7);
    vm.selectPeriod(ProgressPeriod.month);
    expect(vm.state.selectedPeriod, ProgressPeriod.month);
    expect(vm.state.period, ProgressPeriod.week);
    expect(vm.state.summary, same(week));
    final month = vm.stream.firstWhere((s) => s.period == ProgressPeriod.month);
    repo.month.complete(right(repo.snapshot(30)));
    expect((await month).summary?.totalLiftedKg, 30);
    vm.selectPeriod(ProgressPeriod.week);
    expect(vm.state.summary, same(week));
    expect(repo.summaryRequests.where((p) => p == ProgressPeriod.month), hasLength(1));
    expect(repo.summaryRequests.where((p) => p == ProgressPeriod.week), hasLength(1));
  });

  test('A retry for the visible week cannot overwrite a month that arrives while retrying', () async {
    final repo = _DelayedRetryRepo();
    final reads = _reads(repo);
    addTearDown(reads.close);
    final vm = _model(ProgressPeriod.week, _Navigator(), reads);
    addTearDown(vm.close);
    await vm.refresh();
    expect(vm.state.listError, isTrue);
    vm.selectPeriod(ProgressPeriod.month);
    final retry = vm.retryExercises();
    final month = vm.stream.firstWhere((s) => s.period == ProgressPeriod.month && s.listStatus.isFulfilled);
    repo.month.complete(right(repo.snapshot(30)));
    await month.timeout(const Duration(seconds: 3));
    repo.retry.complete(right(const ProgressPageData(items: [])));
    await retry;
    expect(vm.state.period, ProgressPeriod.month);
    expect(vm.state.hasMore, isTrue);
  });

  test('Late monthly summary cannot replace the selected weekly summary', () async {
    final repo = _Repo();
    final reads = _reads(repo);
    addTearDown(reads.close);
    final vm = _model(ProgressPeriod.month, _Navigator(), reads);
    addTearDown(vm.close);
    final original = vm.refresh();
    final loaded = vm.stream.firstWhere((s) => s.period == ProgressPeriod.week && s.statistics != null);
    vm.selectPeriod(ProgressPeriod.week);
    await loaded.timeout(const Duration(seconds: 3));
    repo.month.complete(right(repo.snapshot(30)));
    await original;
    expect(vm.state.period, ProgressPeriod.week);
    expect(vm.state.summary?.totalLiftedKg, 7);
  });
}
