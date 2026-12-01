import 'package:fitai/uikit/components/calendar/calendar_day_item.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'dart:convert';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';

import 'package:flutter/services.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/home/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_navigator.dart';
import 'package:fitai/features/home/home/home_page.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Repository extends Fake implements WorkoutRepository {
  bool finished = false;
  int reads = 0;
  Workout get workout {
    final day = DateTime.now();
    final now = DateTime(day.year, day.month, day.day, 12);
    return Workout(
      id: 'one',
      title: 'Legs',
      plan: const [],
      status: finished ? 'finished' : 'in_progress',
      scheduledDate: now.subtract(const Duration(days: 1)),
      startedAt: now.subtract(const Duration(minutes: 52)),
      finishedAt: finished ? now : null,
    );
  }

  @override
  Future<Either<ApiError, List<WorkoutSummary>>> list({
    List<String>? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    int limit = 50,
    int offset = 0,
  }) async {
    if (status?.length == 1) return right([if (!finished) workout]);
    expect(status, ['scheduled', 'in_progress']);
    reads++;
    return right([if (status!.contains(workout.status)) workout]);
  }

  @override
  Future<Either<ApiError, Workout>> getById(String id) async => right(workout);
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  _History(this.repo);
  final _Repository repo;

  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> execute({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    expect(fromDate, DateTime(toDate.year, toDate.month, toDate.day - toDate.weekday + 1));
    final w = repo.workout;
    return right([
      if (repo.finished)
        WorkoutHistory(
          id: w.id,
          title: w.title,
          startedAt: w.startedAt!,
          finishedAt: w.finishedAt!,
          exercises: const [],
        ),
    ]);
  }
}

class _Navigator extends Fake implements HomeNavigator {
  String? opened;
  @override
  void openCompletedWorkout(String id) => opened = id;
}

class _Progress extends Fake implements LoadExerciseProgressUseCase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final entry in manifest) {
      final family = entry['family'] as String;
      if (!{
        FontFamily.onest,
        FontFamily.firaSansExtraCondensed,
        FontFamily.sora,
        FontFamily.barlowCondensed,
      }.contains(family)) {
        continue;
      }
      final loader = FontLoader(family);
      for (final font in entry['fonts']) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });
  test('Overnight workouts belong to the local start day', () {
    final start = DateTime(2026, 11, 22, 23, 50);
    final workout = WorkoutSummary(
      id: 'overnight',
      title: 'Late workout',
      status: 'finished',
      startedAt: start.toUtc(),
      finishedAt: DateTime(2026, 11, 23, 0, 20).toUtc(),
    );
    expect(homeWorkoutDate(workout), start);
  });
  for (final coldStart in [true, false]) {
    testWidgets(
      coldStart
          ? 'App launch shows a previously completed workout'
          : 'Returning to retained Home reloads the completed workout',
      (tester) async {
        final repo = _Repository()..finished = coldStart;
        final navigator = _Navigator();
        final vm = HomeViewModel(
          HomePresentationViewState.initial(const HomeInitialParams()),
          navigator,
          HomeReads(LoadHomeUseCase(repo), _History(repo)),
          CreateWorkoutUseCase(repo),
          GetWorkoutByIdUseCase(repo),
          _Progress(),
        );
        getIt.registerFactoryParam<HomeViewModel, HomeInitialParams, dynamic>((_, _) => vm);
        addTearDown(() => getIt.unregister<HomeViewModel>());
        final router = GoRouter(
          initialLocation: HomeRoute.path,
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (_, _, shell) => shell,
              branches: [
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: HomeRoute.path,
                      name: HomeRoute.name,
                      builder: (_, _) => const HomePage(initialParams: HomeInitialParams()),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [GoRoute(path: '/journal', builder: (_, _) => const SizedBox())],
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(393, 1700);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(MaterialApp.router(theme: fitTheme(), routerConfig: router));
        await tester.pumpAndSettle();
        if (!coldStart) {
          expect(find.text('RESUME'), findsOneWidget);
          expect(find.textContaining('DONE · '), findsNothing);
          router.go('/journal');
          await tester.pumpAndSettle();
          repo.finished = true;
          router.go(HomeRoute.path);
          await tester.pumpAndSettle();
          expect(repo.reads, 2);
        }
        expect(find.textContaining('DONE · '), findsOneWidget);
        expect(find.text('RESUME'), findsNothing);
        expect(find.text('52 min'), findsOneWidget);
        expect(vm.state.otherWorkouts, isEmpty);
        await tester.tap(find.textContaining('DONE · '));
        expect(navigator.opened, 'one');
        final otherDay = find.byWidgetPredicate((w) => w is CalendarDayItem && !w.isToday).first;
        final pill = tester.widget<CalendarDayItem>(otherDay);
        final monday = vm.state.calendarStart;
        final selected = List.generate(
          7,
          (i) => DateTime(monday.year, monday.month, monday.day + i),
        ).firstWhere((d) => d.day.toString() == pill.day);
        await tester.tap(otherDay);
        await tester.pumpAndSettle();
        const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
        expect(find.text('${pill.weekday}, ${months[selected.month - 1]} ${selected.day}'), findsOneWidget);
        expect(find.text('NO WORKOUT'), findsOneWidget);
        expect(find.textContaining('DONE · '), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
