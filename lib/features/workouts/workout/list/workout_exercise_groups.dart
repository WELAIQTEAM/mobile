import 'package:fitai/features/workouts/workout/list/workout_list_progress.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_active_exercise_card.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutExerciseGroups extends StatelessWidget {
  const WorkoutExerciseGroups({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onOpenExercise,
    required this.setsForExercise,
    required this.insets,
    this.journal = false,
  });
  final WorkoutViewState state;
  final WorkoutViewModel viewModel;
  final ValueChanged<int> onOpenExercise;
  final ExerciseSetsViewModel Function(String) setsForExercise;
  final EdgeInsets insets;
  final bool journal;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final groups = groupWorkoutExercises(state.exercises);
    final outcomes = state.listSetOutcomes;
    return SliverList.builder(
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        final firstInSection = index == 0 || groups[index - 1].section != group.section;
        return Padding(
          key: ValueKey(state.exercises[group.start].planned.id),
          padding: EdgeInsets.only(
            left: insets.left + 16,
            right: insets.right + 16,
            top: index == 0
                ? (journal ? 0 : 4)
                : journal
                ? (firstInSection ? 20 : 8)
                : 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (firstInSection) ...[
                Text(
                  group.section == 'Main' ? 'MAIN WORKOUT' : group.section.toUpperCase(),
                  style: theme.type.overline.secondary,
                ),
                const SizedBox(height: 8),
              ],
              if (journal &&
                  state.exerciseIndex >= group.start &&
                  state.exerciseIndex < group.start + group.exercises.length) ...[
                Row(
                  spacing: 6,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(color: theme.colors.bgAccent, shape: BoxShape.circle),
                      child: const SizedBox.square(dimension: 6),
                    ),
                    Text('Now · on video', style: theme.type.caption.accent),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (group.number == null) _exercise(group.start) else _superset(group, outcomes),
            ],
          ),
        );
      },
    );
  }

  Widget _superset(WorkoutExerciseGroup group, Map<String, WorkoutSetOutcome> outcomes) {
    final plannedSets = [for (final item in group.exercises) item.planned.sessionSets];
    final counts = plannedSets.map((sets) => sets.length).toSet();
    final rounds = counts.length == 1 && counts.first > 0 ? counts.first : null;
    final number = group.number!;
    var completedRounds = 0;
    var skippedRounds = 0;
    if (journal && rounds != null) {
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
          _exercise(group.start + i, groupNumber: number, badge: '${supersetLetter(number)}${i + 1}'),
      ],
    );
  }

  UiKitActiveExerciseCard _exercise(int index, {String? badge, int? groupNumber}) {
    final item = state.exercises[index];
    final seconds = item.planned.restSeconds;
    final imageUrl = item.exercise.imageUrl;

    final note =
        state.workout?.executions.where((e) => e.plannedExerciseId == item.planned.id).firstOrNull?.notes ??
        item.planned.notes;
    return UiKitActiveExerciseCard(
      title: item.exercise.name,
      image: imageUrl == null || imageUrl.isEmpty ? null : CachedNetworkImageProvider(imageUrl),
      badge: badge,
      insideGroup: badge != null,
      current: index == state.exerciseIndex && state.phase == WorkoutPhase.set,
      note: note,
      onNote: state.isBusy
          ? null
          : () =>
                viewModel.editJournalExerciseNote(index, groupNumber == null ? null : 'Superset $groupNumber · $badge'),
      onTap: state.isBusy ? null : () => onOpenExercise(index),
      onActions: state.isBusy
          ? null
          : () => journal
                ? viewModel.showJournalExerciseActions(
                    index,
                    groupNumber == null ? null : 'Superset $groupNumber · $badge',
                  )
                : viewModel.showExerciseActions(index),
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
