import 'package:fitai/features/home/domain/model/failures/check_active_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/list_programs_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
import 'dart:async';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/domain/model/home_live_workout.dart';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter_test/flutter_test.dart';

class _Active extends Fake implements LoadHomeUseCase {
  @override
  Future<Either<LoadHomeFailure, Option<HomeLiveWorkout>>> live() async => right(none());

  final programIds = <String?>[];
  final requests = <Completer<Either<LoadHomeFailure, HomeContent>>>[];
  @override
  Future<Either<LoadHomeFailure, HomeContent>> execute({String? programId, required DateTime date}) {
    programIds.add(programId);
    final request = Completer<Either<LoadHomeFailure, HomeContent>>();
    requests.add(request);
    return request.future;
  }
}

class _WeeklyWorkouts extends Fake implements WorkoutRepository {
  var liveLists = 0;
  var liveDetails = 0;
  @override
  Future<Either<GetWorkoutByIdFailure, Workout>> getById(String id) async {
    expect(id, 'unscheduled');
    liveDetails++;
    return right(const Workout(templateId: 't', id: 'unscheduled', title: 'Live', status: 'in_progress', plan: []));
  }

  final requests = <(String?, int, int)>[];

  @override
  Future<Either<ListWorkoutsFailure, List<Workout>>> list({
    String? programId,
    List<String>? status,
    WorkoutListSort? sort,
    int limit = 50,
    int offset = 0,
  }) async {
    expect(status, ['in_progress']);
    expect(limit, 1);
    liveLists++;
    return right([const Workout(templateId: 't', plan: [], id: 'unscheduled', title: 'Live', status: 'in_progress')]);
  }
}

class _Programs extends Fake implements ProgramRepository {
  final response = Completer<Either<ListProgramsFailure, List<TrainingProgram>>>();
  final templates = <String, List<WorkoutTemplate>>{};

  @override
  Future<Either<LoadHomeFailure, TemplatePreview>> preview(String programId, DateTime date) async =>
      right((date: date, recommendedId: null, templates: templates[programId] ?? const <WorkoutTemplate>[]));

  int requests = 0;
  @override
  Future<Either<ListProgramsFailure, List<TrainingProgram>>> list({String? status}) {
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
  final today = DateTime(2026, 11, 29, 12);
  final activeWorkout = Workout(
    templateId: 't',
    id: 'a',
    title: 'Legs',
    status: 'in_progress',
    startedAt: today,
    plan: const [],
  );
  final completed = Workout(
    templateId: 't',
    id: 'a',
    title: 'Legs',
    status: 'finished',
    startedAt: today,
    plan: const [],
  );
  final content = HomeContent(workouts: [activeWorkout]);

  test('A rest day shows every template without a recommendation', () {
    final a = WorkoutTemplate(programId: 'p', templateId: 'a', title: 'A', plan: []);
    final state = HomePresentationViewState.initial(const HomeInitialParams()).copyWith(
      loadResult: FutureResult.success(right(HomeContent(workouts: [], templates: [a]))),
    );
    expect(state.otherWorkouts, [a]);
    expect(state.recommendedWorkouts, isEmpty);
  });

  test('Onboarding requires an active program with workouts and propagates list failures', () async {
    TrainingProgram populated(String status) => TrainingProgram(
      id: 'old',
      title: 'Completed plan',
      status: status,
      startDate: null,
      durationWeeks: 4,
      phases: [],
      counts: (total: 1, finished: 1),
    );
    const error = ApiError(type: ApiErrorType.network);
    for (final (response, expected)
        in <(Either<ListProgramsFailure, List<TrainingProgram>>, Either<CheckActiveProgramFailure, bool>)>[
          (right([]), right(false)),
          for (final status in ['draft']) (right([populated(status)]), right(false)),
          (right([populated('active')]), right(true)),
          (left(const ListProgramsFailure.unknown(error)), left(const CheckActiveProgramFailure.unknown(error))),
        ]) {
      final api = _Programs();
      final reads = HomeReads(_Active(), _History(), api);
      addTearDown(reads.close);
      final loading = reads.programs!.read();
      final decision = reads.hasActiveProgramWithWorkouts();
      api.response.complete(response);
      expect((await decision).leftMap((f) => f.error), expected.leftMap((f) => f.error));
      await loading;
      expect(api.requests, 1);
    }
  });

  test('Onboarding waits for the first workout template in an active program', () async {
    const active = TrainingProgram(
      id: 'p',
      title: 'Plan',
      status: 'active',
      startDate: null,
      durationWeeks: 4,
      phases: [],
      counts: (total: 0, finished: 0),
    );
    final api = _Programs()..response.complete(right([active]));
    final reads = HomeReads(_Active(), _History(), api);
    addTearDown(reads.close);
    expect(await reads.hasActiveProgramWithWorkouts(), right<CheckActiveProgramFailure, bool>(false));
    api.templates['p'] = [WorkoutTemplate(programId: 'p', templateId: 'a', title: 'Workout', plan: [])];
    expect(await reads.hasActiveProgramWithWorkouts(), right<CheckActiveProgramFailure, bool>(true));
  });

  test('An undated program shows its Friday workout and keeps Thursday free', () {
    final monday = DateTime(2026, 12, 7);
    final friday = DateTime(2026, 12, 11);
    const program = TrainingProgram(
      id: 'p',
      title: 'Plan',
      status: 'draft',
      startDate: null,
      durationWeeks: 4,
      phases: [],
      counts: (total: 0, finished: 0),
      weekdays: [1, 3, 5],
      templateIds: ['a', 'b', 'c', 'd'],
    );
    final templates = [
      for (final id in program.templateIds) WorkoutTemplate(programId: program.id, templateId: id, title: id, plan: []),
    ];
    final state = HomePresentationViewState(
      selectedDate: friday,
      calendarStart: monday,
      programs: some([program]),
      loadResult: FutureResult.success(right(HomeContent(workouts: [], templates: templates))),
      historyResult: FutureResult.success(right([])),
    );
    expect(state.markersForDay(friday).planned, isTrue);
    expect(state.recommendedWorkouts.single.id, 'c');
    expect(state.recommendedWorkouts.single.scheduledDate, friday);
    expect(state.otherWorkouts.map((t) => t.id), ['a', 'b', 'd']);
    expect(state.showEmptyDay, isFalse);
    final thursday = state.copyWith(selectedDate: DateTime(2026, 12, 10));
    expect(thursday.markersForDay(thursday.selectedDate).planned, isFalse);
    expect(thursday.showEmptyDay, isTrue);
    expect(program.templateOn(DateTime(2027, 1, 4), previewWeekStart: monday), 'a');
    expect(program.templateOn(DateTime(2026, 12, 14), previewWeekStart: monday), 'd');
  });

  test('Home opens the template of a draft without a start date', () async {
    const draft = TrainingProgram(
      id: 'draft',
      title: 'New plan',
      status: 'draft',
      startDate: null,
      durationWeeks: 4,
      phases: [],
      counts: (total: 0, finished: 0),
    );
    final template = WorkoutTemplate(programId: draft.id, templateId: 'first', title: 'First workout', plan: []);
    final programs = _Programs()..response.complete(right([draft]));
    final plans = _Active();
    final reads = HomeReads(plans, _History(), programs);
    addTearDown(reads.close);
    final loading = reads.load(today);
    await Future<void>.delayed(Duration.zero);
    expect(plans.programIds, [draft.id]);
    plans.requests.single.complete(right(HomeContent(workouts: [], templates: [template])));
    await loading;
    final state = HomePresentationViewState.initial(const HomeInitialParams()).copyWith(
      programs: some([draft]),
      loadResult: FutureResult.success(right(reads.active!.data!)),
    );
    expect(state.program, draft);
    expect(state.otherWorkouts, [template]);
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
      counts: (total: 3, finished: 0),
    );
    programs.response.complete(right([program]));
    await reads.programs!.available();
    expect(reads.programs!.data!.single.phases.single.title, 'Build');
    expect(reads.active?.data, isNull);
    await Future<void>.delayed(Duration.zero);
    expect(active.programIds, ['program']);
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
      counts: (total: 0, finished: 0),
    );
    programs.response.complete(right([plan('a', 'active'), plan('b', 'active')]));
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
    expect(repository.requests, isEmpty);
    expect(reads.active?.data?.workouts, isEmpty);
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
    expect(history.ranges, [(DateTime(2026, 11, 23), DateTime(2026, 11, 29))]);
    active.requests.single.complete(right(content));
    await Future.wait([splash, home]);
    await reads.load(today);
    expect(reads.active?.data, same(content));
    expect(active.requests, hasLength(1));
    expect(history.ranges, hasLength(1));
    final nextWeek = reads.load(DateTime(2026, 11, 30, 12));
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
    active.requests.last.complete(right(const HomeContent(workouts: [])));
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
    const failure = LoadHomeFailure.unknown(ApiError(type: ApiErrorType.unknown));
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
