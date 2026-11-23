import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';

class HomeNavigator {
  const HomeNavigator(this._navigator);

  final AppNavigator _navigator;

  void showError(DisplayableError error) {
    _navigator.showError(error);
  }

  void openCompletedWorkout(String id) => _navigator.push(
    WorkoutJournalDetailsRoute.path,
    extra: WorkoutJournalDetailsInitialParams(workoutId: id),
  );

  Future<WorkoutSummary?> chooseWorkout(List<WorkoutSummary> workouts) => _navigator.showSheet(
    (context) => showUiKitActionSheet<WorkoutSummary>(
      context: context,
      header: const Text('All workouts'),
      actions: [
        for (final workout in workouts)
          UiKitSheetAction(value: workout, label: workout.title, iconAsset: Assets.uikit.navigation.workout.path),
      ],
    ),
  );

  void openWorkout(String id) {
    _navigator.push(
      WorkoutOverviewRoute.path,
      extra: WorkoutOverviewInitialParams(workoutId: id),
    );
  }
}
