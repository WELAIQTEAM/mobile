import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_extra_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_input_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/log_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/presentation/log_workout_set_failure_displayable_error.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements WorkoutRepository {
  final writes = <WorkoutSetDraft>[];
  LogWorkoutSetFailure? failure;

  @override
  Future<Either<LogWorkoutSetFailure, String>> recordSet({
    required String workoutId,
    required String plannedExerciseId,
    String? actualExerciseId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
    int? startedAtMs,
    int? finishedAtMs,
  }) async {
    writes.add(
      WorkoutSetDraft(
        weightKg: weightKg,
        repetitions: repetitions,
        durationSec: durationSec,
        distanceM: distanceM,
      ),
    );
    if (failure case final error?) return left(error);
    return right('saved');
  }
}

Workout _workout(
  String type, {
  String status = 'in_progress',
  String? replacement,
  bool skipped = false,
  List<WorkoutSetExecution> recorded = const [],
}) {
  final timed = type == 'duration' || type == 'distance_duration';
  Exercise exercise(String id, String measurement) =>
      Exercise(id: id, name: id, measurementType: measurement, categoryId: 1, muscles: const []);
  return Workout(
    templateId: 'template',
    id: 'workout',
    title: 'Workout',
    status: status,
    exercises: [exercise('original', type), if (replacement != null) exercise('actual', replacement)],
    plan: [
      PlannedExercise(
        id: 'row',
        exerciseId: 'original',
        position: 0,
        sets: [
          for (final (i, id) in ['first', 'second'].indexed)
            PlannedSet(
              id: id,
              position: i,
              kind: 'working',
              reps: timed ? null : 8,
              targetWeightKg: type == 'reps_weight' ? 62.5 : null,
              targetDurationSec: timed ? 60 : null,
              targetDistanceM: type == 'distance_duration' ? 400 : null,
            ),
        ],
      ),
    ],
    executions: [
      if (skipped || recorded.isNotEmpty || replacement != null)
        WorkoutExerciseExecution(
          id: 'execution',
          plannedExerciseId: 'row',
          actualExerciseId: replacement == null ? 'original' : 'actual',
          outcome: skipped ? 'skipped' : 'performed',
          sets: recorded,
        ),
    ],
  );
}

void main() {
  const target = PlannedWorkoutSetInputTarget('row', 'first');
  const previous = WorkoutSetExecution(
    id: 'recorded',
    plannedSetId: 'first',
    outcome: WorkoutSetOutcome.performed,
    kind: 'working',
    weightKg: 57.5,
    repetitions: 9,
  );
  late _Repository repository;
  late LogWorkoutSetUseCase log;
  setUp(() {
    repository = _Repository();
    log = LogWorkoutSetUseCase(repository);
  });

  test('A partial edit keeps the fractional target and records elapsed time only as timestamps', () async {
    final result = await log.execute(
      workout: _workout('reps_weight'),
      target: target,
      draft: const WorkoutSetDraft(repetitions: 7),
      elapsedSeconds: 13,
    );
    final set = result.getSuccess()!;
    expect((set.id, set.plannedSetId, set.weightKg, set.repetitions), ('saved', 'first', 62.5, 7));
    expect(set.finishedAtMs! - set.startedAtMs!, 13000);
    final sent = repository.writes.single;
    expect((sent.weightKg, sent.repetitions, sent.durationSec, sent.distanceM), (62.5, 7, null, null));
  });

  test('Reps permit an optional weight and omit timed metrics', () async {
    for (final kg in <num?>[null, 0, 2.5]) {
      await log.execute(
        workout: _workout('reps'),
        target: target,
        draft: WorkoutSetDraft(weightKg: kg, durationSec: 30, distanceM: 2),
      );
      final sent = repository.writes.last;
      expect((sent.weightKg, sent.repetitions, sent.durationSec, sent.distanceM), (kg, 8, null, null));
    }
  });

  test('A replacement uses its own measurement type, including explicit zero and fractional distance', () async {
    for (final type in ['duration', 'distance_duration']) {
      final result = await log.execute(
        workout: _workout('reps_weight', replacement: type),
        target: target,
        draft: const WorkoutSetDraft(durationSec: 0, distanceM: 400.5),
      );
      final sent = repository.writes.last;
      expect((sent.weightKg, sent.repetitions, sent.durationSec, sent.distanceM), (null, null, 0, 400.5));
      final set = result.getSuccess()!;
      expect((set.weightKg, set.repetitions, set.durationSec, set.distanceM), (null, null, 0, 400.5));
    }
  });

  test('Missing or invalid facts never use the plan or elapsed timer as a performed result', () async {
    for (final (type, draft) in [
      ('duration', null),
      ('duration', const WorkoutSetDraft(durationSec: -1)),
      ('distance_duration', const WorkoutSetDraft(durationSec: 30)),
      ('distance_duration', const WorkoutSetDraft(distanceM: 0)),
      ('distance_duration', const WorkoutSetDraft(durationSec: 0, distanceM: double.infinity)),
      ('unsupported', const WorkoutSetDraft(repetitions: 10)),
    ]) {
      final result = await log.execute(workout: _workout(type), target: target, draft: draft, elapsedSeconds: 60);
      final error = result.getFailure()!;
      expect(error.type, LogWorkoutSetFailureType.invalidMeasurements);
      expect(error.displayableError().message, isNotEmpty);
    }
    expect(repository.writes, isEmpty);
  });

  test('Closed, skipped, duplicate and missing extra rows fail before writing', () async {
    for (final workout in [
      _workout('reps', status: 'finished'),
      _workout('reps', skipped: true),
      _workout('reps', recorded: [previous]),
    ]) {
      final result = await log.execute(workout: workout, target: target, draft: null);
      expect(result.getFailure()?.type, LogWorkoutSetFailureType.unavailable);
    }
    final result = await log.execute(
      workout: _workout('reps'),
      target: const ExtraWorkoutSetInputTarget('row', 123),
      draft: null,
    );
    expect(result.getFailure()?.type, LogWorkoutSetFailureType.unavailable);
    expect(repository.writes, isEmpty);
  });

  test('Resume and extra rows preserve fractions, newer edits and independent identities', () async {
    final workout = _workout('reps_weight', recorded: [previous]);
    final exercises = [WorkoutExercise(workout.plan.single, workout.exercises.single)];
    final next = const ResolveWorkoutProgressUseCase().resume(exercises: exercises, workout: workout)!;
    const second = PlannedWorkoutSetInputTarget('row', 'second');
    final edited = const ChangeWorkoutSetInputUseCase().execute(
      target: second,
      exercises: exercises,
      drafts: const WorkoutSetDrafts(),
      repetitions: 10,
    );
    final resumed = edited.withProgress(exercises, next);
    expect((resumed[second]?.weightKg, resumed[second]?.repetitions), (57.5, 10));
    WorkoutSetDrafts add(WorkoutSetDrafts drafts) => const AddExtraWorkoutSetUseCase().execute(
      workout: workout,
      exercises: exercises,
      exerciseIndex: 0,
      currentExerciseIndex: 0,
      currentSetIndex: 1,
      drafts: drafts,
    );
    final added = add(resumed);
    final extra = ExtraWorkoutSetInputTarget('row', added.extras['row']!.keys.single);
    final draft = added[extra]!;
    final result = await log.execute(workout: workout, target: extra, draft: draft, elapsedSeconds: 11);
    final set = result.getSuccess()!;
    expect((set.plannedSetId, set.weightKg, set.repetitions, set.startedAtMs), (null, 57.5, 10, null));
    final changed = const ChangeWorkoutSetInputUseCase().execute(
      target: extra,
      exercises: exercises,
      drafts: added,
      repetitions: 12,
    );
    expect(changed.recorded(extra, draft)[extra]?.repetitions, 12);
    final cleared = added.recorded(extra, draft);
    expect(cleared.extras, isEmpty);
    expect(add(cleared)[extra], isNull);
    expect(added[extra], same(draft));
  });

  test('The repository failure keeps its cancellation flag', () async {
    const failure = LogWorkoutSetFailure.unknown(ApiError(type: ApiErrorType.cancelled));
    repository.failure = failure;
    final result = await log.execute(workout: _workout('reps'), target: target, draft: null);
    expect(result.getFailure(), same(failure));
    expect(result.getFailure()!.displayableError().cancelled, isTrue);
  });
}
