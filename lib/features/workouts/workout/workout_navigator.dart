import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/features/workouts/workout/list/workout_leave_sheet.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_sheet.dart';
import 'package:fitai/uikit/components/exercise/exercise_note_sheet.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/workout/video/workout_settings_sheet.dart';
import 'package:fitai/features/workouts/workout_overview/workout_exercise_picker.dart';
import 'package:fitai/features/workouts/workout/workout_finish_sheet.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';

class WorkoutNavigator {
  const WorkoutNavigator(this._navigator);

  final AppNavigator _navigator;

  Future<WorkoutSettingsAction?> showSettings(int restSeconds, bool soundEnabled, void Function(bool) onSoundChanged) =>
      _navigator.showSheet(
        (context) => showWorkoutSettingsSheet(
          context,
          restSeconds: restSeconds,
          soundEnabled: soundEnabled,
          onSoundChanged: onSoundChanged,
        ),
      );

  Future<JournalExerciseAction?> showJournalActions(
    WorkoutExercise exercise,
    String? label, {
    required bool hasNote,
    JournalHistory? history,
    Future<JournalHistory>? pendingHistory,
  }) => _navigator.showSheet(
    (context) => showJournalExerciseSheet(
      context,
      exercise,
      label,
      hasNote: hasNote,
      history: history,
      pendingHistory: pendingHistory,
    ),
  );

  Future<String?> editExerciseNote(String initial, WorkoutExercise item, String? label) {
    final url = item.exercise.imageUrl;
    return _navigator.showSheet(
      (context) => editJournalNote(
        context,
        initial: initial,
        label: label ?? item.exercise.name,
        image: url == null || url.isEmpty ? null : CachedNetworkImageProvider(url),
      ),
    );
  }

  Future<String?> pickExercise(LoadExercisePage load) =>
      _navigator.showSheet((context) => showWorkoutExercisePicker(context, load));

  Future<Duration?> chooseRestDuration(RestDurationInitialParams params) =>
      _navigator.push<Duration>(RestDurationRoute.path, extra: params);

  Future<void> openExerciseProgress(WorkoutExercise exercise) => _navigator.push<void>(
    ExerciseProgressRoute.path,
    extra: ExerciseProgressInitialParams(exerciseId: exercise.exercise.id, exerciseName: exercise.exercise.name),
  );

  Future<Workout?> replaceExercise(WorkoutReplaceExerciseInitialParams params) =>
      _navigator.push<Workout>(WorkoutReplaceExerciseRoute.path, extra: params);

  Future<Workout?> reorderExercises(String workoutId, List<WorkoutExercise> exercises, {String workoutTitle = ''}) =>
      _navigator.push<Workout>(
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

  Future<WorkoutPromptChoice?> confirmLeave(String elapsed, Stream<String> ticks) =>
      _navigator.showSheet((context) => showWorkoutLeaveSheet(context, elapsed, ticks));

  Future<WorkoutPromptChoice?> confirmFinish(int unloggedSets) =>
      _navigator.showSheet((context) => showWorkoutFinishSheet(context, unloggedSets));

  void openCompletion(WorkoutCompletionInitialParams params) {
    _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
    _navigator.push<void>(WorkoutCompletionRoute.path, extra: params);
  }

  void openCompletedWorkout(Workout workout, {JournalDetailsMode mode = JournalDetailsMode.history}) {
    _navigator.go(HomeRoute.path, extra: const HomeInitialParams());
    _navigator.push(
      WorkoutJournalDetailsRoute.path,
      extra: WorkoutJournalDetailsInitialParams.fromWorkout(workout, mode: mode),
    );
  }

  void openHome() => _navigator.go(HomeRoute.path, extra: const HomeInitialParams());

  void showError(DisplayableError error) => _navigator.showError(error);
}
