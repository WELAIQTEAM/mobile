import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/journal/list/calendar_reads.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter_test/flutter_test.dart';

class _Plans extends Fake implements LoadHomeUseCase {
  final requests = <Completer<Either<HomeFailure, HomeContent>>>[];
  @override
  Future<Either<HomeFailure, HomeContent>> loadMonth(DateTime month, {bool includeFinished = false}) {
    final request = Completer<Either<HomeFailure, HomeContent>>();
    requests.add(request);
    return request.future;
  }
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {}

class _Muscles extends Fake implements GetCatalogMusclesUseCase {}

void main() {
  final first = DateTime(2026, 12);
  final today = DateTime(2026, 12, 2);
  final november = DateTime(2026, 11, 30);
  final previous = WorkoutHistory(
    id: 'monday',
    title: 'Monday',
    startedAt: november,
    finishedAt: november,
    exercises: const [],
  );
  final plan = Workout(id: 'today', title: 'Today', scheduledDate: today, status: 'scheduled', plan: const []);

  test('See month joins the prefetch and reuses history across the month boundary', () async {
    final plans = _Plans();
    final reads = CalendarReads(
      _History(),
      plans,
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
      plans,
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
