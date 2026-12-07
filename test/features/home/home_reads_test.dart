import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
import 'dart:async';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/domain/model/home_live_workout.dart';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/home/data/programs_api.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter_test/flutter_test.dart';

class _Active extends Fake implements LoadHomeUseCase {
  @override
  Future<Either<HomeFailure, Option<HomeLiveWorkout>>> live() async => right(none());

  final pages = <(String, int)>[];
  @override
  Future<Either<HomeFailure, List<Workout>>> availablePage(String programId, int offset) async {
    pages.add((programId, offset));
    return right([
      for (var i = 0; i < (offset == 0 ? 10 : 1); i++)
        Workout(id: '$programId-${offset + i}', title: 'Workout', status: 'scheduled', plan: const []),
    ]);
  }

  final programIds = <String?>[];
  final requests = <Completer<Either<HomeFailure, HomeContent>>>[];
  @override
  Future<Either<HomeFailure, HomeContent>> execute({String? programId, required DateTime weekStart}) {
    programIds.add(programId);
    final request = Completer<Either<HomeFailure, HomeContent>>();
    requests.add(request);
    return request.future;
  }
}

class _WeeklyWorkouts extends Fake implements WorkoutRepository {
  var liveLists = 0;
  var liveDetails = 0;
  @override
  Future<Either<ApiError, Workout>> getById(String id) async {
    expect(id, 'unscheduled');
    liveDetails++;
    return right(const Workout(id: 'unscheduled', title: 'Live', status: 'in_progress', plan: []));
  }

  final requests = <(String?, int, int)>[];

  @override
  Future<Either<ListWorkoutsFailure, List<Workout>>> list({
    String? programId,
    List<String>? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    WorkoutListSort? sort,
    int limit = 50,
    int offset = 0,
  }) async {
    if (status?.length == 1) {
      expect(status, ['in_progress']);
      expect(limit, 1);
      liveLists++;
      return right([const Workout(plan: [], id: 'unscheduled', title: 'Live', status: 'in_progress')]);
    }
    expect(status, ['scheduled', 'in_progress']);
    expect(scheduledFrom, DateTime(2026, 12, 28));
    expect(scheduledTo, DateTime(2027, 1, 3));
    requests.add((programId, limit, offset));
    return right([
      if (offset == 50) const Workout(plan: [], id: 'last', title: 'Last', status: 'scheduled'),
      if (offset == 0)
        for (var i = 0; i < 50; i++) Workout(plan: const [], id: '$i', title: 'Workout $i', status: 'scheduled'),
    ]);
  }
}

class _Programs extends Fake implements ProgramsApi {
  final response = Completer<Either<ApiError, List<TrainingProgram>>>();
  int requests = 0;
  @override
  Future<Either<ApiError, List<TrainingProgram>>> list({String? status}) {
    requests++;
    return response.future;
  }
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  final ranges = <(DateTime, DateTime)>[];
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> execute({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    ranges.add((fromDate, toDate));
    return right([]);
  }
}

void main() {
  final today = DateTime(2026, 11, 29);
  final activeWorkout = Workout(id: 'a', title: 'Legs', status: 'in_progress', startedAt: today, plan: const []);
  final completed = Workout(id: 'a', title: 'Legs', status: 'finished', startedAt: today, plan: const []);
  final content = HomeContent(workouts: [activeWorkout]);

  test('Selecting another day reuses available pages and hides its featured workouts', () {
    Workout session(String id, DateTime? date) =>
        Workout(id: id, title: id, status: 'scheduled', scheduledDate: date, plan: const []);
    final next = DateTime(today.year, today.month, today.day + 1);
    final a = session('today', today), b = session('tomorrow', next);
    final available = [session('past', DateTime(2025)), a, b, session('undated', null)];
    final state = HomePresentationViewState.initial(const HomeInitialParams()).copyWith(
      selectedDate: today,
      loadResult: FutureResult.success(right(HomeContent(workouts: [a, b]))),
      available: available,
    );
    expect(state.otherWorkouts.map((w) => w.id), ['past', 'tomorrow', 'undated']);
    expect(state.copyWith(selectedDate: next).otherWorkouts.map((w) => w.id), ['past', 'today', 'undated']);
  });

  test('The prefetched program and phases are available while weekly workouts are still loading', () async {
    final programs = _Programs();
    final active = _Active();
    final reads = HomeReads(active, _History(), programs);
    addTearDown(reads.close);
    final prefetch = reads.load(today);
    final home = reads.load(today);
    final program = TrainingProgram(
      id: 'program',
      title: 'Strength',
      status: 'active',
      startDate: today,
      durationWeeks: 4,
      phases: const [(title: 'Build', durationWeeks: 4)],
      counts: (total: 3, finished: 0, skipped: 0),
    );
    programs.response.complete(right([program]));
    await reads.programs!.available();
    expect(reads.programs!.data!.single.phases.single.title, 'Build');
    expect(reads.active?.data, isNull);
    await Future<void>.delayed(Duration.zero);
    expect(active.programIds, ['program']);
    expect(active.pages, [('program', 0)]);
    expect(reads.available, hasLength(10));
    await Future.wait([reads.loadMoreAvailable(), reads.loadMoreAvailable()]);
    expect(active.pages, [('program', 0), ('program', 10)]);
    expect(reads.available.last.id, 'program-10');
    expect(reads.canLoadAvailable, isFalse);
    active.requests.single.complete(right(content));
    await Future.wait([prefetch, home]);
    await reads.load(today);
    expect(programs.requests, 1);
  });

  test('Switching programs fences a slow response from the previous program', () async {
    final programs = _Programs(), plans = _Active();
    final reads = HomeReads(plans, _History(), programs);
    addTearDown(reads.close);
    final initial = reads.load(today);
    TrainingProgram plan(String id, String status) => TrainingProgram(
      id: id,
      title: id,
      status: status,
      startDate: today,
      durationWeeks: 1,
      phases: const [],
      counts: (total: 0, finished: 0, skipped: 0),
    );
    programs.response.complete(right([plan('a', 'active'), plan('b', 'scheduled')]));
    await programs.response.future;
    await Future<void>.delayed(Duration.zero);
    final switching = reads.selectProgram('b');
    await Future<void>.delayed(Duration.zero);
    expect(plans.programIds, ['a', 'b']);
    plans.requests.last.complete(right(const HomeContent(workouts: [])));
    await switching;
    plans.requests.first.complete(right(content));
    await initial;
    expect(reads.active!.data!.workouts, isEmpty);
  });

  test('Splash and Home share ordered weekly pages and fetch the live workout separately', () async {
    final repository = _WeeklyWorkouts();
    final reads = HomeReads(LoadHomeUseCase(repository), _History());
    addTearDown(reads.close);
    final now = DateTime(2027, 1, 1);
    await Future.wait([reads.load(now), reads.load(now)]);
    await reads.load(now);
    expect(repository.liveLists, 1);
    expect(repository.liveDetails, 0);
    expect(reads.liveWorkout?.workout.id, 'unscheduled');
    expect(repository.requests, [
      for (final offset in [0, 50]) (null, 50, offset),
    ]);
    expect(reads.active?.data?.workouts.map((w) => w.id), [for (var i = 0; i < 50; i++) '$i', 'last']);
  });

  test('Splash and Home join both reads, including a warm mount and a changed history range', () async {
    final active = _Active();
    final history = _History();
    final reads = HomeReads(active, history);
    addTearDown(reads.close);
    final splash = reads.load(today);
    final home = reads.load(today.add(const Duration(hours: 2)));
    await Future<void>.delayed(Duration.zero);
    expect(active.requests, hasLength(1));
    expect(history.ranges, [(DateTime(2026, 11, 23), today)]);
    active.requests.single.complete(right(content));
    await Future.wait([splash, home]);
    await reads.load(today);
    expect(reads.active?.data, same(content));
    expect(active.requests, hasLength(1));
    expect(history.ranges, hasLength(1));
    final nextWeek = reads.load(DateTime(2026, 11, 30));
    await Future<void>.delayed(Duration.zero);
    active.requests.last.complete(right(content));
    await nextWeek;
    expect(history.ranges.last, (DateTime(2026, 11, 30), DateTime(2026, 11, 30)));
    expect(active.requests, hasLength(2));
  });

  test('finish fences an outstanding GET and filters a lagging replica', () async {
    final active = _Active();
    final reads = HomeReads(active, _History());
    addTearDown(reads.close);
    final old = reads.load(today);
    await Future<void>.delayed(Duration.zero);
    reads.finished(completed, now: today);
    expect(reads.awaitingHistory['a'], same(completed));
    expect(reads.active?.data, isNull);
    await Future<void>.delayed(Duration.zero);
    expect(active.requests, hasLength(2));
    final fresh = reads.load(today);
    active.requests.last.complete(right(content));
    await fresh;
    expect(reads.active?.data!.workouts, isEmpty);
    active.requests.first.complete(right(content));
    await old;
    expect(reads.active?.data!.workouts, isEmpty);
  });

  test('refresh keeps successful data and permits retry after a typed failure', () async {
    final active = _Active();
    final reads = HomeReads(active, _History());
    addTearDown(reads.close);
    final first = reads.load(today);
    await Future<void>.delayed(Duration.zero);
    active.requests.single.complete(right(content));
    await first;
    final refresh = reads.load(today, force: true);
    await Future<void>.delayed(Duration.zero);
    const failure = HomeFailure(HomeFailureType.workouts);
    active.requests.last.complete(left(failure));
    await refresh;
    expect(reads.active?.data, same(content));
    expect(reads.active?.failure, same(failure));
    final retry = reads.load(today);
    await Future<void>.delayed(Duration.zero);
    expect(active.requests, hasLength(3));
    active.requests.last.complete(right(const HomeContent(workouts: [])));
    await retry;
    expect(reads.active?.failure, isNull);
    expect(reads.active?.data!.workouts, isEmpty);
  });

  test('late read and finish from a previous login cannot update a new login of the same account', () async {
    final active = _Active();
    final session = HomeReadSession(() => HomeReads(active, _History()))..select('user');
    final previous = session.reads;
    final pending = previous.load(today);
    await Future<void>.delayed(Duration.zero);
    session.select(null);
    session.select('user');
    addTearDown(session.reads.close);
    previous.finished(completed);
    active.requests.single.complete(right(content));
    await pending;
    expect(session.reads.active?.data, isNull);
    expect(session.reads.awaitingHistory, isEmpty);
  });
}
