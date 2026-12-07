import 'package:fitai/features/workouts/workout/list/workout_list_rest_bar.dart';
import 'package:fitai/features/workouts/workout/workout_elapsed_time.dart';
import 'package:fitai/features/workouts/workout/list/workout_exercise_groups.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_app_bar.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_progress.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_back_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
    final allLogged = progress.total > 0 && progress.done + progress.skipped == progress.total;
    return WorkoutListBackScope(
      onBack: viewModel.returnToWorkoutDetails,
      child: UiKitScaffold(
        backgroundColor: UiKitTheme.of(context).colors.bgMain,
        extendBody: true,
        bottomNavigationBar:
            !allLogged && state.phase == WorkoutPhase.rest && state.restDuration > 0 && !state.canRetryFinish
            ? WorkoutListRestBar(
                nextRound: viewModel.restNext?.nextRoundNumber,
                onAddTime: state.isBusy ? null : () => viewModel.adjustRestTime(15),
                onSkip: state.isBusy ? null : viewModel.startNextSet,
                clock: BlocSelector<WorkoutViewModel, WorkoutViewState, int>(
                  bloc: viewModel,
                  selector: (state) => state.seconds,
                  builder: (_, seconds) => Text('${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}'),
                ),
              )
            : null,
        bodyBuilder: (context, insets) => CustomScrollView(
          key: const PageStorageKey('active-workout-list'),
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: WorkoutListAppBar(
                insets: insets,
                textScale: MediaQuery.textScalerOf(context),
                title: state.workoutTitle,
                elapsed: WorkoutElapsedTime(viewModel: viewModel, padMinutes: false),
                completedSets: progress.done,
                totalSets: progress.total,
                segments: allLogged
                    ? List.filled(progress.segments.length, WorkoutSegmentState.highlighted)
                    : progress.segments,
                currentIndex: state.exerciseIndex,
                onBack: viewModel.returnToWorkoutDetails,
                onFinish: state.isBusy ? null : viewModel.finishFromMenu,
              ),
            ),
            WorkoutExerciseGroups(
              completedSegments: allLogged ? progress.segments : null,
              state: state,
              viewModel: viewModel,
              onOpenExercise: onOpenExercise,
              setsForExercise: setsForExercise,
              insets: insets,
            ),
            if (allLogged)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(left: insets.left + 16, right: insets.right + 16, top: 32, bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Text(
                        progress.skipped == 0 ? 'All sets done' : 'All sets done · ${progress.skipped} skipped',
                        textAlign: TextAlign.center,
                        style: UiKitTheme.of(context).type.caption.secondary,
                      ),
                      WorkoutActionButton(
                        label: 'Finish workout',
                        onPressed: state.isBusy ? null : viewModel.finishLoggedWorkout,
                      ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 24)),
          ],
        ),
      ),
    );
  }
}
