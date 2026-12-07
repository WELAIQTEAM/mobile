import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/services.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/model/failures/get_catalog_muscles_failure.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/dependency_injection/feature_component.dart' as progress;
import 'package:fitai/features/progress/domain/model/failures/list_exercise_progress_sets_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_exercise_progress_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';
import 'package:fitai/features/progress/progress/progress_page.dart';
import 'package:fitai/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements ProgressRepository {
  static const exercise = ExerciseProgress(
    id: 'deadlift',
    name: 'Romanian deadlift',
    metric: ProgressMetric(type: 'weight', unit: 'kg'),
    chart: [],
  );
  final requests = <(String, ProgressPeriod)>[];
  @override
  Future<Either<LoadProgressSummaryFailure, ProgressSummary>> summary(ProgressPeriod period) async =>
      right(const ProgressSummary(range: ProgressRange(fromMs: 0, toMs: 1), totalLiftedKg: 0, chart: [], best: []));
  @override
  Future<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>> exercises(
    ProgressPeriod period, {
    String? cursor,
  }) async => right(const ProgressPageData(items: [exercise]));
  @override
  Future<Either<LoadExerciseProgressFailure, ExerciseProgressDetails>> details(
    String exerciseId,
    ProgressPeriod period,
  ) async {
    requests.add((exerciseId, period));
    return right(const ExerciseProgressDetails(exercise: exercise, workoutCount: 0));
  }

  @override
  Future<Either<ListExerciseProgressSetsFailure, ProgressPageData<ProgressSet>>> sets(
    String exerciseId,
    ProgressPeriod period, {
    String? cursor,
  }) async => right(const ProgressPageData(items: []));
}

class _Workouts extends Fake implements WorkoutRepository {
  @override
  Future<Either<ListWorkoutsFailure, List<Workout>>> list({
    String? programId,
    List<String>? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    WorkoutListSort? sort,
    int limit = 50,
    int offset = 0,
  }) async => right([]);
}

class _Home extends Fake implements LoadHomeUseCase {}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> loadRange(int start, int end) async => right([]);
}

class _Muscles extends Fake implements GetCatalogMusclesUseCase {
  @override
  Future<Either<GetCatalogMusclesFailure, List<CatalogMuscle>>> execute() async => right([]);
}

void main() {
  testWidgets('An exercise opens its own history, loads all sessions and returns to Progress', (tester) async {
    for (final (family, file) in [
      (FontFamily.onest, 'Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file'))).load();
    }
    final router = createAppRouter();
    final repository = _Repository();
    getIt.pushNewScope();
    addTearDown(getIt.popScope);
    addTearDown(router.dispose);
    progress.configureDependencies();
    await getIt.unregister<ProgressRepository>();
    getIt
      ..registerSingleton<HomeReadSession>(HomeReadSession(() => HomeReads(_Home(), _History())))
      ..registerSingleton<WorkoutRepository>(_Workouts())
      ..registerSingleton<ProgressRepository>(repository)
      ..registerSingleton<AppNavigator>(AppNavigator(router))
      ..registerSingleton<LoadWorkoutHistoryUseCase>(_History())
      ..registerSingleton<GetCatalogMusclesUseCase>(_Muscles());
    router.go(ProgressRoute.path);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    final link = find.text('All exercises');
    await tester.scrollUntilVisible(link, 300, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(link), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AllExercisesRoute.path);
    await tester.tap(find.text('A–Z'));
    await tester.pumpAndSettle();
    final row = find.text('Romanian deadlift');
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, ExerciseProgressRoute.path);
    expect(find.text('ROMANIAN DEADLIFT'), findsOneWidget);
    expect(repository.requests, [('deadlift', ProgressPeriod.allTime)]);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AllExercisesRoute.path);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressPage), findsOneWidget);
    expect(router.state.uri.path, ProgressRoute.path);
  });
}
