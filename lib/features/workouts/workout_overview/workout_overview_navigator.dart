import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_exercise_picker.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';

import 'package:fitai/features/workouts/domain/model/workout_template.dart';

class WorkoutOverviewNavigator {
  const WorkoutOverviewNavigator(this._navigator);

  final AppNavigator _navigator;

  Future<WorkoutExerciseAction?> openExercise(ExerciseViewerInitialParams params) =>
      _navigator.push<WorkoutExerciseAction>(ExerciseViewerRoute.path, extra: params);

  Future<WorkoutExerciseAction?> showExerciseActions(
    WorkoutExercise exercise, {
    int? supersetNumber,
    bool allowDelete = true,
  }) => _navigator.showSheet(
    (context) => showWorkoutExerciseActions(
      context: context,
      exercise: exercise,
      supersetNumber: supersetNumber,
      allowDelete: allowDelete,
    ),
  );

  Future<String?> pickExercise(LoadExercisePage load) => _navigator.showSheet(
    (context) => showWorkoutExercisePicker(context, load),
  );

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void openCompletedWorkout(Workout workout) => _navigator.replace(
    WorkoutJournalDetailsRoute.path,
    extra: WorkoutJournalDetailsInitialParams.fromWorkout(workout),
  );

  void close() {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
    }
  }

  Future<Workout?> reorder(Workout workout, List<WorkoutExercise> exercises) => _navigator.push<Workout>(
    WorkoutReorderRoute.path,
    extra: WorkoutReorderInitialParams(
      workoutId: workout.id,
      workoutTitle: workout.title,
      exercises: exercises,
      template: workout is WorkoutTemplate ? workout : null,
    ),
  );

  Future<Workout?> replaceExercise(WorkoutReplaceExerciseInitialParams params) =>
      _navigator.push<Workout>(WorkoutReplaceExerciseRoute.path, extra: params);

  Future<void> openWorkout(
    Workout workout,
    List<WorkoutExercise> exercises,
  ) async {
    await _navigator.push<void>(
      WorkoutRoute.path,
      extra: WorkoutInitialParams.fromWorkout(workout, exercises: exercises),
    );
  }
}
