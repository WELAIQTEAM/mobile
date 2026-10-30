import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';

class WorkoutOverviewNavigator {
  const WorkoutOverviewNavigator(this._navigator);

  final AppNavigator _navigator;

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void close() => _navigator.pop();

  void openWorkout(
    String id,
    String title,
    List<WorkoutExercise> exercises,
  ) => _navigator.push(
    WorkoutRoute.path,
    extra: WorkoutInitialParams(
      workoutId: id,
      workoutTitle: title,
      exercises: exercises,
    ),
  );
}
