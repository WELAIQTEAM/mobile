import 'package:fitai/features/workouts/workout/workout_finish_sheet.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';

class WorkoutNavigator {
  const WorkoutNavigator(this._navigator);

  final AppNavigator _navigator;

  Future<Duration?> chooseRestDuration(RestDurationInitialParams params) =>
      _navigator.push<Duration>(RestDurationRoute.path, extra: params);

  Future<WorkoutExerciseAction?> showExerciseActions(WorkoutExercise exercise) => _navigator.showSheet(
    (context) => showWorkoutExerciseActions(
      context: context,
      exercise: exercise,
    ),
  );

  Future<Workout?> replaceExercise(WorkoutReplaceExerciseInitialParams params) =>
      _navigator.push<Workout>(WorkoutReplaceExerciseRoute.path, extra: params);

  Future<Workout?> reorderExercises(String workoutId, List<WorkoutExercise> exercises, {String workoutTitle = ''}) => _navigator.push<Workout>(
    WorkoutReorderRoute.path,
    extra: WorkoutReorderInitialParams(workoutId: workoutId, workoutTitle: workoutTitle, exercises: exercises),
  );

  void openWorkoutDetails(String workoutId) {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(WorkoutOverviewRoute.path, extra: WorkoutOverviewInitialParams(workoutId: workoutId));
    }
  }

  void closeWorkout() {
    if (_navigator.canPop) {
      _navigator.pop();
    } else {
      _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
    }
  }

  Future<bool?> confirmFinish(int unloggedSets) =>
      _navigator.showSheet((context) => showWorkoutFinishSheet(context, unloggedSets));

  Future<WorkoutCompletionResult?> openCompletion(WorkoutCompletionInitialParams params) =>
      _navigator.push<WorkoutCompletionResult>(WorkoutCompletionRoute.path, extra: params);

  void openCompletedWorkout(String workoutId, {JournalDetailsMode mode = JournalDetailsMode.history}) {
    _navigator.go(WorkoutJournalRoute.path, extra: const WorkoutJournalInitialParams());
    _navigator.push(
      WorkoutJournalDetailsRoute.path,
      extra: WorkoutJournalDetailsInitialParams(workoutId: workoutId, mode: mode),
    );
  }

  void showError(DisplayableError error) => _navigator.showError(error);
}
