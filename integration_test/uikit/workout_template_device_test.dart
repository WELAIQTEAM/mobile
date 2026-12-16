import 'package:fitai/features/workouts/data/pending_workout_starts.dart';
import 'dart:async';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_layout.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:dio/dio.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/dependency_injection/app_component.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Watch extends Fake implements WatchSync {
  @override
  Future<void> startWorkout(Workout workout) async {}
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Prefetched template opens twice, starts independent sessions and keeps original targets', (
    tester,
  ) async {
    final today = DateTime.now().toUtc().toIso8601String().split('T').first;
    const exercise = {
      'id': 'squat',
      'name': 'Squat',
      'measurement_type': 'reps_weight',
      'category_id': 1,
      'muscles': [],
    };
    final alternative = {...exercise, 'id': 'press', 'name': 'Leg press'};
    var previewReads = 0, starts = 0, finished = 0, sourceReads = 0;
    Object? replacementPreview;
    final calls = <String>[];
    Map<String, dynamic> template({required bool adjusted}) => {
      'id': 't',
      'program_id': 'p',
      'title': 'Fixture workout',
      'exercises': [
        {
          'template_exercise_id': 'row',
          'exercise_id': 'squat',
          'rest_seconds': 90,
          'sets': [
            for (var i = 0; i < 2; i++)
              {'set_kind': 'working', 'reps': adjusted && i == 0 ? 10 : 8, 'weight_kg': adjusted && i == 0 ? 45 : 40},
          ],
        },
        {
          'template_exercise_id': 'row2',
          'exercise_id': 'squat',
          'rest_seconds': 30,
          'sets': [
            {'set_kind': 'working', 'reps': 5, 'weight_kg': 20},
          ],
        },
      ],
    };
    Map<String, dynamic> session(String status) => {
      'id': 'w$starts',
      'program_id': 'p',
      'template_id': 't',
      'title': 'Fixture workout',
      'status': status,
      'started_at_ms': DateTime.now().millisecondsSinceEpoch,
      'executions': [],
      'exercises': [exercise, if (starts == 2) alternative],
      'plan': [
        {
          'id': 'plan$starts',
          'exercise_id': 'squat',
          'position': starts == 2 ? 1 : 0,
          'sets': [
            for (var i = 0; i < 2; i++)
              {
                'id': 'set$starts-$i',
                'position': i,
                'set_kind': 'working',
                'reps': starts > 1 && i == 0 ? 10 : 8,
                'target_weight_kg': starts > 1 && i == 0 ? 45 : 40,
              },
          ],
        },
        {
          'id': 'extra$starts',
          'position': starts == 2 ? 0 : 1,
          'exercise_id': starts == 2 ? 'press' : 'squat',
          'sets': [
            {'id': 'extra-set$starts', 'position': 0, 'set_kind': 'working', 'reps': 5, 'target_weight_kg': 20},
          ],
        },
      ],
    };
    final gate = Completer<void>();
    final dio = DioService(
      client: Dio(BaseOptions(baseUrl: 'https://fixture.invalid')),
      interceptors: [
        InterceptorsWrapper(
          onRequest: (r, handler) async {
            final path = r.path.replaceFirst('/api/v1', '');
            calls.add('${r.method} $path');
            Object data = [];
            var status = 200;
            switch ((r.method, path)) {
              case ('GET', '/programs'):
                data = [
                  {
                    'id': 'p',
                    'title': 'Fixture',
                    'status': 'active',
                    'start_date': today,
                    'duration_weeks': 4,
                    'schedule': {
                      'weekdays': [1, 3, 5],
                      'template_ids': ['t'],
                    },
                    'phases': [],
                    'counts': {'total': finished, 'finished': finished},
                  },
                ];
              case ('GET', '/programs/p/workout-templates'):
                previewReads++;
                data = {
                  'date': r.queryParameters['date'],
                  'recommended_template_id': 't',
                  'templates': [template(adjusted: finished > 0)],
                };
              case ('GET', '/programs/p/workout-templates/t'):
                sourceReads++;
                data = template(adjusted: false);
              case ('GET', '/exercises/squat/alternatives'):
                data = [
                  {...alternative, 'position': 0},
                ];
              case ('GET', '/exercises/press'):
                data = alternative;
              case ('POST', '/workouts/replacement-preview'):
                replacementPreview = r.data;
                data = {
                  'template_exercise_id': 'row2',
                  'exercise_id': 'press',
                  'rest_seconds': 30,
                  'sets': [
                    {'set_kind': 'working', 'reps': 5, 'weight_kg': 20},
                  ],
                };
              case ('GET', '/exercises/squat'):
                data = exercise;
              case ('GET', '/workouts'):
                data = [if (starts > finished) session('in_progress')];
              case ('POST', '/workouts'):
                expect(r.data, {
                  'template_id': 't',
                  if (starts == 1) ...{
                    'replacements': [
                      {'template_exercise_id': 'row2', 'exercise_id': 'press'},
                    ],
                    'exercise_order': ['row2', 'row'],
                  },
                });
                expect(r.headers['Idempotency-Key'], isNotEmpty);
                starts++;
                await gate.future;
                status = 201;
                data = session('in_progress');
              case ('POST', '/workouts/w1/planned-exercises/plan1/sets'):
                expect(r.data['set']['planned_set_id'], 'set1-0');
                expect(r.data['set']['reps'], 10);
                expect(r.data['set']['weight_kg'], 45);
                data = {'id': 'logged'};
              case ('POST', '/workouts/w1/finish'):
                expect(r.data['skip_planned_set_ids'], ['set1-1']);
                finished++;
                data = session('finished');
              case ('GET', '/workouts/w2'):
                data = session('in_progress');
            }
            handler.resolve(Response(requestOptions: r, statusCode: status, data: data));
          },
        ),
      ],
    );
    configureDependencies(
      apiEndpoints: ApiEndpoints.development(),
      sharedPreferences: await SharedPreferences.getInstance(),
    );
    await getIt.unregister<DioService>();
    getIt.registerSingleton(dio);
    await getIt.unregister<WatchSync>();
    getIt.registerSingleton<WatchSync>(_Watch());
    getIt<PendingWorkoutStarts>().select('fixture');
    final homeSession = getIt<HomeReadSession>()..select('fixture');
    final home = homeSession.reads;
    await Future.wait([home.load(DateTime.now()), home.load(DateTime.now())]);
    final card = home.active!.data!.templates.single;
    final router = getIt<GoRouter>();
    void overview() => router.go(
      WorkoutOverviewRoute.path,
      extra: WorkoutOverviewInitialParams.fromWorkout(card, previewDate: home.day),
    );
    overview();
    await tester.pumpWidget(MaterialApp.router(theme: fitTheme(), routerConfig: router));
    await tester.pumpAndSettle();
    overview();
    await tester.pumpAndSettle();
    expect(previewReads, 1);
    expect(starts, 0);
    expect(sourceReads, 0);
    final button = find.byType(OverviewStartButton);
    await tester.tap(button);
    await tester.pump();
    expect(tester.widget<OverviewStartButton>(button).onPressed, isNull);
    gate.complete();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, WorkoutRoute.path);
    expect(starts, 1);
    expect(calls, isNot(contains('GET /workouts/w1')));
    final repo = getIt<WorkoutRepository>();
    final log = await repo.recordSet(
      workoutId: 'w1',
      plannedExerciseId: 'plan1',
      plannedSetId: 'set1-0',
      kind: 'working',
      outcome: WorkoutSetOutcome.performed,
      repetitions: 10,
      weightKg: 45,
    );
    expect(log.isRight(), isTrue);
    final done = (await repo.finish(
      workoutId: 'w1',
      skippedPlannedExerciseIds: [],
      skippedPlannedSetIds: ['set1-1'],
    )).getSuccess()!;
    home.finished(done);
    await home.load(DateTime.now());
    final next = home.active!.data!.templates.single;
    expect(next.plan.first.sets.map((s) => (s.reps, s.targetWeightKg)), [(10, 45), (8, 40)]);
    router.pop();
    await tester.pumpAndSettle();
    for (var frame = 0; frame < 50 && button.evaluate().isEmpty; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(sourceReads, 0);
    final source = (await getIt<ProgramRepository>().template('p', 't')).getSuccess()!;
    expect(source.plan.first.sets.map((s) => (s.reps, s.targetWeightKg)), [(8, 40), (8, 40)]);
    Future<void> action(String rowId, String label) async {
      tester.widget<UiKitExerciseCard>(find.byKey(ValueKey(rowId))).row.onActions!();
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    final beforeEdits = calls.length;
    await action('row2', 'Reorder exercises');
    tester.widget<WorkoutReorderLayout>(find.byType(WorkoutReorderLayout)).onReorder(1, 0);
    await tester.pumpAndSettle();
    tester.widget<WorkoutReorderLayout>(find.byType(WorkoutReorderLayout)).onSave();
    await tester.pumpAndSettle();
    await action('row2', 'Replace exercise');
    await tester.tap(find.text('Leg press'));
    await tester.pumpAndSettle();
    tester.widget<UiKitButton>(find.byType(UiKitButton).last).onPressed!();
    await tester.pumpAndSettle();
    expect(tester.widgetList<UiKitExerciseCard>(find.byType(UiKitExerciseCard)).map((card) => card.row.title), [
      'Leg press',
      'Squat',
    ]);
    expect(calls.skip(beforeEdits).where((call) => !call.startsWith('GET ')), [
      'POST /workouts/replacement-preview',
    ]);
    expect(replacementPreview, {'template_id': 't', 'template_exercise_id': 'row2', 'exercise_id': 'press'});
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(starts, 2);
    expect(router.state.uri.path, WorkoutRoute.path);
    homeSession.select(null);
    homeSession.select('fixture');
    await homeSession.reads.load(DateTime.now());
    final live = homeSession.reads.liveWorkout!.workout;
    expect(live.id, 'w2');
    expect((homeSession.reads.active!.data!.templates.single.plan).map((row) => row.exerciseId), ['squat', 'squat']);
    final resumed = (await repo.getById(live.id)).getSuccess()!;
    expect(resumed.plan.first.sets.first.id, 'set2-0');
    expect(resumed.plan.first.sets.first.reps, 10);
    await tester.pumpWidget(const SizedBox());
    homeSession.select(null);
  });
}
