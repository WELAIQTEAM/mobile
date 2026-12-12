import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/data/pending_workout_starts.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercises_use_case.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/data/mappers/workout_json_mapper.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/remove_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_navigator.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Workouts extends Fake implements WorkoutRepository {
  int reads = 0;
  String status = 'in_progress';
  @override
  Future<Either<GetWorkoutByIdFailure, Workout>> getById(String id) async {
    reads++;
    return right(
      Workout(
        templateId: 't',
        id: id,
        title: 'Legs',
        status: status,
        plan: status == 'finished'
            ? const [PlannedExercise(id: 'plan', exerciseId: 'deleted', position: 0, sets: [])]
            : const [],
      ),
    );
  }
}

class _Navigator extends Fake implements AppNavigator {
  final completedIds = <String>[];
  @override
  void replace(String location, {Object? extra}) {
    expect(location, WorkoutJournalDetailsRoute.path);
    completedIds.add((extra as WorkoutJournalDetailsInitialParams).workoutId);
  }
}

class _Watch extends Fake implements WatchSync {}

class _Cache extends Fake implements ExerciseVideoCache {}

class _Catalog extends Fake implements CatalogRepository {}

void main() {
  test('overview stays open for unfinished workouts and replaces itself once when finished', () async {
    final repository = _Workouts();
    final navigation = _Navigator();
    final watch = _Watch();
    final listed = WorkoutJsonMapper.mapList([
      {
        'id': 'legs',
        'template_id': 't',
        'title': 'Legs',
        'status': 'in_progress',
        'started_at_ms': 1000,
        'plan': [
          {
            'id': 'p',
            'exercise_id': 'e',
            'position': 0,
            'sets': [
              {'id': 's', 'position': 0, 'set_kind': 'working'},
            ],
          },
        ],
        'executions': [
          {
            'id': 'x',
            'planned_exercise_id': 'p',
            'outcome': 'performed',
            'sets': [
              {'id': 'xs', 'planned_set_id': 's', 'outcome': 'performed', 'reps': 8},
            ],
          },
        ],
        'exercises': [
          {'id': 'e', 'name': 'Squat', 'measurement_type': 'reps', 'category_id': 1, 'muscles': []},
        ],
      },
    ]).single;
    final params = WorkoutOverviewInitialParams.fromWorkout(listed);
    final model = WorkoutOverviewViewModel(
      WorkoutOverviewPresentationViewState.initial(params),
      params,
      WorkoutOverviewNavigator(navigation),
      LoadWorkoutOverviewUseCase(repository),
      StartWorkoutUseCase(repository, watch, PendingWorkoutStarts('test')),
      watch,
      ExerciseVideoWarmup(_Cache()),
      ReorderWorkoutExercisesUseCase(repository),
      RemovePlannedExerciseUseCase(repository),
      GetCatalogExercisesUseCase(_Catalog()),
      AddPlannedExerciseUseCase(repository),
    );
    addTearDown(model.close);
    model.initialize();
    expect(model.state.workout, same(listed));
    expect(model.state.exercises.single.exercise.name, 'Squat');
    expect(listed.executions.single.sets.single.repetitions, 8);
    expect(repository.reads, 0);
    await model.load();
    expect(model.state.workout?.status, 'in_progress');
    expect(navigation.completedIds, isEmpty);
    repository.status = 'finished';
    await Future.wait([model.load(), model.load()]);
    expect(navigation.completedIds, ['legs']);
    expect(model.state.workout?.status, isNot('finished'));
  });
}
