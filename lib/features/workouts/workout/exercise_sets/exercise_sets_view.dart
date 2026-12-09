import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExerciseSetsView extends StatelessWidget {
  const ExerciseSetsView({
    super.key,
    required this.viewModel,
    this.highlightCurrent = false,
    this.upcomingSetIndex,
    this.showRest = false,
    this.blurActions = true,
    this.restLabel = 'Отдых',
    this.onRest,
    this.restEnabled = true,
  });

  final bool highlightCurrent;
  final int? upcomingSetIndex;

  final bool restEnabled;
  final ExerciseSetsViewModel viewModel;
  final bool showRest;
  final bool blurActions;
  final String restLabel;
  final VoidCallback? onRest;

  @override
  Widget build(BuildContext context) => BlocBuilder<ExerciseSetsViewModel, ExerciseSetsViewState>(
    bloc: viewModel,
    builder: (context, state) {
      final workout = state.workout;
      final exerciseIndex = state.exerciseIndex;
      if (exerciseIndex < 0) return const SizedBox.shrink();
      final exercise = workout.exercises[exerciseIndex].planned;
      final sets = exercise.sessionSets;
      final selected = exerciseIndex == workout.exerciseIndex;
      final exerciseSkipped =
          workout.workout?.executions.where((entry) => entry.plannedExerciseId == exercise.id).lastOrNull?.outcome ==
          'skipped';
      final canRemove = workout.workout?.status == 'in_progress' && !workout.isBusy;
      final extraSets = <WorkoutSetExecution>[
        ...state.postedExtras,
        for (final execution in workout.workout?.executions ?? [])
          if (execution.plannedExerciseId == exercise.id)
            for (final set in execution.sets)
              if (set.plannedSetId == null && set.outcome == WorkoutSetOutcome.performed) set,
      ];
      final extraInputs = workout.extraSetInputs[exercise.id] ?? const [];
      final timed = sets.any((set) => set.targetDurationSec != null && set.targetWeightKg == null);
      final mixed =
          timed &&
          (sets.any((set) => set.targetDurationSec == null || set.targetWeightKg != null) ||
              extraSets.isNotEmpty ||
              extraInputs.isNotEmpty);
      final currentRow =
          upcomingSetIndex ??
          (highlightCurrent && selected && workout.phase == WorkoutPhase.set && !workout.showsRecordedSet
              ? workout.setNumber - 1
              : null);
      final highlighted = currentRow != null && sets.elementAtOrNull(currentRow) != null && !exerciseSkipped
          ? currentRow
          : null;
      return UiKitSetLog(
        key: ValueKey(exercise.id),
        currentRow: highlighted,
        blurActions: blurActions,
        showRest: showRest,
        restEnabled: restEnabled,
        firstColumnLabel: timed ? (mixed ? 'KG / SEC' : 'SEC') : 'KG',
        restLabel: restLabel,
        onRest: onRest,
        onAddSet: viewModel.addSet,
        rows: [
          for (var i = 0; i < sets.length; i++)
            Builder(
              builder: (context) {
                final planned = sets[i];
                WorkoutSetExecution? recorded;
                for (final execution in (workout.workout?.executions ?? []).reversed) {
                  if (execution.plannedExerciseId != exercise.id) continue;
                  for (final set in execution.sets.reversed) {
                    if (set.plannedSetId == planned.id) {
                      recorded = set;
                      break;
                    }
                  }
                  if (recorded != null) break;
                }
                recorded ??= state.postedExecution(exercise.id, planned.id);
                final executionId = recorded?.id;
                final done =
                    recorded?.outcome == WorkoutSetOutcome.performed ||
                    (!exerciseSkipped &&
                        recorded == null &&
                        selected &&
                        workout.showsRecordedSet &&
                        i == workout.setNumber - 1);
                final current = selected && i == workout.setNumber - 1 && workout.phase == WorkoutPhase.set;
                final input = workout.setInputs[planned.id];
                final minReps = planned.minReps;
                final maxReps = planned.maxReps;
                final targetReps = minReps != null && maxReps != null && minReps != maxReps
                    ? '$minReps–$maxReps'
                    : '${minReps ?? maxReps ?? ''}';
                final showDuration = planned.targetDurationSec != null && planned.targetWeightKg == null;
                final targetLoad = showDuration
                    ? (planned.targetDurationSec! >= 60 && planned.targetDurationSec! % 60 == 0
                          ? '${planned.targetDurationSec! ~/ 60} min'
                          : '${planned.targetDurationSec} sec')
                    : planned.targetWeightKg == null
                    ? null
                    : '${planned.targetWeightKg} kg';
                final target = [
                  ?targetLoad,
                  if (targetReps.isNotEmpty) targetLoad == null ? '$targetReps reps' : targetReps,
                ].join(' × ');
                final seconds = recorded == null ? null : _recordedSeconds(recorded);
                if (done) {
                  return UiKitSetRow.completed(
                    onComplete: canRemove && executionId != null
                        ? () => viewModel.removeSet(executionId, plannedSetId: planned.id)
                        : null,
                    key: ValueKey('${exercise.id}:${planned.id}'),
                    number: i + 1,
                    target: target.isEmpty ? '—' : target,
                    firstValue: showDuration
                        ? seconds?.toString()
                        : recorded != null
                        ? recorded.weightKg == null
                              ? (recorded.distanceM == null ? null : '${historyNumber(recorded.distanceM!)} m')
                              : historyNumber(recorded.weightKg!)
                        : '${input?.weight ?? workout.weightKg}',
                    secondValue: recorded != null
                        ? recorded.repetitions?.toString()
                        : '${input?.repetitions ?? workout.repetitions}',
                  );
                }
                if (exerciseSkipped || recorded?.outcome == WorkoutSetOutcome.skipped) {
                  return UiKitSetRow.skipped(
                    key: ValueKey('${exercise.id}:${planned.id}'),
                    number: i + 1,
                    target: target.isEmpty ? '—' : target,
                    firstValue: showDuration
                        ? (seconds ?? planned.targetDurationSec)?.toString()
                        : (recorded?.weightKg ?? planned.targetWeightKg)?.round().toString(),
                    secondValue: (recorded?.repetitions ?? minReps)?.toString(),
                  );
                }
                final recalled = workout.recalledMetrics[planned.id];
                final firstValue = recalled?.distanceM != null && planned.targetDistanceM != null
                    ? '${historyNumber(recalled!.distanceM!)} m'
                    : recalled?.weightKg != null && recalled!.weightKg != recalled.weightKg!.round()
                    ? historyNumber(recalled.weightKg!)
                    : null;
                final targetInput = PlannedWorkoutSetInputTarget(exercise.id, planned.id);
                final logging = state.isLogging(targetInput);
                return UiKitSetRow(
                  onEditFirst: !logging && firstValue != null && recalled?.weightKg != null
                      ? (
                          label: 'Weight',
                          decimal: false,
                          onChanged: (value) => viewModel.changeSetInput(
                            targetInput,
                            weight: value.round(),
                          ),
                        )
                      : null,
                  key: ValueKey((exercise.id, planned.id, workout.recalledMetrics[planned.id]?.revision)),
                  highlightCurrent: highlighted == i,
                  firstValue: firstValue,
                  number: i + 1,
                  repetitions:
                      input?.repetitions ?? (current ? workout.repetitions : recorded?.repetitions ?? minReps ?? 0),
                  weight:
                      input?.weight ??
                      (current
                          ? workout.weightKg
                          : recorded?.weightKg?.round() ?? planned.targetWeightKg?.round() ?? 0),
                  target: target.isEmpty ? '—' : target,
                  isActive: true,
                  showDuration: showDuration,
                  durationSeconds: recalled?.durationSec ?? planned.targetDurationSec,
                  wasSkipped: recorded?.outcome == WorkoutSetOutcome.skipped,
                  isBusy: workout.isBusy || logging,
                  isLogging: logging,
                  onRepetitionsChanged: (value) => viewModel.changeSetInput(
                    targetInput,
                    repetitions: value,
                  ),
                  onWeightChanged: (value) => viewModel.changeSetInput(targetInput, weight: value),
                  onComplete: () {
                    FocusScope.of(context).unfocus();
                    viewModel.logSet(i);
                  },
                );
              },
            ),
          for (var i = 0; i < extraSets.length; i++)
            UiKitSetRow.completed(
              onComplete: canRemove ? () => viewModel.removeSet(extraSets[i].id) : null,
              key: ValueKey('extra:${extraSets[i].id}'),
              number: sets.length + i + 1,
              target: '—',
              firstValue: extraSets[i].weightKg?.round().toString(),
              secondValue: extraSets[i].repetitions?.toString(),
            ),
          for (var i = 0; i < extraInputs.length; i++)
            UiKitSetRow(
              key: ValueKey('extra-draft:${exercise.id}:${extraInputs[i].id}'),
              number: sets.length + extraSets.length + i + 1,
              repetitions: extraInputs[i].repetitions,
              weight: extraInputs[i].weight,
              target: '—',
              isActive: true,
              isBusy: workout.isBusy || state.isLogging(ExtraWorkoutSetInputTarget(exercise.id, extraInputs[i].id)),
              isLogging: state.isLogging(ExtraWorkoutSetInputTarget(exercise.id, extraInputs[i].id)),
              onRepetitionsChanged: (value) => viewModel.changeSetInput(
                ExtraWorkoutSetInputTarget(exercise.id, extraInputs[i].id),
                repetitions: value,
              ),
              onWeightChanged: (value) =>
                  viewModel.changeSetInput(ExtraWorkoutSetInputTarget(exercise.id, extraInputs[i].id), weight: value),
              onComplete: () {
                FocusScope.of(context).unfocus();
                viewModel.logExtra(extraInputs[i].id);
              },
            ),
        ],
      );
    },
  );
}

int? _recordedSeconds(WorkoutSetExecution set) {
  final start = set.startedAtMs;
  final end = set.finishedAtMs;
  return set.durationSec ?? (start != null && end != null && end >= start ? (end - start) ~/ 1000 : null);
}
