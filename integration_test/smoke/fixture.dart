import 'package:dio/dio.dart';
import 'package:fitai/app.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/dependency_injection/app_component.dart';
import 'package:fitai/features/home/data/home_reads.dart';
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

Future<void> startFixture() async {
  configureDependencies(
    apiEndpoints: ApiEndpoints.development(),
    sharedPreferences: await SharedPreferences.getInstance(),
  );
  final fixture = _WorkoutApi();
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
  final home = getIt<HomeReadSession>().reads;
  await home.load(DateTime.now());
  expect(home.active?.data?.templates.length, 1);
  getIt<GoRouter>().go(HomeRoute.path);
  runApp(const FitAiApp());
}

class _WorkoutApi {
  int? start, end;
  Map<String, dynamic>? logged;
  int get now => DateTime.now().millisecondsSinceEpoch;
  static const exercise = {
    'id': 'squat',
    'name': 'Squat',
    'measurement_type': 'reps_weight',
    'category_id': 1,
    'muscles': [],
  };
  static const target = {'set_kind': 'working', 'reps': 8, 'weight_kg': 40};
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
    'exercises': [exercise],
    'plan': [
      {
        'id': 'plan',
        'exercise_id': 'squat',
        'position': 0,
        'rest_seconds': 90,
        'sets': [
          for (var i = 0; i < 2; i++) {...target, 'id': 'set$i', 'position': i, 'target_weight_kg': 40},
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
    final path = r.path.replaceFirst('/api/v1', '');
    Object data = [];
    var status = 200;
    switch ((r.method, path)) {
      case ('GET', '/programs'):
        data = [
          {
            'id': 'p',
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
      case ('GET', '/programs/p/workout-templates'):
        data = {
          'date': r.queryParameters['date'],
          'recommended_template_id': 't',
          'templates': [template],
        };
      case ('GET', '/exercises/squat'):
        data = exercise;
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
      case ('GET', '/progress/exercises/squat'):
        data = {
          'exercise_id': 'squat',
          'name': 'Squat',
          'metric': {'type': 'weight', 'unit': 'kg'},
          'chart': [],
          'workout_count': end == null ? 0 : 1,
        };
      case ('GET', '/progress/exercises'):
        data = {'items': []};
      case ('POST', '/workouts'):
        if (start != null || r.data['template_id'] != 't') throw StateError('Invalid start');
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
