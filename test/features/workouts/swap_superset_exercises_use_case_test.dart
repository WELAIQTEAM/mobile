import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercises_use_case.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/swap_superset_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/remove_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/swap_superset_exercises_use_case.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_navigator.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements WorkoutRepository {
  final orders = <List<String>>[];
  final responses = <Completer<Either<ReorderWorkoutExercisesFailure, Workout>>>[];

  @override
  Future<Either<ReorderWorkoutExercisesFailure, Workout>> reorderExercises({
    required String workoutId,
    required List<String> plannedExerciseIds,
  }) {
    orders.add(plannedExerciseIds);
    final response = Completer<Either<ReorderWorkoutExercisesFailure, Workout>>();
    responses.add(response);
    return response.future;
  }
}

class _Navigator extends Fake implements WorkoutOverviewNavigator {
  final errors = <DisplayableError>[];
  int closed = 0;
  Workout? finished;
  @override
  void close() => closed++;
  @override
  void openCompletedWorkout(Workout workout) => finished = workout;
  @override
  void showError(DisplayableError error) => errors.add(error);
}

class _Start extends Fake implements StartWorkoutUseCase {}

class _Watch extends Fake implements WatchSync {}

class _Catalog extends Fake implements GetCatalogExercisesUseCase {}

class _Warmup extends Fake implements ExerciseVideoWarmup {
  @override
  void warm(List<String?> urls) {}
  @override
  void clear() {}
}

const _exercise = Exercise(id: 'same', name: 'Press', measurementType: 'reps', categoryId: 1, muscles: []);
const _original = ['a', 'b', 'c', 'solo'];

Workout _workout(List<String> ids, {String status = 'in_progress', bool missingCatalog = false}) => Workout(
  templateId: 't',
  id: 'w',
  title: 'Workout',
  status: status,
  exercises: missingCatalog ? const [] : const [_exercise],
  plan: [
    for (final (position, id) in ids.indexed)
      PlannedExercise(
        id: id,
        exerciseId: _exercise.id,
        position: position,
        supersetId: id == 'solo' ? null : 'group',
        sets: const [],
      ),
  ],
);

void main() {
  late _Repository repo;
  late LoadWorkoutOverviewUseCase overview;
  late SwapSupersetExercisesUseCase swap;
  late _Navigator navigator;

  setUp(() {
    repo = _Repository();
    overview = LoadWorkoutOverviewUseCase(repo);
    swap = SwapSupersetExercisesUseCase(ReorderWorkoutExercisesUseCase(repo), overview);
    navigator = _Navigator();
  });

  WorkoutOverviewViewModel open() {
    final params = WorkoutOverviewInitialParams.fromWorkout(_workout(_original));
    final vm = WorkoutOverviewViewModel(
      WorkoutOverviewPresentationViewState.initial(params),
      params,
      navigator,
      overview,
      _Start(),
      _Watch(),
      _Warmup(),
      swap,
      RemovePlannedExerciseUseCase(repo),
      _Catalog(),
      AddPlannedExerciseUseCase(repo),
    )..initialize();
    addTearDown(() async {
      if (!vm.isClosed) await vm.close();
    });
    return vm;
  }

  test('Template swaps stay local and preserve replacement scope and the original plan', () async {
    final template = WorkoutTemplate(
      programId: 'p',
      templateId: 't',
      title: 'Workout',
      plan: _workout(_original).plan,
      exercises: const [_exercise],
    );
    final edited = template.withRows(
      _original,
      replaceRow: 'a',
      replacement: const Exercise(id: 'other', name: 'Fly', measurementType: 'reps', categoryId: 1, muscles: []),
      useInFutureWorkouts: true,
    );
    final original = overview.contentFor(edited).getSuccess()!;
    final preview = swap.swap(original, supersetId: 'group', index: 0).getSuccess()!;
    final request = WorkoutStartRequest.fromTemplate(preview.workout as WorkoutTemplate);
    expect(request.exerciseOrder, ['b', 'a', 'c', 'solo']);
    expect(request.futureRows, {'a'});
    expect(request.replacements, {'a': 'other'});
    expect(template.exerciseOrder, isNull);
    expect(original.exercises.first.planned.id, 'a');
    expect(swap.hasPending, isFalse);
    await swap.save();
    expect(repo.orders, isEmpty);
  });

  test('Out-of-range, missing, disconnected and finished groups are ignored', () {
    for (final (workout, group, index) in [
      (_workout(_original), 'group', -1),
      (_workout(_original), 'group', 2),
      (_workout(_original), 'unknown', 0),
      (_workout(['a', 'solo', 'b', 'c']), 'group', 2),
      (_workout(_original, status: 'finished'), 'group', 0),
    ]) {
      final result = swap.swap(overview.contentFor(workout).getSuccess()!, supersetId: group, index: index);
      expect(result.isSuccess, isTrue);
      expect(result.getSuccess(), isNull);
      expect(swap.hasPending, isFalse);
    }
  });

  testWidgets('Rapid swaps render immediately and send the last row order once after 300 ms', (tester) async {
    final vm = open();
    vm.swapSupersetExercises('group', 0);
    await tester.pump(const Duration(milliseconds: 200));
    vm.swapSupersetExercises('group', 1);
    const latest = ['b', 'c', 'a', 'solo'];
    expect(vm.state.exercises.map((row) => row.planned.id), latest);
    expect(vm.state.isSavingOrder, isTrue);
    await tester.pump(const Duration(milliseconds: 299));
    expect(repo.orders, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(repo.orders, [latest]);
    repo.responses.single.complete(right(_workout(latest)));
    await tester.pump();
    expect(vm.state.isSavingOrder, isFalse);
    expect(vm.state.workout!.plan.map((row) => row.id), latest);
    await vm.close();
  });

  test('Back drains pending writes and a failed second write restores the first confirmation', () async {
    final vm = open();
    vm.swapSupersetExercises('group', 0);
    final leaving = vm.navigateBack();
    const first = ['b', 'a', 'c', 'solo'];
    expect(repo.orders, [first]);
    vm.swapSupersetExercises('group', 1);
    const latest = ['b', 'c', 'a', 'solo'];
    expect(repo.orders, hasLength(1));
    final confirmed = _workout(first);
    repo.responses.first.complete(right(confirmed));
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.exercises.map((row) => row.planned.id), latest);
    expect(repo.orders, [first, latest]);
    expect(vm.state.workout, same(confirmed));
    expect(vm.state.isSavingOrder, isTrue);
    expect(navigator.closed, 0);
    repo.responses.last.complete(
      left(const ReorderWorkoutExercisesFailure.unknown(ApiError(type: ApiErrorType.timeout))),
    );
    await leaving;
    expect(vm.state.workout, same(confirmed));
    expect(vm.state.exercises.map((row) => row.planned.id), first);
    expect(vm.state.isSavingOrder, isFalse);
    expect(navigator.errors, hasLength(1));
    expect(navigator.closed, 0);
    await vm.navigateBack();
    expect(navigator.closed, 1);
  });

  test('Repeated back taps share the write and close the overview once', () async {
    final vm = open();
    vm.swapSupersetExercises('group', 1);
    final first = vm.navigateBack();
    final second = vm.navigateBack();
    expect(repo.orders, hasLength(1));
    expect(navigator.closed, 0);
    repo.responses.single.complete(right(_workout(repo.orders.single)));
    await Future.wait([first, second]);
    expect(navigator.closed, 1);
    expect(vm.state.isSavingOrder, isFalse);
  });

  test('Cancellation rolls back the preview and discards queued changes without an error', () async {
    final vm = open();
    vm.swapSupersetExercises('group', 0);
    final leaving = vm.navigateBack();
    vm.swapSupersetExercises('group', 1);
    repo.responses.single.complete(
      left(const ReorderWorkoutExercisesFailure.unknown(ApiError(type: ApiErrorType.cancelled))),
    );
    await leaving;
    expect(vm.state.exercises.map((row) => row.planned.id), _original);
    expect(vm.state.isSavingOrder, isFalse);
    expect(navigator.errors, isEmpty);
    expect(navigator.closed, 0);
    expect(swap.hasPending, isFalse);
  });

  test('A missing exercise in the response returns the confirmed snapshot and original failure', () async {
    final content = overview.contentFor(_workout(_original)).getSuccess()!;
    swap.swap(content, supersetId: 'group', index: 0);
    final saving = swap.save();
    repo.responses.single.complete(right(_workout(repo.orders.single, missingCatalog: true)));
    final failure = (await saving).getFailure()!;
    expect(failure.type, SwapSupersetExercisesFailureType.invalidContent);
    expect(failure.error.type, ApiErrorType.invalidResponse);
    expect(failure.confirmed, same(content));
    expect(swap.hasPending, isFalse);
  });

  test('A response for another workout cannot replace the current overview or trigger navigation', () async {
    final vm = open();
    vm.swapSupersetExercises('group', 0);
    final leaving = vm.navigateBack();
    repo.responses.single.complete(
      right(
        const Workout(templateId: 't', id: 'another', title: 'Other', status: 'finished', plan: []),
      ),
    );
    await leaving;
    expect(navigator.finished, isNull);
    expect(navigator.closed, 0);
    expect(navigator.errors, hasLength(1));
    expect(vm.state.workout?.id, 'w');
    expect(vm.state.exercises.map((row) => row.planned.id), _original);
    expect(vm.state.isSavingOrder, isFalse);
  });

  test('Finished workout replaces the overview without a second navigation or write', () async {
    final vm = open();
    vm.swapSupersetExercises('group', 0);
    final leaving = vm.navigateBack();
    vm.swapSupersetExercises('group', 1);
    final finished = _workout(_original, status: 'finished', missingCatalog: true);
    repo.responses.single.complete(right(finished));
    await leaving;
    expect(navigator.finished, same(finished));
    expect(navigator.closed, 0);
    expect(repo.orders, hasLength(1));
    expect(swap.hasPending, isFalse);
  });

  test('Closing the screen flushes the order without presenting a late error', () async {
    final vm = open();
    vm.swapSupersetExercises('group', 0);
    final closing = vm.close();
    repo.responses.single.completeError(StateError('offline'));
    await closing;
    expect(vm.isClosed, isTrue);
    expect(repo.orders, hasLength(1));
    expect(navigator.errors, isEmpty);
  });
}
