import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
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
      final extraInputs = workout.drafts.extras[exercise.id]?.entries ?? const <MapEntry<int, WorkoutSetDraft>>[];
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
      UiKitSetRow draftRow({
        required Key key,
        required int number,
        required WorkoutSetInputTarget input,
        required WorkoutSetDraft draft,
        required VoidCallback log,
        String target = '—',
        bool highlight = false,
        int? duration,
        num? distance,
      }) {
        final logging = state.isLogging(input);
        final busy = workout.isBusy || logging;
        final weight = draft.weightKg ?? 0;
        // The inline decimal editor keeps its focus even when the intermediate value is a whole number.
        final decimal = weight is double && distance == null && duration == null;
        return UiKitSetRow(
          key: key,
          number: number,
          target: target,
          isActive: true,
          highlightCurrent: highlight,
          firstValue: distance != null
              ? '${historyNumber(distance)} m'
              : decimal
              ? historyNumber(weight)
              : null,
          onEditFirst: !busy && decimal
              ? (
                  label: 'Вес подхода $number',
                  decimal: true,
                  onChanged: (value) => viewModel.changeSetInput(input, weight: value.toDouble()),
                )
              : null,
          weight: weight is int ? weight : 0,
          repetitions: draft.repetitions ?? 0,
          showDuration: duration != null,
          durationSeconds: duration,
          isBusy: busy,
          isLogging: logging,
          onRepetitionsChanged: (value) => viewModel.changeSetInput(input, repetitions: value),
          onWeightChanged: (value) => viewModel.changeSetInput(input, weight: value),
          onComplete: () {
            FocusScope.of(context).unfocus();
            log();
          },
        );
      }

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
                final input = workout.drafts.forSet(planned);
                final reps = planned.reps;
                final targetReps = '${reps ?? ''}';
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
                        : historyNumber(input.weightKg ?? 0),
                    secondValue: recorded != null ? recorded.repetitions?.toString() : input.repetitions?.toString(),
                  );
                }
                if (exerciseSkipped || recorded?.outcome == WorkoutSetOutcome.skipped) {
                  return UiKitSetRow.skipped(
                    key: ValueKey('${exercise.id}:${planned.id}'),
                    number: i + 1,
                    target: target.isEmpty ? '—' : target,
                    firstValue: showDuration
                        ? (seconds ?? planned.targetDurationSec)?.toString()
                        : _weightText(recorded?.weightKg ?? planned.targetWeightKg),
                    secondValue: (recorded?.repetitions ?? reps)?.toString(),
                  );
                }
                return draftRow(
                  key: ValueKey((exercise.id, planned.id, workout.recallVersions[planned.id])),
                  number: i + 1,
                  target: target.isEmpty ? '—' : target,
                  highlight: highlighted == i,
                  input: PlannedWorkoutSetInputTarget(exercise.id, planned.id),
                  draft: input,
                  duration: showDuration ? input.durationSec ?? planned.targetDurationSec : null,
                  distance: planned.targetDistanceM != null ? input.distanceM : null,
                  log: () => viewModel.logSet(i),
                );
              },
            ),
          for (var i = 0; i < extraSets.length; i++)
            UiKitSetRow.completed(
              onComplete: canRemove ? () => viewModel.removeSet(extraSets[i].id) : null,
              key: ValueKey('extra:${extraSets[i].id}'),
              number: sets.length + i + 1,
              target: '—',
              firstValue: _weightText(extraSets[i].weightKg),
              secondValue: extraSets[i].repetitions?.toString(),
            ),
          for (final (i, entry) in extraInputs.indexed)
            draftRow(
              key: ValueKey('extra-draft:${exercise.id}:${entry.key}'),
              number: sets.length + extraSets.length + i + 1,
              input: ExtraWorkoutSetInputTarget(exercise.id, entry.key),
              draft: entry.value,
              log: () => viewModel.logExtra(entry.key),
            ),
        ],
      );
    },
  );
}

String? _weightText(num? weight) => weight == null ? null : historyNumber(weight);

int? _recordedSeconds(WorkoutSetExecution set) {
  final start = set.startedAtMs;
  final end = set.finishedAtMs;
  return set.durationSec ?? (start != null && end != null && end >= start ? (end - start) ~/ 1000 : null);
}
