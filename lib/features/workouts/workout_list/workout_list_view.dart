import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A second presentation of the same live workout session.
class WorkoutListView extends StatelessWidget {
  const WorkoutListView({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onOpenExercise,
  });

  final WorkoutViewState state;
  final WorkoutViewModel viewModel;
  final ValueChanged<int> onOpenExercise;

  Future<void> _showExerciseActions(BuildContext context, int index) async {
    final item = state.exercises[index];
    final theme = UiKitTheme.of(context);
    final imageUrl = item.exercise.imageUrl;
    final action = await showUiKitActionSheet<_ExerciseAction>(
      context: context,
      header: UiKitExerciseItem(
        title: item.exercise.name,
        subtitle: 'Выберите действие для упражнения.',
        image: imageUrl == null || imageUrl.isEmpty ? null : CachedNetworkImageProvider(imageUrl),
        titleStyle: theme.text.s24Line32.w700.primary,
        subtitleStyle: theme.text.s14Muted,
        subtitleSpacing: 4,
        crossAxisAlignment: CrossAxisAlignment.end,
        titleMaxLines: 2,
      ),
      actions: const [
        UiKitSheetAction(value: _ExerciseAction.reorder, label: 'Изменить порядок упражнений', iconAsset: 'assets/uikit/icon_reorder.svg'),
        UiKitSheetAction(value: _ExerciseAction.replace, label: 'Заменить упражнение', iconAsset: 'assets/uikit/icon_replace.svg', enabled: false),
        UiKitSheetAction(value: _ExerciseAction.delete, label: 'Удалить упражнение', iconAsset: 'assets/uikit/icon_delete_exercise.svg', destructive: true, enabled: false),
      ],
    );
    if (context.mounted && action == _ExerciseAction.reorder) await viewModel.reorderExercises();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(0, 12, 0, MediaQuery.paddingOf(context).bottom + 24),
      itemCount: state.exercises.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Text(state.workoutTitle, style: theme.text.s24Line32.w700.primary),
          );
        }
        final exerciseIndex = index - 1;
        final item = state.exercises[exerciseIndex];
        final sets = item.planned.workingSets;
        final selected = exerciseIndex == state.exerciseIndex;
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: state.isBusy ? null : () => onOpenExercise(exerciseIndex),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: FitImage(url: item.exercise.imageUrl, width: 60, height: 60),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.exercise.name, style: theme.text.s16.w600.primary),
                              UiKitButton(
                                label: 'Добавить заметку',
                                onPressed: () {},
                                leading: SvgPicture.asset('assets/uikit/icon_note.svg'),
                                size: UiKitButtonSize.small,
                                width: UiKitButtonWidth.content,
                                variant: UiKitButtonVariant.text,
                              ),
                            ],
                          ),
                        ),
                        UiKitIconButton(
                          iconAsset: 'assets/uikit/icon_more.svg',
                          label: 'Действия с упражнением',
                          onPressed: state.isBusy ? null : () => _showExerciseActions(context, exerciseIndex),
                          variant: UiKitIconButtonVariant.plain,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: UiKitSetLog(
                  showRest: true,
                  onRest: () {},
                  onAddSet: () {},
                  rows: [
                    for (var i = 0; i < sets.length; i++)
                      Builder(
                        builder: (context) {
                          WorkoutSetExecution? recorded;
                          for (final execution in (state.workout?.executions ?? []).reversed) {
                            if (execution.plannedExerciseId != item.planned.id) continue;
                            for (final set in execution.sets.reversed) {
                              if (set.plannedSetId == sets[i].id) {
                                recorded = set;
                                break;
                              }
                            }
                            if (recorded != null) break;
                          }
                          final done =
                              recorded?.outcome == WorkoutSetOutcome.performed ||
                              (selected && state.showsRecordedSet && i == state.setNumber - 1);
                          final current = selected && i == state.setNumber - 1 && state.phase == WorkoutPhase.set;
                          final planned = sets[i];
                          final input = state.setInputs[planned.id];
                          final target = [
                            if (planned.targetWeightKg != null) '${planned.targetWeightKg} кг',
                            if (planned.minReps != null) '${planned.minReps}',
                          ].join(' × ');
                          return UiKitSetRow(
                            key: ValueKey('${item.planned.id}:${planned.id}'),
                            number: i + 1,
                            repetitions:
                                input?.repetitions ??
                                (current ? state.repetitions : recorded?.repetitions ?? planned.minReps ?? 0),
                            weight:
                                input?.weight ??
                                (current
                                    ? state.weightKg
                                    : recorded?.weightKg?.round() ?? planned.targetWeightKg?.round() ?? 0),
                            target: target.isEmpty ? '—' : target,
                            isActive: !done,
                            isDone: done,
                            isBusy: state.isBusy,
                            onRepetitionsChanged: (value) =>
                                viewModel.changeSetInput(exerciseIndex, i, repetitions: value),
                            onWeightChanged: (value) => viewModel.changeSetInput(exerciseIndex, i, weight: value),
                            onComplete: () {
                              FocusScope.of(context).unfocus();
                              viewModel.logSelectedSet(exerciseIndex, i);
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),
              if (selected && state.phase == WorkoutPhase.rest) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextButton(
                    onPressed: state.isBusy ? null : viewModel.startNextSet,
                    child: Text('Продолжить · ${state.seconds} с'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

enum _ExerciseAction { reorder, replace, delete }
