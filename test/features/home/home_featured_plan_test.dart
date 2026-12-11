import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'dart:async';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';

import 'package:dartz/dartz.dart';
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
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Workouts extends Fake implements WorkoutRepository {
  final today = DateTime.now();
  @override
  Future<Either<ListWorkoutsFailure, List<Workout>>> list({
    String? programId,
    List<String>? status,
    DateTime? scheduledFrom,
    DateTime? scheduledTo,
    WorkoutListSort? sort,
    int limit = 50,
    int offset = 0,
  }) async => right([if (status?.length != 1) detail(8)]);
  Workout detail(int reps) => Workout(
    scheduledDate: today,
    exercises: const [Exercise(id: 'squat', name: 'Squat', measurementType: 'reps', categoryId: 1, muscles: [])],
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

class _Preview extends LoadHomeUseCase {
  _Preview(this.repo) : super(repo);
  final _Workouts repo;
  @override
  Future<Either<LoadHomeFailure, HomeContent>> execute({String? programId, required DateTime date}) async {
    final w = repo.detail(8);
    return right(
      HomeContent(
        workouts: [],
        recommendedId: w.id,
        templates: [
          WorkoutTemplate(programId: 'p', templateId: w.id, title: w.title, plan: w.plan, exercises: w.exercises),
        ],
      ),
    );
  }
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  final response = Completer<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>>();
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> execute({
    required DateTime fromDate,
    required DateTime toDate,
  }) => response.future;
}

class _Navigator extends Fake implements HomeNavigator {
  final resumed = <String>[];
  final previews = <String>[];

  @override
  void resumeWorkout(Workout workout) => resumed.add(workout.id);

  @override
  void openWorkout(Workout workout, {DateTime? date}) => previews.add(workout.id);
}

class _Progress extends Fake implements LoadExerciseProgressUseCase {}

void main() {
  test('Today card shows working sets and reps for weighted exercises', () {
    final workout = Workout(
      id: 'w',
      title: 'Legs',
      status: 'scheduled',
      plan: [
        PlannedExercise(
          id: 'p',
          exerciseId: 'squat',
          position: 0,
          sets: [
            const PlannedSet(id: 'warmup', position: 0, kind: 'warmup', minReps: 5),
            for (var i = 1; i <= 3; i++)
              PlannedSet(id: 's$i', position: i, kind: 'working', minReps: 15, targetWeightKg: i * 10),
          ],
        ),
      ],
    );
    expect(homeFeaturedExercises(workout).single.detail, '3 × 15');
  });

  test('Completion takes the day card and leaves every template available for another start', () {
    final day = DateTime(2026, 12, 9);
    final legs = WorkoutTemplate(programId: 'p', templateId: 'legs', title: 'Legs', plan: []);
    final back = WorkoutTemplate(programId: 'p', templateId: 'back', title: 'Back', plan: []);
    final before = HomePresentationViewState(
      selectedDate: day,
      calendarStart: DateTime(2026, 12, 7),
      loadResult: FutureResult.success(
        right(HomeContent(workouts: [], recommendedId: legs.id, templates: [legs, back])),
      ),
    );
    expect(before.recommendedWorkouts, [legs]);
    expect(before.otherWorkouts, [back]);

    for (final template in [legs, back]) {
      final done = Workout(
        id: 'session',
        programId: 'p',
        templateId: template.id,
        title: template.title,
        status: 'finished',
        startedAt: day,
        finishedAt: day,
        plan: [],
      );
      final immediate = before.copyWith(awaitingHistory: {done.id: done});
      final fromHistory = before.copyWith(
        historyResult: FutureResult.success(
          right([
            WorkoutHistory(
              id: done.id,
              programId: 'p',
              templateId: template.id,
              title: template.title,
              startedAt: day,
              finishedAt: day,
              exercises: [],
            ),
          ]),
        ),
      );
      for (final state in [immediate, fromHistory]) {
        expect(state.recommendedWorkouts.map((w) => w.id), [done.id]);
        expect(state.otherWorkouts, [legs, back]);
      }
    }
  });

  test('Returning home keeps Resume and opens the running instance from its template', () async {
    final history = _History()..response.complete(right([]));
    final reads = HomeReads(_Preview(_Workouts()), history);
    final navigator = _Navigator();
    final vm = HomeViewModel(
      HomePresentationViewState.initial(const HomeInitialParams()),
      navigator,
      reads,
      _Progress(),
    );
    addTearDown(reads.close);
    addTearDown(vm.close);
    await vm.load();
    final template = vm.state.recommendedWorkouts.single as WorkoutTemplate;
    final session = Workout(id: 'run', templateId: template.id, title: template.title, status: 'in_progress', plan: []);
    vm.visible = false;
    reads.started(session);
    vm.visible = true;
    await vm.resume();
    expect(vm.state.liveWorkout?.workout.id, session.id);
    vm.openWorkout(template);
    vm.openWorkout(session);
    vm.openWorkout(WorkoutTemplate(programId: 'p', templateId: 'other', title: template.title, plan: []));
    expect(navigator.resumed, ['run', 'run']);
    expect(navigator.previews, ['other']);
  });

  test('Featured targets come from the list while history is pending', () async {
    final workouts = _Workouts();
    final history = _History();
    final vm = HomeViewModel(
      HomePresentationViewState.initial(const HomeInitialParams()),
      _Navigator(),
      HomeReads(_Preview(workouts), history),
      _Progress(),
    );
    addTearDown(vm.close);
    final initialLoad = vm.load();
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.showEmptyDay, isFalse);
    expect(vm.state.recommendedWorkouts.single.id, 'legs');
    expect(vm.state.featuredExercises['legs'], [(name: 'Squat', detail: '1 × 8')]);
    history.response.complete(right([]));
    await initialLoad;
    vm.selectDate(workouts.today.add(const Duration(days: 2)));
    vm.selectDate(workouts.today);
    expect(vm.state.featuredExercises['legs']!.single.detail, '1 × 8');
  });
}
