import 'package:fitai/features/workouts/domain/model/failures/finish_workout_failure.dart';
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
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_navigator.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

const finished = Workout(templateId: 't', id: 'one', title: 'Workout', status: 'finished', plan: []);

class _Read extends Fake implements GetWorkoutByIdUseCase {
  Workout workout = finished;
  @override
  Future<Either<GetWorkoutByIdFailure, Workout>> execute(String id) async => right(workout);
}

class _Repo extends Fake implements WorkoutRepository {
  final deleted = <String>[];
  DeleteWorkoutFailure? deleteFailure;
  @override
  Future<Either<DeleteWorkoutFailure, Unit>> delete({required String workoutId}) async {
    deleted.add(workoutId);
    final failure = deleteFailure;
    return failure == null ? right(unit) : left(failure);
  }

  int calls = 0;
  @override
  Future<Either<FinishWorkoutFailure, Workout>> finish({
    required String workoutId,
    required List<String> skippedPlannedExerciseIds,
    required List<String> skippedPlannedSetIds,
  }) {
    calls++;
    throw StateError('Results must not finish the workout');
  }
}

class _Nav extends Fake implements WorkoutCompletionNavigator {
  int closes = 0;
  final errors = <DisplayableError>[];
  final choice = Completer<WorkoutPromptChoice?>();

  int exitSheets = 0;
  @override
  Future<WorkoutPromptChoice?> confirmDiscard(String title) {
    exitSheets++;
    return choice.future;
  }

  @override
  void close() => closes++;
  @override
  void showError(DisplayableError error) => errors.add(error);
}

class _Muscles extends Fake implements GetCatalogMusclesUseCase {}

class _Progress extends Fake implements LoadExerciseProgressUseCase {}

void main() {
  late _Repo repo;
  late _Read read;
  late _Nav nav;
  late WorkoutCompletionViewModel vm;
  setUp(() {
    repo = _Repo();
    read = _Read();
    nav = _Nav();
    vm = WorkoutCompletionViewModel(
      WorkoutCompletionPresentationViewState.initial(const WorkoutCompletionInitialParams(workout: finished)),
      nav,
      read,
      _Muscles(),
      _Progress(),
      DeleteWorkoutUseCase(repo),
    )..initialize();
  });
  tearDown(() => vm.close());
  test('Discard deletes the current session once and leaves without finishing it', () async {
    final exit = vm.discard();
    await vm.discard();
    nav.choice.complete(WorkoutPromptChoice.discard);
    await exit;
    expect(repo.deleted, [finished.id]);
    expect(repo.calls, 0);
    expect(nav.closes, 1);
  });
  test('Closing results does not write to the server or ask for confirmation', () {
    vm.dismiss();
    expect(nav.closes, 1);
    expect(nav.exitSheets, 0);
    expect(repo.calls, 0);
    expect(repo.deleted, isEmpty);
  });
  test('Keep workout dismisses only the confirmation', () async {
    final exit = vm.discard();
    await vm.discard();
    nav.choice.complete(WorkoutPromptChoice.cancel);
    await exit;
    expect(nav.exitSheets, 1);
    expect(repo.calls, 0);
    expect(nav.closes, 0);
  });
  test('Failed deletion keeps results open and allows a retry', () async {
    repo.deleteFailure = const DeleteWorkoutFailure.unknown(ApiError(type: ApiErrorType.network));
    nav.choice.complete(WorkoutPromptChoice.discard);
    await vm.discard();
    expect(nav.errors, hasLength(1));
    expect(nav.closes, 0);
    expect(vm.state.canSave, isTrue);
    repo.deleteFailure = null;
    await vm.discard();
    expect(nav.closes, 1);
  });
}
