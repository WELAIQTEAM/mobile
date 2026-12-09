import 'package:fitai/features/workouts/domain/model/failures/delete_workout_failure.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_use_case.dart';
import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/finish_workout_use_case.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_navigator.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

const running = Workout(id: 'one', title: 'Workout', status: 'in_progress', plan: []);
const finished = Workout(id: 'one', title: 'Workout', status: 'finished', plan: []);

class _Read extends Fake implements GetWorkoutByIdUseCase {
  Workout workout = running;
  @override
  Future<Either<GetWorkoutByIdFailure, Workout>> execute(String id) async => right(workout);
}

class _Repo extends Fake implements WorkoutRepository {
  final deleted = <String>[];
  @override
  Future<Either<DeleteWorkoutFailure, Unit>> delete({required String workoutId}) async {
    deleted.add(workoutId);
    return right(unit);
  }

  int calls = 0;
  final response = Completer<Either<ApiError, Workout>>();
  @override
  Future<Either<ApiError, Workout>> finish({
    required String workoutId,
    required List<String> skippedPlannedExerciseIds,
    required List<String> skippedPlannedSetIds,
  }) {
    calls++;
    return response.future;
  }
}

class _Nav extends Fake implements WorkoutCompletionNavigator {
  final results = <WorkoutCompletionResult?>[];
  final errors = <DisplayableError>[];
  final choice = Completer<WorkoutPromptChoice?>();
  bool home = false;
  @override
  void openHome() => home = true;
  int exitSheets = 0;
  @override
  Future<WorkoutPromptChoice?> confirmExit() {
    exitSheets++;
    return choice.future;
  }

  @override
  void close([WorkoutCompletionResult? result]) => results.add(result);
  @override
  void showError(DisplayableError error) => errors.add(error);
}

class _Muscles extends Fake implements GetCatalogMusclesUseCase {}

class _Progress extends Fake implements LoadExerciseProgressUseCase {}

void main() {
  late List<Workout> published;
  late _Repo repo;
  late _Read read;
  late _Nav nav;
  late WorkoutCompletionViewModel vm;
  setUp(() {
    published = [];
    repo = _Repo();
    read = _Read();
    nav = _Nav();
    vm = WorkoutCompletionViewModel(
      WorkoutCompletionPresentationViewState.initial(const WorkoutCompletionInitialParams(workout: running)),
      nav,
      FinishWorkoutUseCase(repo, published.add),
      read,
      _Muscles(),
      _Progress(),
      DeleteWorkoutUseCase(repo),
    )..initialize();
  });
  tearDown(() => vm.close());
  test('Discard deletes the current session once and leaves without finishing it', () async {
    final exit = vm.requestExit();
    await vm.requestExit();
    nav.choice.complete(WorkoutPromptChoice.discard);
    await exit;
    expect(repo.deleted, [running.id]);
    expect(repo.calls, 0);
    expect(nav.home, isTrue);
  });
  test('Opening, toggling, closing do not finish the session; Review waits for finish', () async {
    expect(vm.state.countInStats, isTrue);
    vm.setCountInStats(false);
    expect(vm.state.countInStats, isFalse);
    vm.dismiss();
    expect(repo.calls, 0);
    final result = vm.review();
    expect(nav.results, [null]);
    repo.response.complete(right(finished));
    await result;
    expect(repo.calls, 1);
    expect(nav.results, [null, (destination: WorkoutCompletionDestination.review, workout: finished)]);
  });
  test('Concurrent Save and Review finish once and keep the first destination', () async {
    vm.setCountInStats(false);
    final first = vm.save();
    await vm.review();
    expect(vm.state.saving, isTrue);
    vm.dismiss();
    expect(nav.results, isEmpty);
    repo.response.complete(right(finished));
    await first;
    expect(repo.calls, 1);
    expect(published, [finished]);
    expect(nav.results, [(destination: WorkoutCompletionDestination.saved, workout: finished)]);
  });
  test('Cancel and repeated back presses keep completion open without finishing', () async {
    final exit = vm.requestExit();
    await vm.requestExit();
    nav.choice.complete(WorkoutPromptChoice.cancel);
    await exit;
    expect(nav.exitSheets, 1);
    expect(repo.calls, 0);
    expect(nav.results, isEmpty);
  });
  test('Save from the leave sheet waits for a successful finish', () async {
    final exit = vm.requestExit();
    nav.choice.complete(WorkoutPromptChoice.confirm);
    await Future<void>.delayed(Duration.zero);
    expect(repo.calls, 1);
    expect(nav.results, isEmpty);
    repo.response.complete(right(finished));
    await exit;
    expect(published, [finished]);
    expect(nav.results, [(destination: WorkoutCompletionDestination.saved, workout: finished)]);
  });

  test('A lost response can be retried without finishing twice', () async {
    repo.response.complete(left(const ApiError(type: ApiErrorType.timeout)));
    await vm.save();
    expect(vm.state.canSave, isTrue);
    expect(nav.errors, hasLength(1));
    expect(nav.results, isEmpty);
    expect(published, isEmpty);
    read.workout = finished;
    await vm.save();
    expect(repo.calls, 1);
    expect(published, [finished]);
    expect(nav.results, [(destination: WorkoutCompletionDestination.saved, workout: finished)]);
  });
}
