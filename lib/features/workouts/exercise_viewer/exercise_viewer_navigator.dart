import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';

class ExerciseViewerNavigator {
  const ExerciseViewerNavigator(this._navigator);
  final AppNavigator _navigator;

  void close([WorkoutExerciseAction? action]) {
    if (_navigator.canPop) {
      _navigator.pop(action);
    } else {
      _navigator.go(HomeRoute.path);
    }
  }

  Future<WorkoutExerciseAction?> actions(ExerciseViewerInitialParams params) => _navigator.showSheet(
    (context) => showWorkoutExerciseActions(
      context: context,
      exercise: params.item!,
      supersetNumber: params.group?.number,
      allowDelete: params.allowDelete,
    ),
  );
}
