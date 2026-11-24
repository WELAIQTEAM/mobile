import 'package:fitai/features/workouts/workout_overview/workout_exercise_picker.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:flutter/material.dart';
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

class WorkoutOverviewNavigator {
  const WorkoutOverviewNavigator(this._navigator);

  final AppNavigator _navigator;

  Future<WorkoutExerciseAction?> showExerciseActions(WorkoutExercise exercise, {int? supersetNumber}) =>
      _navigator.showSheet(
        (context) => showWorkoutExerciseActions(
          context: context,
          exercise: exercise,
          supersetNumber: supersetNumber,
        ),
      );

  Future<String?> pickExercise(LoadExercisePage load) => _navigator.showSheet(
    (context) => showUiKitModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      waitForDismissal: true,
      builder: (context) => WorkoutExercisePicker(load: load, onSelected: (id) => Navigator.of(context).pop(id)),
    ),
  );

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void openCompletedWorkout(String id) => _navigator.replace(
    WorkoutJournalDetailsRoute.path,
    extra: WorkoutJournalDetailsInitialParams(workoutId: id),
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
    extra: WorkoutReorderInitialParams(workoutId: workout.id, workoutTitle: workout.title, exercises: exercises),
  );

  Future<Workout?> replaceExercise(WorkoutReplaceExerciseInitialParams params) =>
      _navigator.push<Workout>(WorkoutReplaceExerciseRoute.path, extra: params);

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
