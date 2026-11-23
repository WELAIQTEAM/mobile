import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_active_exercise_card.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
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
    final groups = groupWorkoutExercises(state.exercises);
    final theme = UiKitTheme.of(context);
    final outcomes = {
      for (final execution in state.workout?.executions ?? const <WorkoutExerciseExecution>[])
        for (final set in execution.sets)
          if (set.plannedSetId != null) set.plannedSetId!: set.outcome,
    };
    return UiKitScaffold(
      appBar: UiKitAppBar(
        backgroundColor: theme.workoutHeaderSurface,
        toolbarHeight: 64,
        leadingWidth: 72,
        onBack: viewModel.returnToWorkoutDetails,
        backButton: SizedBox.square(
          dimension: 40,
          child: UiKitGradientSurface(
            child: IconButton(
              tooltip: 'Back',
              onPressed: viewModel.returnToWorkoutDetails,
              icon: Assets.uikit.iconActiveBack.svg(
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(theme.textPrimary, BlendMode.srcIn),
              ),
            ),
          ),
        ),
        actions: [
          ClipRect(
            child: Padding(
              padding: const EdgeInsets.only(left: 18),
              child: SizedBox(
                width: 90,
                height: 40,
                child: UiKitButton(
                  label: 'Finish',
                  onPressed: state.isBusy ? null : viewModel.finishFromMenu,
                  height: 40,
                  borderRadius: 100,
                  glow: true,
                ),
              ),
            ),
          ),
        ],
      ),
      bodyBuilder: (_, insets) => ListView.builder(
        padding: EdgeInsets.only(bottom: insets.bottom + 24),
        itemCount: groups.length + 1,
        itemBuilder: (context, itemIndex) {
          if (itemIndex == 0)
            return ColoredBox(
              color: theme.workoutHeaderSurface,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16 + insets.left,
                  right: 16 + insets.right,
                  top: insets.top + 12,
                  bottom: 24,
                ),
                child: _WorkoutListHeader(state: state, outcomes: outcomes),
              ),
            );
          final group = groups[itemIndex - 1];
          final firstInSection = itemIndex == 1 || groups[itemIndex - 2].section != group.section;
          return Padding(
            key: ValueKey(state.exercises[group.start].planned.id),
            padding: EdgeInsets.only(
              left: insets.left + 16,
              right: insets.right + 16,
              top: itemIndex == 1
                  ? 4
                  : firstInSection
                  ? 20
                  : 8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (firstInSection) ...[
                  Text(
                    group.section == 'Main' ? 'MAIN WORKOUT' : group.section.toUpperCase(),
                    style: theme.text.workoutSection,
                  ),
                  const SizedBox(height: 8),
                ],
                if (group.number == null) _exercise(group.start) else _superset(group, outcomes),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _superset(WorkoutExerciseGroup group, Map<String, WorkoutSetOutcome> outcomes) {
    final plannedSets = [for (final item in group.exercises) item.planned.sessionSets];
    final counts = plannedSets.map((sets) => sets.length).toSet();
    final rounds = counts.length == 1 && counts.first > 0 ? counts.first : null;
    final number = group.number!;
    var completedRounds = 0;
    var skippedRounds = 0;
    if (rounds != null) {
      for (var round = 0; round < rounds; round++) {
        final results = [
          for (final sets in plannedSets) outcomes[sets[round].id],
        ];
        if (results.every((outcome) => outcome == WorkoutSetOutcome.performed)) completedRounds++;
        if (results.any((outcome) => outcome == WorkoutSetOutcome.skipped)) skippedRounds++;
      }
    }
    final showCount = completedRounds > 0 || skippedRounds > 0;
    return UiKitActiveSuperset(
      title: 'Superset $number${rounds == null ? '' : ' · $rounds ${rounds == 1 ? 'round' : 'rounds'}'}',
      roundsLabel: showCount ? '$completedRounds / $rounds rounds' : null,
      skippedLabel: skippedRounds > 0 ? '$skippedRounds skipped' : null,
      exercises: [
        for (var i = 0; i < group.exercises.length; i++)
          _exercise(group.start + i, badge: '${supersetLetter(number)}${i + 1}'),
      ],
    );
  }

  UiKitActiveExerciseCard _exercise(int index, {String? badge}) {
    final item = state.exercises[index];
    final seconds = item.planned.restSeconds;
    final imageUrl = item.exercise.imageUrl;

    return UiKitActiveExerciseCard(
      title: item.exercise.name,
      image: imageUrl == null || imageUrl.isEmpty ? null : CachedNetworkImageProvider(imageUrl),
      badge: badge,
      insideGroup: badge != null,
      noteLabel: item.planned.notes?.trim().isNotEmpty == true ? item.planned.notes! : 'Add a note',
      onTap: state.isBusy ? null : () => onOpenExercise(index),
      onActions: state.isBusy ? null : () => viewModel.showExerciseActions(index),
      log: ExerciseSetsView(
        viewModel: setsForExercise(item.planned.id),
        listStyle: true,
        showRest: true,
        restEnabled: seconds > 0,
        restLabel: seconds == 0 ? 'Rest off' : 'Rest ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
        onRest: () => viewModel.chooseRestDuration(index),
      ),
    );
  }
}

class _WorkoutListHeader extends StatelessWidget {
  const _WorkoutListHeader({required this.state, required this.outcomes});
  final Map<String, WorkoutSetOutcome> outcomes;
  final WorkoutViewState state;

  @override
  Widget build(BuildContext context) {
    final planned = [for (final item in state.exercises) ...item.planned.sessionSets];
    final extraDone = {
      for (final execution in state.workout?.executions ?? const <WorkoutExerciseExecution>[])
        for (final set in execution.sets)
          if (set.plannedSetId == null && set.outcome == WorkoutSetOutcome.performed) set.id,
    };
    final drafts = state.extraSetInputs.values.fold<int>(0, (sum, sets) => sum + sets.length);
    final start = state.workout?.startedAt;
    final end = state.workout?.finishedAt ?? DateTime.now();
    final seconds = start == null || end.isBefore(start) ? 0 : end.difference(start).inSeconds;
    WorkoutSegmentState segment(int index) {
      final sets = state.exercises[index].planned.sessionSets;
      if ((sets.isNotEmpty && sets.every((set) => outcomes[set.id] == WorkoutSetOutcome.performed)) ||
          (index == state.exerciseIndex &&
              state.phase == WorkoutPhase.set &&
              state.workout?.status == 'in_progress' &&
              state.setNumber > 0 &&
              state.setNumber <= sets.length &&
              !outcomes.containsKey(sets[state.setNumber - 1].id))) {
        return WorkoutSegmentState.highlighted;
      }
      return sets.any((set) => outcomes.containsKey(set.id))
          ? WorkoutSegmentState.partial
          : WorkoutSegmentState.waiting;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiKitWorkoutProgress(
          title: state.workoutTitle,
          elapsed: '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
          completedSets:
              planned.where((set) => outcomes[set.id] == WorkoutSetOutcome.performed).length + extraDone.length,
          totalSets: planned.length + extraDone.length + drafts,
        ),
        if (state.exercises.isNotEmpty) ...[
          const SizedBox(height: 24),
          UiKitWorkoutScale(segments: [for (var i = 0; i < state.exercises.length; i++) segment(i)]),
        ],
      ],
    );
  }
}
