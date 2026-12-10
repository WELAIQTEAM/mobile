import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/model/failures/set_program_schedule_failure.dart';
import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';
import 'package:fitai/features/home/presentation/set_program_schedule_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:dio/dio.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/data/programs_api.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/workouts/data/dio_workout_repository.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:flutter_test/flutter_test.dart';

DioService api(Response<dynamic> Function(RequestOptions request) response) => DioService(
  client: Dio(BaseOptions(baseUrl: 'https://example.test')),
  interceptors: [InterceptorsWrapper(onRequest: (request, handler) => handler.resolve(response(request)))],
);

void main() {
  test('Preview and schedule expose operation-specific failures and retain the API context', () async {
    for (final (status, code, previewType, scheduleType) in [
      (404, 'program.not_found', LoadHomeFailureType.programMissing, SetProgramScheduleFailureType.programMissing),
      (409, 'program.state.conflict', LoadHomeFailureType.unknown, SetProgramScheduleFailureType.programClosed),
      (422, 'program.schedule.invalid', LoadHomeFailureType.unknown, SetProgramScheduleFailureType.invalidSchedule),
      (422, 'program.not_found', LoadHomeFailureType.unknown, SetProgramScheduleFailureType.unknown),
      (404, 'unexpected', LoadHomeFailureType.unknown, SetProgramScheduleFailureType.unknown),
      (404, 123, LoadHomeFailureType.unknown, SetProgramScheduleFailureType.unknown),
    ]) {
      final programs = ProgramsApi(
        api(
          (request) => Response(
            requestOptions: request,
            statusCode: status,
            data: {
              'code': code,
              'detail': 'server detail',
              'meta': {'field': 'value'},
            },
          ),
        ),
      );
      final preview = (await programs.preview('p', DateTime(2026, 12, 9))).getFailure()!;
      final schedule = (await programs.setSchedule('p', [1], ['t'])).getFailure()!;
      expect(preview.type, previewType);
      expect(schedule.type, scheduleType);
      for (final error in [preview.error, schedule.error]) {
        expect(error.code, code is String ? code : null);
        expect(error.statusCode, status);
        expect(error.detail, 'server detail');
        expect(error.meta, {'field': 'value'});
      }
      expect(
        preview.displayableError().message,
        previewType == LoadHomeFailureType.programMissing
            ? 'Программа недоступна.'
            : 'Не удалось загрузить тренировки.',
      );
      expect(schedule.displayableError().message, switch (scheduleType) {
        SetProgramScheduleFailureType.programMissing => 'Программа недоступна.',
        SetProgramScheduleFailureType.programClosed => 'Программа закрыта. Изменить расписание нельзя.',
        SetProgramScheduleFailureType.invalidSchedule => 'Проверьте дни недели и шаблоны в расписании.',
        SetProgramScheduleFailureType.unknown => 'Не удалось сохранить расписание.',
      });
    }
  });

  test('Discard sends the session ID without a body and accepts a confirmed absence', () async {
    for (final (status, code, success) in [
      (204, null, true),
      (404, 'workout.not_found', true),
      (404, 'http.not_found', false),
      (409, 'workout.not_found', false),
      (500, 'unknown', false),
    ]) {
      final repo = DioWorkoutRepository(
        api((request) {
          expect(request.method, 'DELETE');
          expect(request.path, '/api/v1/workouts/session-id');
          expect(request.data, isNull);
          return Response(requestOptions: request, statusCode: status, data: code == null ? null : {'code': code});
        }),
      );
      expect((await repo.delete(workoutId: 'session-id')).isRight(), success);
    }
  });

  test('Schedule continues across weeks and stops at the exclusive UTC end date', () {
    final program = TrainingProgram(
      id: 'p',
      title: 'Strength',
      status: 'active',
      startDate: DateTime(2026, 12, 7),
      durationWeeks: 2,
      weekdays: [1, 3, 5],
      templateIds: ['A', 'B', 'C', 'D', 'E'],
      phases: [],
      counts: (total: 0, finished: 0, skipped: 0),
    );
    expect(
      [for (var day = 7; day <= 21; day++) program.templateOn(DateTime.utc(2026, 12, day))],
      ['A', null, 'B', null, 'C', null, null, 'D', null, 'E', null, 'A', null, null, null],
    );
  });

  test('Reads preview and saved targets independently and preserves template row IDs on PUT', () async {
    final calls = <String>[];
    Map<String, dynamic> template(bool calculated) => {
      'id': 't',
      'program_id': 'p',
      'title': 'Legs',
      'exercises': [
        {
          'template_exercise_id': 'row',
          'exercise_id': 'squat',
          'rest_seconds': 90,
          'sets': [
            {'set_kind': 'working', 'reps': calculated ? 10 : 8, 'weight_kg': calculated ? 45 : 40},
            {'set_kind': 'working', 'reps': 8, 'weight_kg': 40},
          ],
        },
      ],
    };
    final programs = ProgramsApi(
      api((request) {
        calls.add(request.method);
        final list = request.path.endsWith('/workout-templates');
        if (list) expect(request.queryParameters, {'date': '2026-12-09'});
        if (request.method == 'PUT') {
          expect(request.data, {'title': 'Legs', 'exercises': template(false)['exercises']});
        }
        return Response(
          requestOptions: request,
          statusCode: 200,
          data: list
              ? {
                  'date': '2026-12-09',
                  'recommended_template_id': null,
                  'templates': [template(true)],
                }
              : template(false),
        );
      }),
    );
    for (var i = 0; i < 2; i++) {
      final view = (await programs.preview('p', DateTime(2026, 12, 9))).getSuccess()!;
      expect(view.recommendedId, isNull);
      expect(view.templates.single.plan.single.sets.map((s) => (s.minReps, s.targetWeightKg)), [(10, 45), (8, 40)]);
    }
    final source = (await programs.template('p', 't')).getSuccess()!;
    expect(source.plan.single.sets.map((s) => s.minReps), [8, 8]);
    expect(
      (await programs.saveTemplate('p', templateId: 't', title: source.title, exercises: source.plan)).isRight(),
      isTrue,
    );
    expect(calls, ['GET', 'GET', 'GET', 'PUT']);
  });

  test('Each start posts only template_id and reads session-owned plan IDs and exact reps', () async {
    var starts = 0;
    final repo = DioWorkoutRepository(
      api((request) {
        expect(request.method, 'POST');
        expect(request.path, '/api/v1/workouts');
        expect(request.data, {'template_id': 't'});
        starts++;
        return Response(
          requestOptions: request,
          statusCode: 201,
          data: {
            'id': 'w$starts',
            'template_id': 't',
            'program_id': 'p',
            'title': 'Legs',
            'status': 'in_progress',
            'executions': [],
            'plan': [
              {
                'id': 'p$starts',
                'position': 0,
                'exercise_id': 'squat',
                'sets': [
                  {'id': 's$starts', 'position': 0, 'set_kind': 'working', 'reps': 10, 'target_weight_kg': 45},
                ],
              },
            ],
          },
        );
      }),
    );
    for (var i = 1; i <= 2; i++) {
      final workout = (await repo.start(WorkoutStartRequest('key', {'template_id': 't'}))).getSuccess()!;
      expect((workout.id, workout.templateId, workout.plan.single.id), ('w$i', 't', 'p$i'));
      final set = workout.plan.single.sets.single;
      expect((set.id, set.minReps, set.maxReps, set.targetWeightKg), ('s$i', 10, 10, 45));
    }
  });

  test('An in-progress session from the last UTC day can resume and finish after the start deadline', () async {
    final start = DateTime.utc(2026, 12, 13, 23, 59, 59);
    final end = DateTime.utc(2026, 12, 14);
    final calls = <String>[];
    final repository = DioWorkoutRepository(
      api((request) {
        calls.add('${request.method} ${request.path}');
        if (request.path == '/api/v1/workouts') {
          return Response(requestOptions: request, statusCode: 422, data: {'code': 'program.date.invalid'});
        }
        final finishing = request.path.endsWith('/finish');
        return Response(
          requestOptions: request,
          statusCode: 200,
          data: {
            'id': 'session',
            'template_id': 't',
            'program_id': 'p',
            'title': 'Late workout',
            'started_at_ms': start.millisecondsSinceEpoch,
            if (finishing) 'finished_at_ms': end.millisecondsSinceEpoch,
            'status': finishing ? 'finished' : 'in_progress',
            'executions': [],
            'plan': [],
          },
        );
      }),
    );
    expect((await repository.getById('session')).getSuccess()?.startedAt?.toUtc(), start);
    expect(
      (await repository.finish(
        workoutId: 'session',
        skippedPlannedExerciseIds: [],
        skippedPlannedSetIds: [],
      )).getSuccess()?.finishedAt?.toUtc(),
      end,
    );
    expect(
      (await repository.start(WorkoutStartRequest('key', {'template_id': 't'}))).getFailure()?.type,
      StartWorkoutFailureType.programDate,
    );
    expect(calls, ['GET /api/v1/workouts/session', 'POST /api/v1/workouts/session/finish', 'POST /api/v1/workouts']);
  });

  test('A new template supplies its ID to the ordered program schedule', () async {
    final calls = <String>[];
    final programs = ProgramsApi(
      api((request) {
        calls.add('${request.method} ${request.path}');
        if (request.method == 'PUT') {
          expect(request.data, {
            'weekdays': [1, 3, 5],
            'template_ids': ['b', 'a'],
          });
          return Response(requestOptions: request, statusCode: 200, data: request.data);
        }
        expect(request.data, {'title': 'B', 'exercises': []});
        return Response(
          requestOptions: request,
          statusCode: 201,
          data: {'id': 'b', 'program_id': 'p', 'title': 'B', 'exercises': []},
        );
      }),
    );
    final created = (await programs.saveTemplate('p', title: 'B', exercises: [])).getSuccess()!;
    final saved = (await programs.setSchedule('p', [1, 3, 5], [created.id, 'a'])).getSuccess()!;
    expect(saved.templateIds, ['b', 'a']);
    expect(saved.weekdays, [1, 3, 5]);
    expect(calls, ['POST /api/v1/programs/p/workout-templates', 'PUT /api/v1/programs/p/schedule']);
  });

  test('Start failure mapping requires matching status, code and valid conflict ID', () async {
    const id = '30246c88-4897-441c-87b3-66be732a78f8';
    for (final (status, code, meta, type) in [
      (409, 'workout.already_in_progress', {'workoutId': id}, StartWorkoutFailureType.inProgress),
      (409, 'workout.already_in_progress', {'workoutId': 'bad'}, StartWorkoutFailureType.unknown),
      (409, 'workout.already_in_progress', {'workoutId': 42}, StartWorkoutFailureType.unknown),
      (404, 'template.not_found', {}, StartWorkoutFailureType.missingTemplate),
      (409, 'program.state.conflict', {}, StartWorkoutFailureType.programState),
      (422, 'program.date.invalid', {}, StartWorkoutFailureType.programDate),
      (409, 'program.date.invalid', {}, StartWorkoutFailureType.unknown),
      (409, 'workout.start.key.conflict', {}, StartWorkoutFailureType.keyConflict),
      (422, 'workout.start.replacements.invalid', {}, StartWorkoutFailureType.invalidEdits),
      (422, 'workout.start.supersets.invalid', {}, StartWorkoutFailureType.invalidEdits),
      (422, 'workout.start.detach.invalid', {}, StartWorkoutFailureType.invalidEdits),
      (409, 'workout.start.detach.invalid', {}, StartWorkoutFailureType.unknown),
      (422, 'workout.exercise_order.superset', {}, StartWorkoutFailureType.invalidEdits),
      (422, 'workout.target.measurement_type', {}, StartWorkoutFailureType.invalidEdits),
      (422, 'unrecognized', {}, StartWorkoutFailureType.unknown),
    ]) {
      final repo = DioWorkoutRepository(
        api((request) => Response(requestOptions: request, statusCode: status, data: {'code': code, 'meta': meta})),
      );
      final failure = (await repo.start(WorkoutStartRequest('key', {'template_id': 't'}))).getFailure()!;
      expect(failure.type, type);
      expect(failure.workoutId, type == StartWorkoutFailureType.inProgress ? id : null);
    }
  });
}
