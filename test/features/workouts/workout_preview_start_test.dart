import 'package:fitai/features/workouts/data/models/workout_start_body.dart';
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
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_navigator.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Watch extends Fake implements WatchSync {
  @override
  Future<void> startWorkout(Workout workout) async {}
}

class _Navigator extends Fake implements WorkoutReorderNavigator {
  WorkoutTemplate? returned;

  @override
  void close([Workout? workout]) => returned = workout as WorkoutTemplate?;
}

class _Reorder extends Fake implements ReorderWorkoutExercisesUseCase {}

void main() {
  final template = WorkoutTemplate(
    programId: 'p',
    templateId: 't',
    title: 'Legs',
    plan: [
      for (final (i, id) in ['first', 'second'].indexed)
        PlannedExercise(id: id, exerciseId: 'squat', position: i, supersetId: 'pair', sets: [], restSeconds: 60 + i),
    ],
  );
  const press = Exercise(id: 'press', name: 'Leg press', measurementType: 'reps_weight', categoryId: 1, muscles: []);
  final draft = template
      .withRows(['second', 'first'], detachRows: {'first', 'second'})
      .withRows(['second', 'first'], replaceRow: 'second', replacement: press);
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp();
  });
  tearDown(() => directory.delete(recursive: true));

  test('Reorder returns local grouping edits across visits without changing the source template', () async {
    final source = WorkoutTemplate(
      programId: 'p',
      templateId: 't',
      title: 'Workout',
      exercises: [press],
      plan: [
        for (var i = 0; i < 5; i++)
          PlannedExercise(id: 'row-$i', exerciseId: press.id, position: i, sets: [], supersetId: i < 3 ? 'A' : 'B'),
      ],
    );
    final navigator = _Navigator();
    WorkoutReorderViewModel open(WorkoutTemplate t) {
      final params = WorkoutReorderInitialParams(
        template: t,
        workoutId: t.id,
        exercises: [
          for (final row in t.plan) WorkoutExercise(row, press),
        ],
      );
      final model = WorkoutReorderViewModel(
        WorkoutReorderPresentationViewState.initial(params),
        params,
        navigator,
        _Reorder(),
      );
      addTearDown(model.close);
      return model;
    }

    final first = open(source)..splitSuperset(0, 2);
    await first.save();
    final partial = navigator.returned!;
    expect(partial.hasLocalEdits, isTrue);
    expect(partial.plan.map((row) => row.supersetId), ['A', 'A', null, 'B', 'B']);
    expect(WorkoutStartBody(WorkoutStartRequest.fromTemplate(partial)).toJson(), {
      'template_id': 't',
      'detach_template_exercise_ids': ['row-2'],
    });
    final second = open(partial.forDisplay())..splitSuperset(2, 1);
    await second.save();
    expect(WorkoutStartBody(WorkoutStartRequest.fromTemplate(navigator.returned!)).toJson(), {
      'template_id': 't',
      'detach_template_exercise_ids': ['row-2'],
      'dissolve_superset_ids': ['B'],
    });
    final third = open(navigator.returned!)..splitSuperset(0, 1);
    third.undoSplit();
    expect(third.state.canSave, isFalse);
    third.splitSuperset(0, 1);
    await third.save();
    expect(WorkoutStartBody(WorkoutStartRequest.fromTemplate(navigator.returned!)).toJson(), {
      'template_id': 't',
      'dissolve_superset_ids': ['A', 'B'],
    });
    expect(WorkoutStartBody(WorkoutStartRequest.fromTemplate(source)).toJson(), {'template_id': 't'});
  });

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
                      'started_at_ms': 1000,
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
        'dissolve_superset_ids': ['pair'],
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
