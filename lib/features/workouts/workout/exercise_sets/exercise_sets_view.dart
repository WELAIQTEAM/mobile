import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExerciseSetsView extends StatelessWidget {
  const ExerciseSetsView({
    super.key,
    required this.viewModel,
    this.showRest = false,
    this.restLabel = 'Отдых',
    this.onRest,
    this.listStyle = false,
  });

  final bool listStyle;
  final ExerciseSetsViewModel viewModel;
  final bool showRest;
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
      final sets = exercise.workingSets;
      final selected = exerciseIndex == workout.exerciseIndex;
      final extraSets = [
        for (final execution in workout.workout?.executions ?? [])
          if (execution.plannedExerciseId == exercise.id)
            for (final set in execution.sets)
              if (set.plannedSetId == null && set.outcome == WorkoutSetOutcome.performed) set,
      ];
      final extraInputs = workout.extraSetInputs[exercise.id] ?? const [];
      return UiKitSetLog(
        listStyle: listStyle,
        showRest: showRest,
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
                final done =
                    recorded?.outcome == WorkoutSetOutcome.performed ||
                    (selected && workout.showsRecordedSet && i == workout.setNumber - 1);
                final current = selected && i == workout.setNumber - 1 && workout.phase == WorkoutPhase.set;
                final input = workout.setInputs[planned.id];
                final minReps = planned.minReps;
                final maxReps = planned.maxReps;
                final targetReps = minReps != null && maxReps != null && minReps != maxReps
                    ? '$minReps–$maxReps'
                    : '${minReps ?? maxReps ?? ''}';
                final target = [
                  if (planned.targetWeightKg != null) '${planned.targetWeightKg} кг',
                  if (targetReps.isNotEmpty) targetReps,
                ].join(' × ');
                if (done) {
                  return UiKitSetRow.completed(
                    listStyle: listStyle,
                    key: ValueKey('${exercise.id}:${planned.id}'),
                    number: i + 1,
                    target: target.isEmpty ? '—' : target,
                    firstValue: recorded != null
                        ? recorded.weightKg?.round().toString()
                        : '${input?.weight ?? workout.weightKg}',
                    secondValue: recorded != null
                        ? recorded.repetitions?.toString()
                        : '${input?.repetitions ?? workout.repetitions}',
                  );
                }
                return _withLoggingIndicator(
                  context,
                  state.isLogging(PlannedWorkoutSetInputTarget(exercise.id, planned.id)),
                  UiKitSetRow(
                    key: ValueKey('${exercise.id}:${planned.id}'),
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
                    listStyle: listStyle,
                    isCurrent: current,
                    wasSkipped: recorded?.outcome == WorkoutSetOutcome.skipped,
                    isBusy: workout.isBusy,
                    onRepetitionsChanged: (value) => viewModel.changeSetInput(
                      PlannedWorkoutSetInputTarget(exercise.id, planned.id),
                      repetitions: value,
                    ),
                    onWeightChanged: (value) =>
                        viewModel.changeSetInput(PlannedWorkoutSetInputTarget(exercise.id, planned.id), weight: value),
                    onComplete: () {
                      FocusScope.of(context).unfocus();
                      viewModel.logSet(i);
                    },
                  ),
                );
              },
            ),
          for (var i = 0; i < extraSets.length; i++)
            UiKitSetRow.completed(
              listStyle: listStyle,
              key: ValueKey('extra:${extraSets[i].id}'),
              number: sets.length + i + 1,
              target: '—',
              firstValue: extraSets[i].weightKg?.round().toString(),
              secondValue: extraSets[i].repetitions?.toString(),
            ),
          for (var i = 0; i < extraInputs.length; i++)
            _withLoggingIndicator(
              context,
              state.isLogging(ExtraWorkoutSetInputTarget(exercise.id, extraInputs[i].id)),
              UiKitSetRow(
                key: ValueKey('extra-draft:${exercise.id}:${extraInputs[i].id}'),
                number: sets.length + extraSets.length + i + 1,
                repetitions: extraInputs[i].repetitions,
                weight: extraInputs[i].weight,
                target: '—',
                isActive: true,
                listStyle: listStyle,
                isBusy: workout.isBusy,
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
            ),
        ],
      );
    },
  );

  Widget _withLoggingIndicator(BuildContext context, bool isLogging, Widget child) {
    final theme = UiKitTheme.of(context);
    return Stack(
      children: [
        child,
        if (isLogging)
          Positioned(
            right: 0,
            top: 0,
            width: 28,
            height: 28,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(color: theme.surface, borderRadius: BorderRadius.circular(8)),
                child: Center(child: CupertinoActivityIndicator(radius: 8, color: theme.textSecondary)),
              ),
            ),
          ),
      ],
    );
  }
}
