import 'package:dio/dio.dart';
import 'package:fitai/features/catalog/data/dio_catalog_repository.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercise_alternatives_use_case.dart';
import 'package:fitai/features/workouts/data/dio_exercise_repository.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_exercise_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/preview_replacement_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/replace_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_navigator.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_page.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_view_model.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'workout_template_contract_test.dart' show api;
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_page.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_navigator.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_view_model.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_page.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/data/pending_workout_starts.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercises_use_case.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/data/mappers/workout_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/remove_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/swap_superset_exercises_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_navigator.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Workouts extends Fake implements WorkoutRepository {
  int reads = 0;
  String status = 'in_progress';
  @override
  Future<Either<GetWorkoutByIdFailure, Workout>> getById(String id) async {
    reads++;
    return right(
      Workout(
        templateId: 't',
        id: id,
        title: 'Legs',
        status: status,
        plan: status == 'finished'
            ? const [PlannedExercise(id: 'plan', exerciseId: 'deleted', position: 0, sets: [])]
            : const [],
      ),
    );
  }
}

class _Navigator extends Fake implements AppNavigator {
  final completedIds = <String>[];
  @override
  void replace(String location, {Object? extra}) {
    expect(location, WorkoutJournalDetailsRoute.path);
    completedIds.add((extra as WorkoutJournalDetailsInitialParams).workoutId);
  }
}

class _Watch extends Fake implements WatchSync {}

class _Cache extends Fake implements ExerciseVideoCache {}

class _Catalog extends Fake implements CatalogRepository {}

void main() {
  testWidgets('Opening a replaced duplicate from its badge or row restores its own progress and starts on Overview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _Workouts();
    final watch = _Watch();
    Map<String, dynamic> response(String first) => {
      'id': 'legs',
      'template_id': 't',
      'title': 'Legs',
      'status': 'in_progress',
      'started_at_ms': 1000,
      'plan': [
        for (final i in [0, 1])
          {
            'id': 'row$i',
            'exercise_id': i == 0 ? first : 'original',
            'position': i,
            'superset_id': 'pair',
            'sets': [
              for (final j in [0, 1, 2]) {'id': 'set$i-$j', 'position': j, 'set_kind': 'working', 'reps': 10 + j},
            ],
          },
      ],
      'executions': [
        {
          'id': 'x',
          'planned_exercise_id': 'row1',
          'actual_exercise_id': 'actual',
          'outcome': 'performed',
          'sets': [
            {'id': 'xs', 'planned_set_id': 'set1-0', 'outcome': 'performed', 'reps': 8},
          ],
        },
      ],
      'exercises': [
        for (final id in ['original', 'actual'])
          {
            'id': id,
            'name': id,
            'measurement_type': 'reps',
            'category_id': 1,
            'muscles': [],
            'instruction_text': '1. $id step',
            'warning': '$id caution',
          },
      ],
    };
    final workout = WorkoutJsonMapper.map(response('actual'));
    final params = WorkoutOverviewInitialParams.fromWorkout(workout);
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => WorkoutOverviewPage(initialParams: params),
        ),
        GoRoute(
          path: WorkoutReplaceExerciseRoute.path,
          builder: (_, state) => WorkoutReplaceExercisePage(
            initialParams: WorkoutReplaceExerciseInitialParams.fromRouteExtra(state.extra),
          ),
        ),
        GoRoute(
          path: ExerciseViewerRoute.path,
          builder: (_, state) =>
              ExerciseViewerPage(initialParams: ExerciseViewerInitialParams.fromRouteExtra(state.extra)),
        ),
      ],
    );
    final navigation = AppNavigator(router);
    final model = WorkoutOverviewViewModel(
      WorkoutOverviewPresentationViewState.initial(params),
      params,
      WorkoutOverviewNavigator(navigation),
      LoadWorkoutOverviewUseCase(repository),
      StartWorkoutUseCase(repository, watch, PendingWorkoutStarts('test')),
      watch,
      ExerciseVideoWarmup(_Cache()),
      SwapSupersetExercisesUseCase(ReorderWorkoutExercisesUseCase(repository), LoadWorkoutOverviewUseCase(repository)),
      RemovePlannedExerciseUseCase(repository),
      GetCatalogExercisesUseCase(_Catalog()),
      AddPlannedExerciseUseCase(repository),
    );
    getIt.registerFactoryParam<WorkoutOverviewViewModel, WorkoutOverviewInitialParams, dynamic>((_, _) => model);
    getIt.registerFactoryParam<ExerciseViewerViewModel, ExerciseViewerInitialParams, dynamic>(
      (p, _) => ExerciseViewerViewModel(
        ExerciseViewerPresentationViewState.initial(p),
        p,
        ExerciseViewerNavigator(navigation),
      ),
    );
    final calls = <RequestOptions>[];
    final service = api((request) {
      calls.add(request);
      return Response(
        requestOptions: request,
        statusCode: 200,
        data: request.method == 'GET'
            ? [
                {'id': 'original', 'name': 'Original', 'measurement_type': 'reps', 'position': 0},
                {'id': 'bridge', 'name': 'Hip bridge', 'measurement_type': 'reps', 'position': 1, 'equipment': ''},
                {'id': 'thrust', 'name': 'Hip thrust', 'measurement_type': 'reps', 'position': 2},
              ]
            : response('original'),
      );
    });
    final workouts = DioWorkoutRepository(service);
    getIt.registerFactoryParam<WorkoutReplaceExerciseViewModel, WorkoutReplaceExerciseInitialParams, dynamic>(
      (p, _) => WorkoutReplaceExerciseViewModel(
        WorkoutReplaceExercisePresentationViewState.initial(p),
        p,
        WorkoutReplaceExerciseNavigator(navigation),
        GetCatalogExerciseAlternativesUseCase(DioCatalogRepository(service)),
        GetExerciseByIdUseCase(DioExerciseRepository(service)),
        ReplacePlannedExerciseUseCase(workouts),
        PreviewReplacementUseCase(workouts),
      ),
    );
    addTearDown(getIt.reset);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder.hitTestable());
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Exercise actions').last);
    expect(find.byType(ExerciseViewerPage), findsNothing);
    expect(navigation.canPop, isTrue);
    navigation.pop();
    await tester.pumpAndSettle();
    await tap(find.text('A2'));
    expect(find.text('SUPERSET 1 · ROUND 2 OF 3'), findsOneWidget);
    final title = tester.widget<WorkoutVideoTitle>(find.byType(WorkoutVideoTitle));
    expect(title.chips.singleWhere((c) => c.current).badge, 'A2');
    expect(title.chips.last.label, 'actual 11 reps');
    await tap(find.text('Technique'));
    await tap(find.text('Technique tips'));
    expect(find.text('actual step'), findsOneWidget);
    expect(find.text('actual caution'), findsOneWidget);
    expect(find.text('original step'), findsNothing);
    await tap(find.byTooltip('Collapse to video'));
    await tester.pumpAndSettle();
    await tap(find.byTooltip('Back to exercises'));
    await tap(find.text('actual').last);
    expect(tester.widget<WorkoutVideoModeSelector>(find.byType(WorkoutVideoModeSelector)).technique, isFalse);
    expect(find.text('SUPERSET 1 · ROUND 2 OF 3'), findsOneWidget);
    await tap(find.byTooltip('Back to exercises'));
    await tap(find.text('A1'));
    expect(find.text('SUPERSET 1 · ROUND 1 OF 3'), findsOneWidget);
    await tap(find.byTooltip('Exercise actions'));
    await tap(find.text('Replace exercise'));
    expect(find.text('REPLACE · SUPERSET 1 · A1'), findsOneWidget);
    await tap(find.text('Original'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(calls.map((r) => r.method), ['GET']);
    await tap(find.byTooltip('Exercise actions').first);
    await tap(find.text('Replace exercise'));
    final similar = find.text('SIMILAR · FITS YOUR EQUIPMENT');
    expect(similar, findsOneWidget);
    await tester.enterText(find.byType(TextField), 'hip');
    await tester.pumpAndSettle();
    expect(find.text('2 RESULTS'), findsOneWidget);
    expect(find.text('BEST MATCH'), findsNothing);
    expect(similar, findsNothing);
    await tester.enterText(find.byType(TextField), 'missing');
    await tester.pumpAndSettle();
    expect(find.text('No exercises found'), findsOneWidget);
    await tap(find.byTooltip('Clear'));
    expect(similar, findsOneWidget);
    await tap(find.text('Original'));
    await tap(find.byType(CupertinoSwitch));
    await tap(find.text('REPLACE'));
    expect(calls.map((r) => r.method), ['GET', 'GET', 'PUT']);
    expect(calls.last.path, '/api/v1/workouts/legs/planned-exercises/row0');
    expect(calls.last.data, {'exercise_id': 'original', 'use_in_future_workouts': true});
    expect(model.state.exercises.map((item) => item.exercise.id), ['original', 'actual']);
    expect(model.state.workout!.executions.single.sets.single.id, 'xs');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('overview stays open for unfinished workouts and replaces itself once when finished', () async {
    final repository = _Workouts();
    final navigation = _Navigator();
    final watch = _Watch();
    final listed = WorkoutJsonMapper.mapList([
      {
        'id': 'legs',
        'template_id': 't',
        'title': 'Legs',
        'status': 'in_progress',
        'started_at_ms': 1000,
        'plan': [
          {
            'id': 'p',
            'exercise_id': 'e',
            'position': 0,
            'sets': [
              {'id': 's', 'position': 0, 'set_kind': 'working'},
            ],
          },
        ],
        'executions': [
          {
            'id': 'x',
            'planned_exercise_id': 'p',
            'outcome': 'performed',
            'sets': [
              {'id': 'xs', 'planned_set_id': 's', 'outcome': 'performed', 'reps': 8},
            ],
          },
        ],
        'exercises': [
          {'id': 'e', 'name': 'Squat', 'measurement_type': 'reps', 'category_id': 1, 'muscles': []},
        ],
      },
    ]).single;
    final params = WorkoutOverviewInitialParams.fromWorkout(listed);
    final model = WorkoutOverviewViewModel(
      WorkoutOverviewPresentationViewState.initial(params),
      params,
      WorkoutOverviewNavigator(navigation),
      LoadWorkoutOverviewUseCase(repository),
      StartWorkoutUseCase(repository, watch, PendingWorkoutStarts('test')),
      watch,
      ExerciseVideoWarmup(_Cache()),
      SwapSupersetExercisesUseCase(ReorderWorkoutExercisesUseCase(repository), LoadWorkoutOverviewUseCase(repository)),
      RemovePlannedExerciseUseCase(repository),
      GetCatalogExercisesUseCase(_Catalog()),
      AddPlannedExerciseUseCase(repository),
    );
    addTearDown(model.close);
    model.initialize();
    expect(model.state.workout, same(listed));
    expect(model.state.exercises.single.exercise.name, 'Squat');
    expect(listed.executions.single.sets.single.repetitions, 8);
    expect(repository.reads, 0);
    await model.load();
    expect(model.state.workout?.status, 'in_progress');
    expect(navigation.completedIds, isEmpty);
    repository.status = 'finished';
    await Future.wait([model.load(), model.load()]);
    expect(navigation.completedIds, ['legs']);
    expect(model.state.workout?.status, isNot('finished'));
  });
}
