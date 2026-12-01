import 'package:fitai/features/workouts/workout/workout_elapsed_time.dart';
import 'package:fitai/features/workouts/workout/list/workout_exercise_groups.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_app_bar.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_progress.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutListView extends StatelessWidget {
  const WorkoutListView({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onOpenExercise,
    required this.setsForExercise,
  });

  final WorkoutViewState state;
  final WorkoutViewModel viewModel;
  final ValueChanged<int> onOpenExercise;
  final ExerciseSetsViewModel Function(String) setsForExercise;

  @override
  Widget build(BuildContext context) {
    final outcomes = state.listSetOutcomes;
    final progress = state.progressForList(outcomes);
    return UiKitScaffold(
      backgroundColor: UiKitTheme.of(context).colors.bgMain,
      bodyBuilder: (context, insets) => CustomScrollView(
        key: const PageStorageKey('active-workout-list'),
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: WorkoutListAppBar(
              insets: insets,
              textScale: MediaQuery.textScalerOf(context),
              title: state.workoutTitle,
              elapsed: WorkoutElapsedTime(viewModel: viewModel),
              completedSets: progress.done,
              totalSets: progress.total,
              segments: progress.segments,
              currentIndex: state.exerciseIndex,
              onBack: viewModel.returnToWorkoutDetails,
              onFinish: state.isBusy ? null : viewModel.finishFromMenu,
            ),
          ),
          WorkoutExerciseGroups(
            state: state,
            viewModel: viewModel,
            onOpenExercise: onOpenExercise,
            setsForExercise: setsForExercise,
            insets: insets,
          ),
          SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 24)),
        ],
      ),
    );
  }
}
