import 'package:dio/dio.dart';
import 'package:fitai/app.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/dependency_injection/app_component.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/workouts/data/pending_workout_starts.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Watch extends Fake implements WatchSync {
  @override
  Future<void> startWorkout(Workout workout) async {}
}

Future<void> startFixture(WorkoutFixture fixture) async {
  configureDependencies(
    apiEndpoints: ApiEndpoints.development(),
    sharedPreferences: await SharedPreferences.getInstance(),
  );
  await getIt.unregister<DioService>();
  getIt.registerSingleton(
    DioService(
      client: Dio(BaseOptions(baseUrl: 'https://fixture.invalid')),
      interceptors: [InterceptorsWrapper(onRequest: fixture.respond)],
    ),
  );
  await getIt.unregister<WatchSync>();
  getIt.registerSingleton<WatchSync>(_Watch());
  getIt<PendingWorkoutStarts>().select('smoke');
  getIt<HomeReadSession>().select('smoke');
  if (fixture.providers != null) getIt<AgentSession>().select('smoke');
  final home = getIt<HomeReadSession>().reads;
  await home.load(DateTime.now());
  expect(home.active?.data?.templates.length, 1);
  getIt<GoRouter>().go(HomeRoute.path);
  runApp(const FitAiApp());
}

class WorkoutFixture {
  final requests = <RequestOptions>[];
  List<String>? providers;
  static const draft = {
    'id': 'draft-42',
    'title': 'Starter',
    'status': 'draft',
    'duration_weeks': 4,
    'created_by': 'chatgpt',
    'created_at': '2026-10-12T12:00:00Z',
    'phases': [],
    'counts': {'total': 0, 'finished': 0},
  };
  bool _replaced = false;
  int? start, end;
  Map<String, dynamic>? logged;
  int get now => DateTime.now().millisecondsSinceEpoch;
  static const exerciseFields = {
    'measurement_type': 'reps_weight',
    'category_id': 1,
    'muscles': [],
  };
  static const exercise = {...exerciseFields, 'id': 'squat', 'name': 'Squat'};
  static const thrust = {...exerciseFields, 'id': 'thrust', 'name': 'Hip thrust'};
  static const target = {'set_kind': 'working', 'reps': 8, 'weight_kg': 40};
  static const replacementSets = [
    {'set_kind': 'working', 'reps': 12, 'weight_kg': 60},
    {'set_kind': 'working', 'reps': 10, 'weight_kg': 65},
  ];
  static const template = {
    'id': 't',
    'program_id': 'p',
    'title': 'Smoke workout',
    'exercises': [
      {
        'template_exercise_id': 'row',
        'exercise_id': 'squat',
        'rest_seconds': 90,
        'sets': [target, target],
      },
    ],
  };
  Map<String, dynamic> get session => {
    'id': 'w',
    'program_id': 'p',
    'template_id': 't',
    'title': template['title'],
    'status': end == null ? 'in_progress' : 'finished',
    'started_at_ms': start,
    'finished_at_ms': end,
    'exercises': [_replaced ? thrust : exercise],
    'plan': [
      {
        'id': 'plan',
        'exercise_id': _replaced ? 'thrust' : 'squat',
        'position': 0,
        'rest_seconds': 90,
        'sets': [
          for (final (i, set) in (_replaced ? replacementSets : [target, target]).indexed)
            {
              'id': 'set$i',
              'position': i,
              'set_kind': set['set_kind'],
              'reps': set['reps'],
              'target_weight_kg': set['weight_kg'],
            },
        ],
      },
    ],
    'executions': [
      if (logged != null)
        {
          'id': 'execution',
          'planned_exercise_id': 'plan',
          'actual_exercise_id': 'squat',
          'exercise_id': 'squat',
          'name': 'Squat',
          'outcome': 'performed',
          'sets': [
            {...logged!, 'id': 'logged', 'kind': 'working'},
            if (end != null)
              {
                'id': 'skipped',
                'planned_set_id': 'set1',
                'outcome': 'skipped',
                'kind': 'working',
                'set_kind': 'working',
              },
          ],
        },
    ],
  };

  void respond(RequestOptions r, RequestInterceptorHandler handler) {
    requests.add(r);
    final path = r.path.replaceFirst('/api/v1', '');
    Object data = [];
    var status = 200;
    switch ((r.method, path)) {
      case ('GET', '/me/agents') when providers != null:
        data = {
          'agents': [
            for (final (i, provider) in providers!.indexed)
              {'client_id': 'client-$i', 'provider': provider, 'last_seen_at': '2026-10-13T12:00:00Z'},
          ],
        };
      case ('GET', '/programs'):
        // Simulate a server that ignores created_by and returns drafts first.
        data = [
          if (providers != null) ...[
            {...draft, 'original_prompt_preview': 'Build strength'},
            {...draft, 'id': 'foreign', 'created_by': 'claude', 'title': 'Foreign'},
            {...draft, 'id': 'legacy', 'created_by': null, 'title': 'Legacy'},
          ],
          {
            'id': 'p',
            if (providers != null) 'created_by': 'chatgpt',
            'title': 'Smoke',
            'status': 'active',
            'start_date': DateTime.now().toUtc().toIso8601String().split('T').first,
            'duration_weeks': 4,
            'schedule': {
              'weekdays': [1, 3, 5],
              'template_ids': ['t'],
            },
            'phases': [],
            'counts': {'total': 1, 'finished': end == null ? 0 : 1},
          },
        ];
      case ('GET', '/programs/draft-42') when providers != null:
        data = {
          ...draft,
          'original_prompt': 'Build strength at home',
          'changes': [
            {
              'created_at': '2026-10-13T12:00:00Z',
              'provider': 'claude',
              'prompt': 'Use less weight',
              'summary': 'Reduced load',
            },
          ],
        };
      case ('GET', '/programs/draft-42/workout-templates') when providers != null:
        data = {'date': r.queryParameters['date'], 'templates': []};
      case ('GET', '/programs/p/workout-templates'):
        data = {
          'date': r.queryParameters['date'],
          'recommended_template_id': 't',
          'templates': [template],
        };
      case ('GET', '/exercises/squat'):
        data = exercise;
      case ('GET', '/exercises/squat/alternatives'):
        data = [
          {...thrust, 'position': 0, 'primary_muscle': 'Glutes'},
          {...exerciseFields, 'id': 'bridge', 'name': 'Hip bridge', 'position': 1, 'equipment': ''},
        ];
      case ('GET', '/exercises/thrust'):
        data = thrust;
      case ('POST', '/workouts/replacement-preview'):
        data = {
          'template_exercise_id': 'row',
          'exercise_id': 'thrust',
          'rest_seconds': 90,
          'sets': replacementSets,
        };
      case ('GET', '/muscles'):
        data = [
          {'id': 1, 'name': 'Quads'},
        ];
      case ('GET', '/workouts'):
        data = [if (start != null && end == null) session];
      case ('GET', '/workouts/w'):
        data = session;
      case ('GET', '/workout-history'):
        data = [
          if (end != null) {...session, 'exercises': session['executions']},
        ];
      case ('GET', '/progress/summary'):
        data = {
          'range': {'to_ms': now},
          'total_lifted_kg': end == null ? 0 : 320,
          'total_lifted_chart': [],
          'best_progress': [],
        };
      case ('GET', '/progress/exercises/squat') || ('GET', '/progress/exercises/thrust'):
        data = {
          'exercise_id': path.split('/').last,
          'name': path.endsWith('/thrust') ? 'Hip thrust' : 'Squat',
          'metric': {'type': 'weight', 'unit': 'kg'},
          'chart': [],
          'workout_count': end == null ? 0 : 1,
        };
      case ('GET', '/progress/exercises'):
        data = {'items': []};
      case ('POST', '/workouts'):
        if (start != null || r.data['template_id'] != 't') throw StateError('Invalid start');
        _replaced = r.data['replacements']?.single['exercise_id'] == 'thrust';
        start = now;
        status = 201;
        data = session;
      case ('POST', '/workouts/w/planned-exercises/plan/sets'):
        if (logged != null) throw StateError('Repeated log');
        logged = Map<String, dynamic>.from(r.data['set'] as Map);
        if (logged!['planned_set_id'] != 'set0' || logged!['reps'] != 8 || logged!['weight_kg'] != 40) {
          throw StateError('Incorrect set');
        }
        data = {'id': 'logged'};
      case ('POST', '/workouts/w/finish'):
        if (logged == null || r.data['skip_planned_set_ids'].single != 'set1') throw StateError('Invalid finish');
        end = now;
        data = session;
      default:
        throw StateError('Unexpected ${r.method} $path');
    }
    handler.resolve(Response(requestOptions: r, statusCode: status, data: data));
  }
}
