import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_navigator.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_presentation_view_state.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_view_model.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_week_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_statistics_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/use_cases/calculate_progress_statistics_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/calculate_progress_week_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/list_progress_exercises_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_summary_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_week_use_case.dart';
import 'package:fitai/features/progress/presentation/progress_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter_test/flutter_test.dart';

ExerciseProgress _exercise(String id, String name) => ExerciseProgress(
  id: id,
  name: name,
  metric: const ProgressMetric(type: 'weight', unit: 'kg'),
  chart: const [],
);

class _Store extends Fake implements ProgressReadStore {
  final changes = StreamController<void>.broadcast(sync: true);
  final requests = <String?>[];
  final first = Completer<Either<ListProgressExercisesFailure, ProgressExercisePage>>();
  final next = Completer<Either<ListProgressExercisesFailure, ProgressExercisePage>>();
  final history = Completer<Either<LoadStatisticsFailure, StatisticsSource>>();
  final summary = Completer<Either<LoadProgressSummaryFailure, ProgressSummary>>();

  @override
  bool get closed => changes.isClosed;
  @override
  Stream<void> get invalidations => changes.stream;
  @override
  ProgressSummary? cachedSummary(ProgressPeriod period) => null;
  @override
  StatisticsSource? get cachedStatistics => null;
  @override
  ProgressExercisePage? cachedExercises(ProgressPeriod period) => null;

  @override
  Future<Either<LoadProgressSummaryFailure, ProgressSummary>> readSummary(
    ProgressPeriod period, {
    ProgressReadPolicy policy = ProgressReadPolicy.ifStale,
  }) => summary.future;

  @override
  Future<Either<ListProgressExercisesFailure, ProgressExercisePage>> readExercises(
    ProgressPeriod period, {
    String? cursor,
    ProgressReadPolicy policy = ProgressReadPolicy.ifStale,
  }) {
    requests.add(cursor);
    return cursor == null ? first.future : next.future;
  }

  @override
  Future<Either<LoadStatisticsFailure, StatisticsSource>> readStatistics({
    ProgressReadPolicy policy = ProgressReadPolicy.ifStale,
  }) => history.future;
}

class _Navigator extends Fake implements AllExercisesNavigator {}

void main() {
  const period = ProgressPeriod.month;
  const cancelled = ApiError(type: ApiErrorType.cancelled);
  const timeout = ApiError(type: ApiErrorType.timeout);
  const StatisticsSource emptyHistory = (history: [], muscles: []);
  late _Store store;
  setUp(() {
    store = _Store();
    addTearDown(store.changes.close);
  });

  test('A page waits for its summary but does not wait for the full history', () async {
    final useCase = LoadProgressSummaryUseCase(store, const CalculateProgressStatisticsUseCase());
    final events = <String>[];
    final pageShown = Completer<void>();
    final loading = useCase.execute(
      period,
      isCurrent: () => true,
      onSummary: (result) {
        expect(result.isSuccess, isTrue);
        events.add('summary');
      },
      onExercises: (result) {
        expect(result.isSuccess, isTrue);
        events.add('exercises');
        pageShown.complete();
      },
      onStatistics: (result) {
        expect(result.getFailure()?.error, same(timeout));
        events.add('history failed');
      },
    );
    store.first.complete(right(const ProgressPageData(items: [])));
    await Future<void>.delayed(Duration.zero);
    expect(events, isEmpty);
    store.summary.complete(
      right(
        const ProgressSummary(
          range: ProgressRange(fromMs: 0, toMs: 1),
          totalLiftedKg: 20,
          chart: [],
          best: [],
        ),
      ),
    );
    await pageShown.future.timeout(const Duration(seconds: 2));
    expect(events, ['summary', 'exercises']);
    store.history.complete(left(const LoadStatisticsFailure.unknown(timeout)));
    await loading;
    expect(events.last, 'history failed');
  });

  test('Summary failure is reported even while history and exercises are pending', () async {
    final useCase = LoadProgressSummaryUseCase(store, const CalculateProgressStatisticsUseCase());
    final failed = Completer<ApiError>();
    final loading = useCase.execute(
      period,
      isCurrent: () => true,
      onSummary: (result) => failed.complete(result.getFailure()!.error),
      onExercises: (_) {},
      onStatistics: (_) => fail('Cannot calculate statistics without a summary'),
    );
    store.summary.complete(left(const LoadProgressSummaryFailure.unknown(timeout)));
    expect(await failed.future.timeout(const Duration(seconds: 2)), same(timeout));
    store.first.complete(right(const ProgressPageData(items: [])));
    store.history.complete(right(emptyHistory));
    await loading;
  });

  test('Closing a session clears the visible rows and stops a late page from requesting more', () async {
    const params = AllExercisesInitialParams();
    final vm = AllExercisesViewModel(
      AllExercisesPresentationViewState.initial(params),
      params,
      _Navigator(),
      store,
      ListProgressExercisesUseCase(store),
    );
    addTearDown(vm.close);
    final firstRows = vm.stream.firstWhere((s) => s.items.isNotEmpty);
    vm.initialize();
    store.first.complete(right(ProgressPageData(items: [_exercise('1', 'Squat')], nextCursor: 'second')));
    await firstRows.timeout(const Duration(seconds: 2));
    await store.changes.close();
    store.next.complete(right(ProgressPageData(items: [_exercise('2', 'Press')], nextCursor: 'third')));
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.items, isEmpty);
    expect(store.requests, [null, 'second']);
  });

  test('Duplicate exercises keep the newest value and a repeated cursor ends the list', () async {
    store.first.complete(right(ProgressPageData(items: [_exercise('1', 'Old')], nextCursor: 'second')));
    store.next.complete(right(ProgressPageData(items: [_exercise('1', 'New')], nextCursor: 'second')));
    final batches = <ProgressExerciseList>[];
    final result = await ListProgressExercisesUseCase(store).execute(
      period,
      isCurrent: () => true,
      onPage: batches.add,
    );
    expect(batches.single.items.single.name, 'Old');
    expect(result.getSuccess()!.items.single.name, 'New');
    expect(result.getSuccess()!.next, isNull);
    expect(store.requests, [null, 'second']);
  });

  test('The week spanning New Year reads both months in order and includes the Sunday plan', () async {
    final months = <DateTime>[];
    store.history.complete(right(emptyHistory));
    final load = LoadProgressWeekUseCase(store, (month) async {
      months.add(month);
      return right(
        HomeContent(
          workouts: [
            if (month.month == 1)
              Workout(
                templateId: 't',
                id: 'sun',
                title: 'Sunday',
                status: 'template',
                scheduledDate: DateTime(2027, 1, 3, 12),
                plan: const [],
              ),
          ],
        ),
      );
    }, const CalculateProgressWeekUseCase());
    final result = await load.execute(DateTime(2026, 12, 28), isCurrent: () => true);
    expect(months, [DateTime(2026, 12), DateTime(2027, 1)]);
    expect(result.getSuccess()!.scheduledDays, {DateTime(2027, 1, 3)});
  });

  test('An obsolete week never requests the second month', () async {
    store.history.complete(right(emptyHistory));
    var current = true;
    final months = <DateTime>[];
    final load = LoadProgressWeekUseCase(store, (month) async {
      months.add(month);
      current = false;
      return right(const HomeContent(workouts: []));
    }, const CalculateProgressWeekUseCase());
    final result = await load.execute(DateTime(2026, 12, 28), isCurrent: () => current);
    expect(months, [DateTime(2026, 12)]);
    expect(result.getFailure()!.displayableError().cancelled, isTrue);
  });

  test('History failures stop plan reads and preserve cancellation', () async {
    store.history.complete(left(const LoadStatisticsFailure.unknown(cancelled)));
    final load = LoadProgressWeekUseCase(
      store,
      (_) => fail('Unexpected month request'),
      const CalculateProgressWeekUseCase(),
    );
    final result = await load.execute(DateTime(2026, 11, 2), isCurrent: () => true);
    expect(result.getFailure()?.type, LoadProgressWeekFailureType.history);
    expect(result.getFailure()?.error, same(cancelled));
    expect(result.getFailure()!.displayableError().cancelled, isTrue);
  });

  test('A failed month does not produce a partial weekly plan', () async {
    store.history.complete(right(emptyHistory));
    final load = LoadProgressWeekUseCase(
      store,
      (_) async => left(const LoadHomeFailure.workouts(timeout)),
      const CalculateProgressWeekUseCase(),
    );
    final result = await load.execute(DateTime(2026, 11, 2), isCurrent: () => true);
    expect(result.getFailure()?.type, LoadProgressWeekFailureType.plans);
    expect(result.getFailure()?.error, same(timeout));
    expect(result.getFailure()!.displayableError().cancelled, isFalse);
  });
}
