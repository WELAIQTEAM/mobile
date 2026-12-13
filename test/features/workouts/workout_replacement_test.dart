import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/data/dio_catalog_repository.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercise_alternatives_use_case.dart';
import 'package:fitai/features/workouts/data/dio_exercise_repository.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:fitai/features/workouts/data/models/workout_start_body.dart';
import 'package:fitai/features/workouts/data/pending_workout_starts.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/failures/preview_replacement_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_planned_exercise_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_exercise_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/replace_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/preview_replacement_use_case.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_navigator.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'workout_template_contract_test.dart' show api;

class _Navigator extends Fake implements WorkoutReplaceExerciseNavigator {
  final results = <Workout?>[];
  final errors = <DisplayableError>[];
  @override
  void close([Workout? workout]) => results.add(workout);
  @override
  void showError(DisplayableError error) => errors.add(error);
}

const _old = Exercise(id: 'old', name: 'Original', measurementType: 'reps_weight', categoryId: 1, muscles: []);
const _new = {'id': 'new', 'name': 'Hip thrust', 'measurement_type': 'reps_weight', 'category_id': 2, 'muscles': []};
const _alternatives = [
  {'id': 'other', 'name': 'Glute bridge', 'position': 2, 'measurement_type': 'reps'},
  {
    ..._new,
    'position': 1,
    'img_url': 'photo',
    'primary_muscle': 'Glutes',
    'category_name': 'Strength',
    'equipment': null,
  },
];
WorkoutReplaceExerciseViewModel _model(
  DioService service,
  _Navigator navigator, {
  bool preview = false,
  int count = 4,
}) {
  final row = PlannedExercise(
    id: 'row',
    exerciseId: 'old',
    position: 0,
    sets: [
      for (var i = 0; i < count; i++)
        PlannedSet(id: 's$i', position: i, kind: 'working', reps: 99, targetWeightKg: 100),
    ],
  );
  final params = WorkoutReplaceExerciseInitialParams(
    workoutId: preview ? 'template' : 'session',
    exercise: WorkoutExercise(row, _old),
    template: preview
        ? WorkoutTemplate(
            programId: 'p',
            templateId: 'template',
            title: 'Workout',
            plan: [row],
            exercises: const [_old],
          )
        : null,
  );
  final repo = DioWorkoutRepository(service);
  final vm = WorkoutReplaceExerciseViewModel(
    WorkoutReplaceExercisePresentationViewState.initial(params),
    params,
    navigator,
    GetCatalogExerciseAlternativesUseCase(DioCatalogRepository(service)),
    GetExerciseByIdUseCase(DioExerciseRepository(service)),
    ReplacePlannedExerciseUseCase(repo),
    PreviewReplacementUseCase(repo),
  );
  addTearDown(vm.close);
  return vm;
}

void main() {
  for (final preview in [true, false]) {
    for (final future in [true, false]) {
      for (final (label, values) in <(String, List<(int, num)>)>[
        ('three results for four planned sets', [(10, 20), (9, 22.5), (8, 25), (8, 25)]),
        ('two planned sets truncate a longer session', [(10, 20), (9, 22.5)]),
        ('no prior performance', [(0, 0), (0, 0), (0, 0)]),
      ]) {
        test('HTTP preview=$preview future=$future, $label', () async {
          final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
          addTearDown(() => server.close(force: true));
          final requests = <String>[];
          final bodies = <Map<String, dynamic>>[];
          final keys = <String?>[];
          // Both endpoints return targets already expanded to the planned count by the server.
          final workout = {
            'id': 'session',
            'title': 'Workout',
            'template_id': 'template',
            'status': 'in_progress',
            'started_at_ms': 1,
            'exercises': [_new],
            'executions': [],
            'plan': [
              {
                'id': 'row',
                'exercise_id': 'new',
                'position': 0,
                'sets': [
                  for (final (i, v) in values.indexed)
                    {'id': 's$i', 'position': i, 'set_kind': 'working', 'reps': v.$1, 'target_weight_kg': v.$2},
                ],
              },
            ],
          };
          server.listen((request) async {
            final path = request.uri.path;
            requests.add('${request.method} $path');
            final body = await utf8.decoder.bind(request).join();
            if (body.isNotEmpty) {
              bodies.add(jsonDecode(body) as Map<String, dynamic>);
              keys.add(request.headers.value('Idempotency-Key'));
            }
            final response = request.response;
            response.headers.contentType = ContentType.json;
            response.statusCode = path.endsWith('/workouts') ? 201 : 200;
            response.write(
              jsonEncode(switch (path) {
                '/api/v1/exercises/old/alternatives' => _alternatives,
                '/api/v1/exercises/new' => _new,
                '/api/v1/workouts/replacement-preview' => {
                  'template_exercise_id': 'row',
                  'exercise_id': 'new',
                  'rest_seconds': 45,
                  'notes': 'keep',
                  'sets': [
                    for (final v in values) {'set_kind': 'working', 'reps': v.$1, 'weight_kg': v.$2},
                  ],
                },
                _ => workout,
              }),
            );
            await response.close();
          });
          final client = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'));
          addTearDown(() => client.close(force: true));
          final service = DioService(client: client);
          final nav = _Navigator();
          final vm = _model(service, nav, preview: preview, count: values.length);
          expect(vm.state.isLoading, isTrue);
          await vm.load();
          expect(vm.state.alternatives.map((e) => e.subtitle), ['Glutes', '']);
          expect(vm.state.alternatives.first.imageUrl, 'photo');
          expect(vm.state.useInFutureWorkouts, isFalse);
          vm.search(' HIP ');
          expect(vm.state.alternatives.single.id, 'new');
          vm.select('new');
          vm.select('new');
          expect(vm.state.selectedId, isNull);
          vm.select('new');
          vm.search('absent');
          expect(vm.state.alternatives, isEmpty);
          expect(vm.state.selectedId, isNull);
          vm.search('');
          vm.select('other');
          vm.select('new');
          vm.setFuture(future);
          final saving = vm.save();
          expect(vm.state.isSaving, isTrue);
          vm.onTapClose();
          vm.select('other');
          await vm.save();
          await saving;
          expect(nav.errors, isEmpty);
          final result = nav.results.single!;
          final repo = DioWorkoutRepository(service);
          void check(Workout w) {
            final content = LoadWorkoutOverviewUseCase(repo).contentFor(w).getSuccess()!;
            expect(content.exercises.single.exercise.name, 'Hip thrust');
            final row = content.exercises.single.planned;
            expect(row.id, 'row');
            expect(row.sets.map((s) => (s.reps, s.targetWeightKg)), values);
            if (w is! WorkoutTemplate) {
              expect(row.sets.map((s) => s.id), [for (var i = 0; i < values.length; i++) 's$i']);
            }
          }

          check(result);
          if (preview) {
            final template = result as WorkoutTemplate;
            expect(template.originalPlan.single.sets.first.reps, 99);
            expect(template.plan.single.restSeconds, 45);
            final start = WorkoutStartRequest.fromTemplate(template.withRows(['row']).forDisplay());
            check((await repo.start(start)).getSuccess()!);
            expect(keys.last, start.key);
            expect(bodies, [
              {'template_id': 'template', 'template_exercise_id': 'row', 'exercise_id': 'new'},
              {
                'template_id': 'template',
                'replacements': [
                  {'template_exercise_id': 'row', 'exercise_id': 'new', if (future) 'use_in_future_workouts': true},
                ],
              },
            ]);
          } else {
            expect(bodies, [
              {'exercise_id': 'new', 'use_in_future_workouts': future},
            ]);
          }
          expect(requests, [
            'GET /api/v1/exercises/old/alternatives',
            if (preview) ...[
              'POST /api/v1/workouts/replacement-preview',
              'GET /api/v1/exercises/new',
              'POST /api/v1/workouts',
            ] else
              'PUT /api/v1/workouts/session/planned-exercises/row',
          ]);
        });
      }
    }
  }
  test('cancel never writes, retry retains selection and emits one error', () async {
    var calls = 0;
    final service = api((r) {
      calls++;
      return Response(
        requestOptions: r,
        statusCode: calls == 1
            ? 500
            : r.method == 'PUT'
            ? 409
            : 200,
        data: r.method == 'PUT' ? {'code': 'workout.planned_exercise.has_sets', 'detail': 'private'} : _alternatives,
      );
    });
    final nav = _Navigator();
    final vm = _model(service, nav);
    await vm.load();
    expect(vm.state.hasError, isTrue);
    await vm.load();
    expect(vm.state.hasError, isFalse);
    vm.select('bad');
    await vm.save();
    expect(calls, 2);
    vm.select('new');
    await vm.save();
    expect(nav.errors.single.message, isNot(contains('private')));
    expect(nav.results, isEmpty);
    expect(vm.state.selectedId, 'new');
    expect(vm.state.isSaving, isFalse);
    await vm.save();
    expect(calls, 4);
    vm.onTapClose();
    expect(nav.results, [null]);
    expect(calls, 4);
  });
  test('typed failures keep original context, malformed codes stay unknown', () async {
    for (final (status, code, p, u) in [
      (
        404,
        'template.not_found',
        PreviewReplacementFailureType.missingTemplate,
        ReplacePlannedExerciseFailureType.missingTemplate,
      ),
      (
        409,
        'workout.planned_exercise.has_sets',
        PreviewReplacementFailureType.unknown,
        ReplacePlannedExerciseFailureType.hasSets,
      ),
      (
        422,
        'workout.target.measurement_type',
        PreviewReplacementFailureType.incompatible,
        ReplacePlannedExerciseFailureType.incompatible,
      ),
      (
        404,
        'exercise.not_found',
        PreviewReplacementFailureType.missingExercise,
        ReplacePlannedExerciseFailureType.unknown,
      ),
      (
        422,
        'workout.start.replacements.invalid',
        PreviewReplacementFailureType.invalidReplacement,
        ReplacePlannedExerciseFailureType.unknown,
      ),
      (500, 'template.not_found', PreviewReplacementFailureType.unknown, ReplacePlannedExerciseFailureType.unknown),
      (404, 12, PreviewReplacementFailureType.unknown, ReplacePlannedExerciseFailureType.unknown),
      (422, 'other', PreviewReplacementFailureType.unknown, ReplacePlannedExerciseFailureType.unknown),
    ]) {
      final repo = DioWorkoutRepository(
        api((r) => Response(requestOptions: r, statusCode: status, data: {'code': code, 'detail': 'raw'})),
      );
      final a = (await repo.previewReplacement(templateId: 't', rowId: 'r', exerciseId: 'e')).getFailure()!;
      final b = (await repo.replacePlannedExercise(
        workoutId: 'w',
        plannedExerciseId: 'r',
        exerciseId: 'e',
      )).getFailure()!;
      expect(a.type, p);
      expect(b.type, u);
      expect(a.error.detail, 'raw');
      expect(b.error.statusCode, status);
      if (code == 'exercise.not_found') {
        expect(
          (await repo.start(WorkoutStartRequest('k', templateId: 't'))).getFailure()!.type,
          StartWorkoutFailureType.invalidEdits,
        );
      }
    }
  });
  test('duplicate originals retain independent scopes after reorder, detach and undo', () {
    const alternative = Exercise(id: 'new', name: 'New', measurementType: 'reps', categoryId: 2, muscles: []);
    final template = WorkoutTemplate(
      programId: 'p',
      templateId: 't',
      title: 'Plan',
      exercises: const [_old],
      plan: [
        for (final (i, id) in ['a', 'b'].indexed)
          PlannedExercise(id: id, exerciseId: 'old', position: i, sets: const [], supersetId: 'pair'),
      ],
    );
    final edited = template
        .withRows(['a', 'b'], replaceRow: 'a', replacement: alternative, useInFutureWorkouts: true)
        .withRows(['b', 'a'], detachRows: {'a', 'b'})
        .withRows(
          ['b', 'a'],
          replaceRow: 'b',
          replacement: alternative,
          preview: const PlannedExercise(id: 'b', exerciseId: 'new', position: 1, sets: [], supersetId: 'pair'),
        );
    expect(edited.futureRows, {'a'});
    expect(edited.replacements, {'a': 'new', 'b': 'new'});
    expect(edited.plan.map((e) => e.supersetId), [null, null]);
    final undone = edited.withRows(['b', 'a'], replaceRow: 'a', replacement: _old);
    expect(undone.futureRows, isEmpty);
    expect(undone.replacements, {'b': 'new'});
    expect(template.replacements, isEmpty);
  });
  test('invalid preview row cannot overwrite another template row', () async {
    final nav = _Navigator();
    final vm = _model(
      api(
        (request) => Response(
          requestOptions: request,
          statusCode: 200,
          data: request.method == 'GET'
              ? _alternatives
              : {'template_exercise_id': 'wrong', 'exercise_id': 'new', 'sets': []},
        ),
      ),
      nav,
      preview: true,
    );
    await vm.load();
    vm.select('new');
    await vm.save();
    expect(nav.results, isEmpty);
    expect(nav.errors, hasLength(1));
    expect(vm.state.isSaving, isFalse);
  });
  test('pending start retries same key until row scope changes', () async {
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final queue = PendingWorkoutStarts('endpoint', directory: () async => dir)..select('user');
    final sent = <WorkoutStartRequest>[];
    final repo = DioWorkoutRepository(api((r) => Response(requestOptions: r, statusCode: 500)));
    for (final future in [true, true, false]) {
      final next = WorkoutStartRequest(
        'key-${sent.length}',
        templateId: 't',
        replacements: const {'r': 'e', 'other': 'e'},
        futureRows: future ? ['r'] : [],
      );
      await queue.deliver(next, (req) {
        sent.add(req);
        return repo.start(req);
      });
    }
    expect(sent.map((e) => e.key), ['key-0', 'key-0', 'key-2']);
    expect(WorkoutStartBody(sent[1]).toJson()['replacements'], [
      {'template_exercise_id': 'r', 'exercise_id': 'e', 'use_in_future_workouts': true},
      {'template_exercise_id': 'other', 'exercise_id': 'e'},
    ]);
  });
}
