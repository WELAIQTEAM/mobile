import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';

class WorkoutOverviewNavigator {
  const WorkoutOverviewNavigator(this._navigator);

  final AppNavigator _navigator;

  Future<WorkoutExerciseAction?> showExerciseActions(WorkoutExercise exercise, {
    required bool canReplace, required bool canReorder,
  }) => _navigator.showSheet((context) => showWorkoutExerciseActions(
    context: context, exercise: exercise, canReplace: canReplace, canReorder: canReorder,
  ));

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void close() {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
    }
  }

  Future<Workout?> reorder(Workout workout, List<WorkoutExercise> exercises) => _navigator.push<Workout>(
    WorkoutReorderRoute.path,
    extra: WorkoutReorderInitialParams(workoutId: workout.id, exercises: exercises),
  );

  Future<Exercise?> replaceExercise(WorkoutReplaceExerciseInitialParams params) =>
      _navigator.push<Exercise>(WorkoutReplaceExerciseRoute.path, extra: params);

  Future<void> openWorkout(
    String id,
    String title,
    List<WorkoutExercise> exercises,
  ) async {
    await _navigator.push<void>(
      WorkoutRoute.path,
      extra: WorkoutInitialParams(
        workoutId: id,
        workoutTitle: title,
        exercises: exercises,
      ),
    );
  }
}
