import 'package:fitai/features/journal/list/workout_journal_view_model.dart';
import 'package:fitai/features/journal/list/workout_journal_navigator.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'dart:async';
import 'package:fitai/features/home/domain/model/home_live_workout.dart';

import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/journal/list/calendar_reads.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter_test/flutter_test.dart';

class _Plans extends Fake implements HomeReads {
  @override
  TrainingProgram? get program => null;
  @override
  int get templateRevision => 0;
  final requests = <Completer<Either<LoadHomeFailure, HomeContent>>>[];
  @override
  Future<Either<LoadHomeFailure, HomeContent>> loadMonth(DateTime month, {bool includeFinished = false}) {
    final request = Completer<Either<LoadHomeFailure, HomeContent>>();
    requests.add(request);
    return request.future;
  }
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {}

class _Muscles extends Fake implements GetCatalogMusclesUseCase {}

class _PreviewHome extends Fake implements HomeReads {
  @override
  HomeLiveWorkout? get liveWorkout => null;
  @override
  bool get closed => false;
  final requests = <DateTime, Completer<Either<LoadHomeFailure, WorkoutTemplate>>>{};

  @override
  Future<Either<LoadHomeFailure, WorkoutTemplate>> templateFor(
    String programId,
    String templateId,
    DateTime day, {
    bool force = false,
  }) {
    final request = Completer<Either<LoadHomeFailure, WorkoutTemplate>>();
    requests[day] = request;
    return request.future;
  }
}

class _Calendar extends Fake implements CalendarReads {}

class _Navigator extends Fake implements WorkoutJournalNavigator {
  final opened = <DateTime?>[];
  final returned = Completer<void>();

  @override
  Future<void> openPlan(String id, Workout? workout) {
    opened.add(workout?.scheduledDate);
    return returned.future;
  }
}

void main() {
  final first = DateTime(2026, 12);
  final today = DateTime(2026, 12, 2);
  final november = DateTime(2026, 11, 30);
  final previous = WorkoutHistory(
    templateId: 't',
    id: 'monday',
    title: 'Monday',
    startedAt: november,
    finishedAt: november,
    exercises: const [],
  );
  final plan = Workout(
    templateId: 't',
    id: 'today',
    title: 'Today',
    scheduledDate: today,
    status: 'template',
    plan: const [],
  );

  test('Changing the selected day invalidates a pending opening and repeated taps open once', () async {
    final home = _PreviewHome();
    final navigator = _Navigator();
    final vm = WorkoutJournalViewModel(
      WorkoutJournalPresentationViewState(today: today, selectedDate: today),
      navigator,
      _Calendar(),
      home,
    );
    final template = WorkoutTemplate(programId: 'p', templateId: 'A', title: 'A', plan: []);
    final CalendarWorkout card = (plan: template, id: 'A', title: 'A', done: false, summary: '', muscles: []);
    final oldOpening = vm.openWorkout(card);
    final nextDay = today.add(const Duration(days: 1));
    vm.selectDate(nextDay);
    final opening = vm.openWorkout(card);
    await vm.openWorkout(card);
    home.requests[today]!.complete(right(template));
    await oldOpening;
    expect(navigator.opened, isEmpty);
    home.requests[nextDay]!.complete(right(template));
    await Future<void>.delayed(Duration.zero);
    expect(navigator.opened, [nextDay]);
    await vm.close();
    navigator.returned.complete();
    await opening;
  });

  test('See month joins the prefetch and reuses history across the month boundary', () async {
    final plans = _Plans();
    final reads = CalendarReads(
      _History(),
      () => plans,
      _Muscles(),
      () async => (history: [previous], muscles: <CatalogMuscle>[]),
    );
    addTearDown(reads.invalidate);
    final month = reads.month(first, today);
    final pending = month.read();
    final opening = reads.month(first, today).read();
    await Future<void>.delayed(Duration.zero);
    expect(plans.requests, hasLength(1));
    plans.requests.single.complete(right(HomeContent(workouts: [plan])));
    await Future.wait([pending, opening]);
    expect(month.data?.days[2]?.single.plan, same(plan));
    expect(month.data?.days[30], isNull);
    expect(month.data?.weeklyDone, 1);
    final prior = reads.month(DateTime(2026, 11), today);
    await prior.read();
    expect(prior.data?.days[30]?.single.id, 'monday');
    await reads.month(first, today).read();
    expect(plans.requests, hasLength(1));
  });

  test('A completed request from an earlier login cannot fill the new calendar', () async {
    final plans = _Plans();
    final reads = CalendarReads(
      _History(),
      () => plans,
      _Muscles(),
      () async => (history: <WorkoutHistory>[], muscles: <CatalogMuscle>[]),
    );
    addTearDown(reads.invalidate);
    reads.select('first');
    final old = reads.month(first, today).read();
    await Future<void>.delayed(Duration.zero);
    reads.select('second');
    final current = reads.month(first, today);
    final fresh = current.read();
    await Future<void>.delayed(Duration.zero);
    plans.requests.last.complete(right(const HomeContent(workouts: [])));
    await fresh;
    plans.requests.first.complete(right(HomeContent(workouts: [plan])));
    await old;
    expect(current.data?.days, isEmpty);
  });
}
