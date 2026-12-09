import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:fitai/features/workouts/data/pending_workout_starts.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

class _Watch extends Fake implements WatchSync {
  @override
  Future<void> startWorkout(Workout workout) async {}
}

void main() {
  final template = WorkoutTemplate(
    programId: 'p',
    templateId: 't',
    title: 'Legs',
    plan: [
      for (final (i, id) in ['first', 'second'].indexed)
        PlannedExercise(id: id, exerciseId: 'squat', position: i, sets: [], restSeconds: 60 + i),
    ],
  );
  const press = Exercise(id: 'press', name: 'Leg press', measurementType: 'reps_weight', categoryId: 1, muscles: []);
  final draft = template
      .withRows(['second', 'first'])
      .withRows(['second', 'first'], replaceRow: 'second', replacement: press);
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp();
  });
  tearDown(() => directory.delete(recursive: true));

  for (final mode in ['normal', 'restart', 'timeout']) {
    test('One-time preview order and replacement with duplicate catalog IDs: $mode', () async {
      final bodies = <String>[];
      final keys = <String>[];
      final sessions = <String, String>{};
      final committed = Completer<void>();
      StartWorkoutUseCase client([String user = 'user']) {
        final http = DioService(
          client: Dio(BaseOptions(baseUrl: 'https://example.test')),
          interceptors: [
            InterceptorsWrapper(
              onRequest: (request, handler) async {
                expect(request.path, '/api/v1/workouts');
                expect(request.method, 'POST');
                final key = request.headers['Idempotency-Key'] as String;
                keys.add(key);
                bodies.add(jsonEncode(request.data));
                final saved = jsonDecode(await directory.listSync().whereType<File>().single.readAsString());
                expect(saved, {'key': key, 'body': request.data});
                final id = sessions.putIfAbsent(key, () => 'workout-${sessions.length + 1}');
                if (!committed.isCompleted) {
                  committed.complete();
                  if (mode == 'restart') return; // The original process never receives the response.
                  if (mode == 'timeout') {
                    handler.reject(DioException(requestOptions: request, type: DioExceptionType.receiveTimeout));
                    return;
                  }
                }
                final body = request.data as Map;
                final ids = (body['exercise_order'] as List?) ?? ['first', 'second'];
                final replacements = {
                  for (final r in body['replacements'] ?? []) r['template_exercise_id']: r['exercise_id'],
                };
                handler.resolve(
                  Response(
                    requestOptions: request,
                    statusCode: 201,
                    data: {
                      'id': id,
                      'template_id': 't',
                      'title': 'Legs',
                      'status': 'in_progress',
                      'executions': [],
                      'plan': [
                        for (final (i, row) in ids.indexed)
                          {'id': 'plan-$id-$i', 'position': i, 'exercise_id': replacements[row] ?? 'squat', 'sets': []},
                      ],
                    },
                  ),
                );
              },
            ),
          ],
        );
        return StartWorkoutUseCase(
          DioWorkoutRepository(http),
          _Watch(),
          PendingWorkoutStarts('endpoint', directory: () async => directory)..select(user),
        );
      }

      expect(draft.plan.map((row) => row.restSeconds), [61, 60]);
      final first = client().execute(draft);
      await committed.future.timeout(const Duration(seconds: 5));
      if (mode == 'restart') expect(await client('other-user').recover(), isNull);
      final result = mode == 'restart' ? await client().recover() : await first;
      final active = result!.getSuccess()!;
      expect(active.id, 'workout-1');
      expect(active.plan.map((row) => row.exerciseId), ['press', 'squat']);
      expect(active.plan.first.id, 'plan-workout-1-0');
      expect(keys.length, mode == 'normal' ? 1 : 2);
      expect(keys.toSet().length, 1);
      expect(keys.first, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
      expect(bodies.toSet().length, 1);
      expect(jsonDecode(bodies.first), {
        'template_id': 't',
        'replacements': [
          {'template_exercise_id': 'second', 'exercise_id': 'press'},
        ],
        'exercise_order': ['second', 'first'],
      });
      expect(sessions.length, 1);
      expect(await client().recover(), isNull);
      expect(template.plan.map((row) => row.id), ['first', 'second']);
      final next = (await client().execute(template)).getSuccess()!;
      expect(next.plan.map((row) => row.exerciseId), ['squat', 'squat']);
      expect(jsonDecode(bodies.last), {'template_id': 't'});
      expect(keys.last, isNot(keys.first));
      expect(next.id, 'workout-2');
    });
  }
}
