import 'package:fitai/features/home/data/home_reads.dart';
import 'dart:async';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/home/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_navigator.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

class _Workouts extends Fake implements WorkoutRepository {
  final today = DateTime.now();
  final requests = <Completer<Either<ApiError, Workout>>>[];
  late final summary = WorkoutSummary(
    id: 'legs',
    title: 'Legs',
    status: 'scheduled',
    scheduledDate: today,
    exercises: const [Exercise(id: 'squat', name: 'Squat', measurementType: 'reps', categoryId: 1, muscles: [])],
  );
  @override
  Future<Either<ApiError, List<WorkoutSummary>>> list({
    List<String>? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    int limit = 50,
    int offset = 0,
  }) async => right([summary]);
  @override
  Future<Either<ApiError, Workout>> getById(String id) {
    final request = Completer<Either<ApiError, Workout>>();
    requests.add(request);
    return request.future;
  }

  Workout detail(int reps) => Workout(
    id: 'legs',
    title: 'Legs',
    status: 'scheduled',
    plan: [
      PlannedExercise(
        id: 'p',
        exerciseId: 'squat',
        position: 0,
        sets: [
          PlannedSet(id: 's', position: 0, kind: 'working', minReps: reps),
        ],
      ),
    ],
  );
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  final response = Completer<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>>();
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> execute({
    required DateTime fromDate,
    required DateTime toDate,
  }) => response.future;
}

class _Navigator extends Fake implements HomeNavigator {}

class _Progress extends Fake implements LoadExerciseProgressUseCase {}

void main() {
  test('Featured targets arrive independently, are reused on date switches, and refresh ignores stale plans', () async {
    final workouts = _Workouts();
    final history = _History();
    final vm = HomeViewModel(
      HomePresentationViewState.initial(const HomeInitialParams()),
      _Navigator(),
      HomeReads(LoadHomeUseCase(workouts), history),
      CreateWorkoutUseCase(workouts),
      GetWorkoutByIdUseCase(workouts),
      _Progress(),
    );
    addTearDown(vm.close);
    final initialLoad = vm.load();
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.isLoading, isFalse);
    expect(vm.state.recommendedWorkouts.single.id, 'legs');
    history.response.complete(right([]));
    await initialLoad;
    expect(vm.state.recommendedWorkouts.single.title, 'Legs');
    expect(vm.state.featuredExercises, isEmpty);
    vm.selectDate(workouts.today);
    expect(workouts.requests, hasLength(1));
    workouts.requests.first.complete(left(const ApiError(type: ApiErrorType.network)));
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.recommendedWorkouts.single.title, 'Legs');
    expect(vm.state.canRetryLoad, isFalse);

    await vm.load();
    await vm.load();
    expect(workouts.requests, hasLength(3));
    workouts.requests.last.complete(right(workouts.detail(8)));
    workouts.requests[1].complete(right(workouts.detail(6)));
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.featuredExercises['legs'], [(name: 'Squat', detail: '1 × 8')]);
    vm.selectDate(workouts.today.add(const Duration(days: 2)));
    vm.selectDate(workouts.today);
    expect(workouts.requests, hasLength(3));
    expect(vm.state.featuredExercises['legs']!.single.detail, '1 × 8');
  });
}
