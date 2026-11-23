import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_active_exercise_card.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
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
    required this.insets,
  });

  final WorkoutViewState state;
  final WorkoutViewModel viewModel;
  final ValueChanged<int> onOpenExercise;
  final ExerciseSetsViewModel Function(String) setsForExercise;
  final EdgeInsets insets;

  @override
  Widget build(BuildContext context) {
    final groups = <({int start, int end, int? number})>[];
    var index = 0;
    var supersetNumber = 0;
    while (index < state.exercises.length) {
      final start = index;
      final supersetId = state.exercises[index].planned.supersetId;
      index++;
      if (supersetId != null && supersetId.isNotEmpty) {
        while (index < state.exercises.length && state.exercises[index].planned.supersetId == supersetId) {
          index++;
        }
        groups.add((start: start, end: index, number: ++supersetNumber));
      } else {
        groups.add((start: start, end: index, number: null));
      }
    }

    return ListView.builder(
      padding: EdgeInsets.only(
        left: insets.left + 16,
        top: insets.top + 12,
        right: insets.right + 16,
        bottom: insets.bottom + 24,
      ),
      itemCount: groups.length + 1,
      itemBuilder: (context, itemIndex) {
        if (itemIndex == 0) return _WorkoutListHeader(state: state);
        final group = groups[itemIndex - 1];
        final selected = state.exerciseIndex >= group.start && state.exerciseIndex < group.end;
        if (group.number == null) {
          return Padding(
            key: ValueKey(state.exercises[group.start].planned.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: _exercise(group.start),
          );
        }
        final counts = {for (var i = group.start; i < group.end; i++) state.exercises[i].planned.workingSets.length};
        final rounds = counts.length == 1 && counts.first > 0 ? counts.first : null;
        final outcomes = <String, WorkoutSetOutcome>{};
        for (final execution in state.workout?.executions ?? []) {
          for (final set in execution.sets) {
            if (set.plannedSetId != null) outcomes[set.plannedSetId!] = set.outcome;
          }
        }
        var completedRounds = 0;
        var skippedRounds = 0;
        if (rounds != null) {
          for (var round = 0; round < rounds; round++) {
            final results = [
              for (var i = group.start; i < group.end; i++) outcomes[state.exercises[i].planned.workingSets[round].id],
            ];
            if (results.every((outcome) => outcome == WorkoutSetOutcome.performed)) completedRounds++;
            if (results.any((outcome) => outcome == WorkoutSetOutcome.skipped)) skippedRounds++;
          }
        }
        final theme = UiKitTheme.of(context);
        return Padding(
          key: ValueKey(state.exercises[group.start].planned.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: UiKitGlassPanel(
            radius: 24,
            tint: const Color(0x66000000),
            borderColor: selected ? theme.accent.withValues(alpha: .7) : const Color(0x73FFFFFF),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (group.number != null) ...[
                  Row(
                    children: [
                      Icon(Icons.repeat, color: theme.accent, size: 14),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          rounds == null
                              ? 'SUPERSET ${group.number}'
                              : 'SUPERSET ${group.number} · $rounds ${rounds == 1 ? 'ROUND' : 'ROUNDS'}',
                          style: theme.text.s10.w600.accent.copyWith(letterSpacing: .8),
                        ),
                      ),
                      if (rounds != null) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0x0FFFFFFF),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            '$completedRounds / $rounds rounds${skippedRounds > 0 ? ' · $skippedRounds skipped' : ''}',
                            style: theme.text.s10.w400.secondary.copyWith(height: 1.2),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                for (var i = group.start; i < group.end; i++) ...[
                  if (i > group.start) ...[
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Color(0x14FFFFFF)),
                    const SizedBox(height: 16),
                  ],
                  _exercise(i, insideGroup: true),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _exercise(int index, {bool insideGroup = false}) {
    final item = state.exercises[index];
    final selected = index == state.exerciseIndex;
    final seconds = item.planned.restSeconds;
    final imageUrl = item.exercise.imageUrl;

    return UiKitActiveExerciseCard(
      title: item.exercise.name,
      image: imageUrl == null || imageUrl.isEmpty ? null : CachedNetworkImageProvider(imageUrl),
      selected: selected,
      insideGroup: insideGroup,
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
  const _WorkoutListHeader({required this.state});
  final WorkoutViewState state;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final planned = [for (final item in state.exercises) ...item.planned.workingSets];
    final plannedIds = {for (final set in planned) set.id};
    final outcomes = <String, WorkoutSetOutcome>{};
    final extraDone = <String>{};
    for (final execution in state.workout?.executions ?? []) {
      for (final set in execution.sets) {
        if (plannedIds.contains(set.plannedSetId)) {
          outcomes[set.plannedSetId!] = set.outcome;
        } else if (set.plannedSetId == null && set.outcome == WorkoutSetOutcome.performed) {
          extraDone.add(set.id);
        }
      }
    }
    final done = {
      for (final entry in outcomes.entries)
        if (entry.value == WorkoutSetOutcome.performed) entry.key,
    };
    final draftCount = state.extraSetInputs.values.fold<int>(0, (sum, sets) => sum + sets.length);
    final totalSets = planned.length + extraDone.length + draftCount;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder<int>(
            stream: Stream.periodic(const Duration(seconds: 1), (tick) => tick),
            builder: (context, _) {
              final start = state.workout?.startedAt;
              final elapsed = start == null ? Duration.zero : DateTime.now().difference(start);
              final seconds = elapsed.isNegative ? 0 : elapsed.inSeconds;
              final time = '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
              return UiKitWorkoutProgress(
                title: state.workoutTitle,
                elapsed: time,
                completedSets: done.length + extraDone.length,
                totalSets: totalSets,
              );
            },
          ),
          const SizedBox(height: 16),
          if (state.exercises.isNotEmpty)
            Row(
              children: [
                for (var i = 0; i < state.exercises.length; i++) ...[
                  if (i > 0) const SizedBox(width: 3),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color:
                            state.exercises[i].planned.workingSets.isNotEmpty &&
                                state.exercises[i].planned.workingSets.every((set) => done.contains(set.id))
                            ? theme.accent
                            : const Color(0x29FFFFFF),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
