import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_active_exercise_card.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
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
    this.completedSegments,
  });
  final WorkoutViewState state;
  final WorkoutViewModel viewModel;
  final ValueChanged<int> onOpenExercise;
  final ExerciseSetsViewModel Function(String) setsForExercise;
  final EdgeInsets insets;
  final List<WorkoutSegmentState>? completedSegments;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final next = state.phase == WorkoutPhase.rest ? viewModel.nextAfterRest : null;
    int? nextSet(int index) => next?.exerciseIndex == index ? next?.setIndex : null;
    final groups = groupWorkoutExercises(state.exercises);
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
            top: index == 0 ? 4 : 24,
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
              if (group.number == null)
                _exercise(group.start, nextSetIndex: nextSet(group.start))
              else
                _superset(group, nextSet),
            ],
          ),
        );
      },
    );
  }

  Widget _superset(WorkoutExerciseGroup group, int? Function(int) nextSet) {
    final plannedSets = [for (final item in group.exercises) item.planned.sessionSets];
    final counts = plannedSets.map((sets) => sets.length).toSet();
    final rounds = counts.length == 1 && counts.first > 0 ? counts.first : null;
    final number = group.number!;
    final segments = completedSegments;
    return UiKitActiveSuperset(
      showHeaderDivider:
          segments != null &&
          segments.skip(group.start).take(group.exercises.length).every((s) => s == WorkoutSegmentState.highlighted),
      title: 'Superset $number${rounds == null ? '' : ' · $rounds ${rounds == 1 ? 'round' : 'rounds'}'}',
      exercises: [
        for (var i = 0; i < group.exercises.length; i++)
          _exercise(
            group.start + i,
            nextSetIndex: nextSet(group.start + i),
            groupNumber: number,
            badge: '${supersetLetter(number)}${i + 1}',
          ),
      ],
    );
  }

  UiKitActiveExerciseCard _exercise(int index, {String? badge, int? groupNumber, int? nextSetIndex}) {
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
      current:
          nextSetIndex != null ||
          index == state.exerciseIndex && state.phase == WorkoutPhase.set && !state.showsRecordedSet,
      note: note,
      onNote: state.isBusy
          ? null
          : () =>
                viewModel.editJournalExerciseNote(index, groupNumber == null ? null : 'Superset $groupNumber · $badge'),
      onTap: state.isBusy ? null : () => onOpenExercise(index),
      onActions: state.isBusy
          ? null
          : () => viewModel.showExerciseActions(
              index,
              label: groupNumber == null ? null : 'Superset $groupNumber · $badge',
            ),
      log: ExerciseSetsView(
        blurActions: false,
        upcomingSetIndex: nextSetIndex,
        viewModel: setsForExercise(item.planned.id),
        highlightCurrent:
            index == state.exerciseIndex &&
            state.workout?.executions.any((entry) => entry.sets.isNotEmpty || entry.outcome == 'skipped') == false,
        showRest: true,
        restEnabled: seconds > 0,
        restLabel: seconds == 0 ? 'Rest off' : 'Rest ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
        onRest: () => viewModel.chooseRestDuration(index),
      ),
    );
  }
}
